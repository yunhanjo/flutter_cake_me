// functions/src/index.ts
import { onObjectFinalized } from "firebase-functions/v2/storage";
import * as logger from "firebase-functions/logger";
import { ImageAnnotatorClient } from "@google-cloud/vision";
import { VertexAI } from "@google-cloud/vertexai";
import { initializeApp } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";

const PROJECT_ID = process.env.GCLOUD_PROJECT || "flutter-cake-me";
const LOCATION = process.env.VERTEX_LOCATION || "us-central1";
// 1차: flash-002, 2차: pro-002 로 폴백
const PRIMARY_MODEL = process.env.VERTEX_MODEL || "gemini-1.5-flash-002";
const FALLBACK_MODEL = "gemini-1.5-pro-002";

// 두 도메인 모두 가능하게 허용 (실제 트리거는 필터 무시하고 코드에서 검증)
const ALLOWED_BUCKETS = new Set([
  "flutter-cake-me.firebasestorage.app",
  "flutter-cake-me.appspot.com",
]);

initializeApp();
const db = getFirestore();
const storage = getStorage();
const vision = new ImageAnnotatorClient();

function safePartsToText(resp: any): string {
  try {
    const parts = resp?.response?.candidates?.[0]?.content?.parts ?? [];
    return parts.map((p: any) => (typeof p.text === "string" ? p.text : "")).join("").trim();
  } catch {
    return "";
  }
}

async function generateWithFallback(vertex: VertexAI, prompt: string) {
  // 1차
  try {
    const m1 = vertex.getGenerativeModel({ model: PRIMARY_MODEL });
    const r1 = await m1.generateContent({ contents: [{ role: "user", parts: [{ text: prompt }] }] });
    return { text: safePartsToText(r1), model: PRIMARY_MODEL };
  } catch (e: any) {
    logger.warn("Primary model failed, fallback now", { primary: PRIMARY_MODEL, error: e?.message || e });
  }
  // 2차
  const m2 = vertex.getGenerativeModel({ model: FALLBACK_MODEL });
  const r2 = await m2.generateContent({ contents: [{ role: "user", parts: [{ text: prompt }] }] });
  return { text: safePartsToText(r2), model: FALLBACK_MODEL };
}

// 버킷 필터는 제거 -> 프로젝트 내 모든 버킷 finalize 수신
export const onChatImageUploaded = onObjectFinalized(async (event) => {
  const obj = event.data;
  const bucket = obj.bucket || "";
  const name = obj.name || "";
  logger.info("Finalize event(received)", { bucket, name, size: obj.size, contentType: obj.contentType });

  // 버킷 허용 여부 확인
  if (!ALLOWED_BUCKETS.has(bucket)) {
    logger.info("Skip: bucket not allowed", { bucket, allowed: Array.from(ALLOWED_BUCKETS) });
    return;
  }

  // (경로 가드 제거) — 무엇이 들어오는지 먼저 관찰 후, 나중에 다시 좁히자.
  // 가능하면 UID / orderId 추출을 best-effort 로만 시도
  const parts = name.split("/");
  const uid = parts.length >= 2 ? parts[1] : "unknown";
  const orderId = parts.length >= 3 ? parts[2] : `auto_${Date.now()}`;

  const gcsUri = `gs://${bucket}/${name}`;
  logger.info("OCR target", { gcsUri, uid, orderId });

  // 1) OCR
  let ocrText = "";
  try {
    const [result] = await vision.textDetection(gcsUri);
    ocrText = (result.fullTextAnnotation?.text || "").trim();
    logger.info("OCR done", { hasText: !!ocrText, length: ocrText.length });
  } catch (e: any) {
    logger.error("Vision OCR failed", { error: e?.message || e });
  }

  if (!ocrText) {
    await db.collection("orders").doc(orderId).set(
      { ownerUid: uid, status: "ocr_failed", rawOcr: "", updatedAt: FieldValue.serverTimestamp() },
      { merge: true }
    );
    logger.warn("No text from OCR -> wrote ocr_failed", { orderId });
    return;
  }

  // 2) 요약 (Vertex)
  const vertex = new VertexAI({ project: PROJECT_ID, location: LOCATION });
  const prompt = `
다음은 케이크 주문 대화 캡처 OCR 결과입니다.
핵심 주문 정보를 JSON으로만 출력하세요. 다른 텍스트는 절대 금지.

필드 스키마:
{"customerName": string, "contact": string, "date": string, "budget": number, "size": string, "flavor": string, "notes": string}

OCR:
"""${ocrText}"""
`;

  let summaryJson = {
    customerName: "", contact: "", date: "", budget: 0, size: "", flavor: "", notes: "",
  };

  try {
    const { text, model } = await generateWithFallback(vertex, prompt);
    logger.info("Gemini raw text(snippet)", { model, snippet: text.slice(0, 200) });

    const s = text;
    const a = s.indexOf("{"), b = s.lastIndexOf("}");
    const jsonSlice = a >= 0 && b > a ? s.slice(a, b + 1) : "{}";
    summaryJson = { ...summaryJson, ...(JSON.parse(jsonSlice) || {}) };
  } catch (e: any) {
    logger.error("Gemini summarization failed", { error: e?.message || e });
  }

  // 3) Firestore 업데이트
  try {
    await db.collection("orders").doc(orderId).set(
      {
        ownerUid: uid,
        status: "pending_review",
        summary: summaryJson,
        rawOcr: ocrText,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true }
    );
    logger.info("Order summary updated", { orderId });
  } catch (e: any) {
    logger.error("Firestore update failed", { error: e?.message || e, orderId });
  }
});
