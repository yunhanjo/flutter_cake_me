import 'package:flutter/material.dart';
import 'package:flutter_cake_me/app/main_scaffold.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_cake_me/app/theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io' show Platform;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

enum _Step { enterPhone, enterCode, verifying }

class _LoginPageState extends State<LoginPage> {
  final _phoneCtrl = TextEditingController(text: '');
  final _codeCtrl = TextEditingController();
  _Step _step = _Step.enterPhone;

  String? _verificationId;
  String? _err;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  // 인증코드 요청
  Future<void> _sendCode() async {
    setState(() {
      _err = null;
      _step = _Step.enterPhone;
    });

    String raw = _phoneCtrl.text.trim();
    if (raw.isEmpty) {
      setState(() => _err = '전화번호를 입력해주세요. 예) +821012345678');
      return;
    }

    // ---- E.164 보정 ----
    // 1) + 없고 0으로 시작(예: 01012345678) → +82로 바꿈
    if (!raw.startsWith('+')) {
      if (raw.startsWith('0')) {
        raw = '+82${raw.substring(1)}';
      } else if (raw.startsWith('82')) {
        raw = '+$raw';
      } else {
        // 그 외는 사용자가 +를 직접 넣도록 유도
        setState(() => _err = '국가코드 포함 형식으로 입력해주세요. 예) +821012345678');
        return;
      }
    }

    try {
      setState(() => _step = _Step.verifying);

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: raw,
        timeout: const Duration(seconds: 60),

        verificationCompleted: (credential) async {
          try {
            await FirebaseAuth.instance.signInWithCredential(credential);
            if (!mounted) return;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainScaffold()),
            );
          } catch (e) {
            setState(() {
              _err = '자동인증 실패: $e';
              _step = _Step.enterPhone;
            });
          }
        },

        verificationFailed: (e) {
          setState(() {
            _err = '전송 실패: ${e.message}';
            _step = _Step.enterPhone;
          });
        },

        codeSent: (verificationId, resendToken) {
          setState(() {
            _verificationId = verificationId;
            _step = _Step.enterCode;
          });
        },

        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
          if (_step == _Step.verifying) {
            setState(() => _step = _Step.enterCode);
          }
        },
      );
    } catch (e) {
      setState(() {
        _err = '오류: $e';
        _step = _Step.enterPhone;
      });
    }
  }

  // 인증코드 검증
  Future<void> _verifyCode() async {
    final code = _codeCtrl.text.trim();

    if (code.isEmpty) {
      setState(() => _err = '코드를 입력해주세요.');
      return;
    }

    if (_verificationId == null) {
      setState(() => _err = '인증 ID가 없습니다. 다시 시도해주세요.');
      return;
    }

    setState(() {
      _err = null;
      _step = _Step.verifying;
    });

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: code,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      await upsertUserDoc(FirebaseAuth.instance.currentUser!);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScaffold()),
      );
    } catch (e) {
      setState(() {
        _err = '인증 실패: $e';
        _step = _Step.enterCode;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    switch (_step) {
      case _Step.enterPhone:
        content = _buildPhoneInput();
        break;
      case _Step.enterCode:
        content = _buildCodeInput();
        break;
      case _Step.verifying:
        content = const Center(child: CircularProgressIndicator());
        break;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Cake, me!',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF9494),
                    ),
                  ),
                  const SizedBox(height: 40),
                  content,
                  const SizedBox(height: 16),
                  if (_err != null)
                    Text(_err!, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneInput() {
    return Column(
      children: [
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: '전화번호 (예: +821012345678)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _sendCode,
          style: ElevatedButton.styleFrom(
            backgroundColor: Peach,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('인증코드 보내기'),
        ),
      ],
    );
  }

  Widget _buildCodeInput() {
    return Column(
      children: [
        TextField(
          controller: _codeCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: '인증코드 (6자리)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _verifyCode,
          style: ElevatedButton.styleFrom(
            backgroundColor: Peach,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('로그인'),
        ),
        TextButton(
          onPressed: () => setState(() => _step = _Step.enterPhone),
          child: const Text('전화번호 다시 입력'),
        ),
      ],
    );
  }
}

Future<void> upsertUserDoc(User user) async {
  final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);

  final di = DeviceInfoPlugin();
  String device = 'unknown';
  try {
    if (Platform.isIOS) {
      final ios = await di.iosInfo;
      device = '${ios.utsname.machine} / iOS ${ios.systemVersion}';
    } else if (Platform.isAndroid) {
      final a = await di.androidInfo;
      device = '${a.manufacturer} ${a.model} / Android ${a.version.release}';
    }
  } catch (_) {}

  await ref.set({
    'uid': user.uid,
    'phoneNumber': user.phoneNumber,
    'displayName': user.displayName,
    'photoURL': user.photoURL,
    'platform': Platform.isIOS
        ? 'ios'
        : (Platform.isAndroid ? 'android' : 'other'),
    'device': device,
    'lastLoginAt': FieldValue.serverTimestamp(),
    'createdAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}
