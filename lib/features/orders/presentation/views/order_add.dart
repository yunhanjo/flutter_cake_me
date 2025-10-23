import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class OrderAddPage extends StatefulWidget {
  const OrderAddPage({super.key});

  @override
  State<OrderAddPage> createState() => _OrderAddPageState();
}

class _OrderAddPageState extends State<OrderAddPage> {
  final _picker = ImagePicker();
  final List<XFile> _orderImages = []; // 상단(업로드용) 이미지
  final List<XFile> _summaryImages = []; // 요약 카드 전용 이미지
  String? _orderId;
  String? _ownerUid;
  bool _uploading = false;
  String? _error;

  // 업로드 전 임시 표시용 요약 값
  final Map<String, dynamic> _draftSummary = {
    'customerName': '이효은',
    'contact': '010-1234-5678',
    'date': '10월 23일 (목)',
    'time': '13:00',
    'budget': 52000,
    'size': '1호',
    'flavor': '초코',
    'notes': '초는 숫자 3, 리본은 핑크',
  };

  @override
  void initState() {
    super.initState();
    _ownerUid = FirebaseAuth.instance.currentUser?.uid; // null이면 업로드 못 하게
  }

  Future<void> _pickOrderImages() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 85);
      if (picked.isNotEmpty) {
        setState(() {
          _orderImages
            ..clear()
            ..addAll(picked);
        });
      }
    } catch (e) {
      setState(() => _error = '이미지 선택 오류: $e');
    }
  }

  Future<void> _pickSummaryImages() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 85);
      if (picked.isNotEmpty) {
        setState(() {
          _summaryImages.addAll(picked); // 요약 이미지는 누적 추가가 자연스러움
        });
      }
    } catch (e) {
      setState(() => _error = '이미지 선택 오류: $e');
    }
  }

  Future<void> _uploadAndCreate() async {
    print('🔥 Firestore 업로드 시도 UID: ${FirebaseAuth.instance.currentUser?.uid}');

    if (_orderImages.isEmpty) {
      // ✅ 수정
      setState(() => _error = '이미지를 선택해주세요.');
      return;
    }

    setState(() {
      _uploading = true;
      _error = null;
    });

    try {
      final user =
          FirebaseAuth.instance.currentUser ??
          (await FirebaseAuth.instance.signInAnonymously()).user;
      if (user == null) {
        throw FirebaseException(
          plugin: 'firebase_auth',
          code: 'no-user',
          message: '로그인에 실패했어요.',
        );
      }

      final uid = user.uid;
      final orderRef = FirebaseFirestore.instance.collection('orders').doc();
      final orderId = orderRef.id;

      await orderRef.set({
        'ownerUid': uid,
        'status': 'uploading',
        'createdAt': FieldValue.serverTimestamp(),
      });

      final storage = FirebaseStorage.instance;
      for (int i = 0; i < _orderImages.length; i++) {
        final file = File(_orderImages[i].path);
        final ref = storage.ref('chat_uploads/$uid/$orderId/chat_$i.jpg');
        await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      }

      setState(() => _orderId = orderId);
    } on FirebaseException catch (e) {
      setState(() => _error = '업로드 실패: [${e.plugin}/${e.code}] ${e.message}');
    } catch (e) {
      setState(() => _error = '업로드 실패: $e');
    } finally {
      setState(() => _uploading = false);
    }
  }

  void _removeOrderImage(int index) {
    setState(() => _orderImages.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final orderId = _orderId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('예약 생성하기'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120), // 하단 버튼 여유
          children: [
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                height: 108,
                child: _ImagePickerStrip(
                  images: _orderImages,
                  uploading: _uploading,
                  onAdd: _pickOrderImages,
                  onRemove: _removeOrderImage,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_summaryImages.isNotEmpty)
              // SizedBox(
              //   height: 100,
              //   child: ListView.separated(
              //     scrollDirection: Axis.horizontal,
              //     itemBuilder: (_, i) => Image.file(
              //       File(_images[i].path),
              //       width: 100,
              //       height: 100,
              //       fit: BoxFit.cover,
              //     ),
              //     separatorBuilder: (_, __) => const SizedBox(width: 8),
              //     itemCount: _images.length,
              //   ),
              // ),
              const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _uploading ? null : _uploadAndCreate,
              icon: _uploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload),
              label: Text(_uploading ? '업로드 중...' : '업로드하고 AI 요약 요청'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 16),
            const Divider(height: 10),
            const SizedBox(height: 16),

            if (_orderId == null)
              _SummaryCard(
                title: '요약된 주문서',
                data: _draftSummary,
                images: _summaryImages,
                onPickImages: _pickSummaryImages,
              )
            else
              _OrderSummaryLive(orderId: _orderId!),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: FilledButton(
              onPressed: () {},
              child: const Text(
                '예약 확정하기',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderSummaryLive extends StatelessWidget {
  const _OrderSummaryLive({required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final docRef = FirebaseFirestore.instance.collection('orders').doc(orderId);
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: docRef.snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snap.data!.data();
        if (data == null) return const Center(child: Text('문서 없음'));

        final summary = (data['summary'] ?? {}) as Map;
        final status = data['status'] ?? 'unknown';

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '상태: $status',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              '요약된 주문서',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _kv('성함', summary['customerName']),
            _kv('연락처', summary['contact']),
            _kv('픽업일', summary['date']),
            _kv('금액', summary['budget']),
            _kv('사이즈', summary['size']),
            _kv('맛', summary['flavor']),
            _kv('문구/요청', summary['notes']),
          ],
        );
      },
    );
  }

  Widget _kv(String k, dynamic v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text('$k :')),
          Expanded(child: Text('${v ?? ''}')),
        ],
      ),
    );
  }
}

class _ImagePickerStrip extends StatelessWidget {
  const _ImagePickerStrip({
    required this.images,
    required this.onAdd,
    required this.onRemove,
    required this.uploading,
  });

  final List<XFile> images; // ✅ 부모에서 전달받은 이미지 리스트
  final VoidCallback onAdd; // ✅ 추가 버튼 콜백
  final void Function(int index) onRemove;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final ivory = const Color(0xFFFFFFFF);

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: images.isEmpty ? 1 : images.length + 1,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, i) {
        final isAddTile = images.isEmpty || i == images.length;
        if (isAddTile) {
          return GestureDetector(
            onTap: uploading ? null : onAdd,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: ivory,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.brown.shade100),
              ),
              child: const Center(
                child: Icon(Icons.add_a_photo_outlined, size: 28),
              ),
            ),
          );
        }

        final file = File(images[i].path);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                file,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              right: -8,
              top: -8,
              child: IconButton.filledTonal(
                style: IconButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(28, 28),
                ),
                icon: const Icon(Icons.close, size: 16),
                onPressed: () => onRemove(i),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OrderSummaryEditor extends StatefulWidget {
  const _OrderSummaryEditor({required this.orderId});
  final String orderId;

  @override
  State<_OrderSummaryEditor> createState() => _OrderSummaryEditorState();
}

class _OrderSummaryEditorState extends State<_OrderSummaryEditor> {
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _date = TextEditingController();
  final _time = TextEditingController();
  final _budget = TextEditingController();
  final _size = TextEditingController();
  final _flavor = TextEditingController();
  final _notes = TextEditingController();

  bool _hydrated = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _date.dispose();
    _time.dispose();
    _budget.dispose();
    _size.dispose();
    _flavor.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .update({
            'summary': {
              'customerName': _name.text.trim(),
              'contact': _contact.text.trim(),
              'date': _date.text.trim(),
              'time': _time.text.trim(),
              'budget':
                  int.tryParse(
                    _budget.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0,
              'size': _size.text.trim(),
              'flavor': _flavor.text.trim(),
              'notes': _notes.text.trim(),
            },
            'updatedAt': FieldValue.serverTimestamp(),
          });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('요약이 저장되었습니다')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('저장 실패: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docRef = FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId);

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: docRef.snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snap.data!.data() ?? {};
        final summary = (data['summary'] ?? {}) as Map<String, dynamic>;

        // 최초 1회만 컨트롤러 채우기
        if (!_hydrated) {
          _name.text = (summary['customerName'] ?? '').toString();
          _contact.text = (summary['contact'] ?? '').toString();
          _date.text = (summary['date'] ?? '').toString();
          _time.text = (summary['time'] ?? '').toString();
          final budget = summary['budget'];
          _budget.text = budget == null ? '' : budget.toString();
          _size.text = (summary['size'] ?? '').toString();
          _flavor.text = (summary['flavor'] ?? '').toString();
          _notes.text = (summary['notes'] ?? '').toString();
          _hydrated = true;
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _SectionTitle('요약 편집'),
            const SizedBox(height: 8),

            _LabeledField(label: '성함', controller: _name),
            _LabeledField(
              label: '연락처',
              controller: _contact,
              keyboardType: TextInputType.phone,
            ),

            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: '픽업일',
                    controller: _date,
                    hint: '예: 10월 23일 (목)',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LabeledField(
                    label: '시간',
                    controller: _time,
                    hint: '예: 13:00',
                  ),
                ),
              ],
            ),

            Row(
              children: [
                Expanded(
                  child: _LabeledField(
                    label: '금액(원)',
                    controller: _budget,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _LabeledField(
                    label: '사이즈',
                    controller: _size,
                    hint: '예: 1호/도시락',
                  ),
                ),
              ],
            ),

            _LabeledField(label: '맛', controller: _flavor),
            _LabeledField(label: '문구/요청', controller: _notes, maxLines: 4),

            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? '저장 중...' : '저장'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: const Color(0xFFF4F4F4),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.data,
    required this.images,
    required this.onPickImages,
    this.onRemoveImage,
  });

  final String title;
  final Map<String, dynamic> data;
  final List<XFile> images;
  final VoidCallback onPickImages;
  final void Function(int index)? onRemoveImage;

  @override
  Widget build(BuildContext context) {
    final ivory = const Color(0xFFFFF8E8);

    String won(num? v) => v == null ? '-' : NumberFormat('#,###원').format(v);

    return Container(
      decoration: BoxDecoration(
        color: ivory,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.brown.shade100),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 타이틀
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          // ---- 이미지 선택 영역 ----
          if (images.isEmpty)
            GestureDetector(
              onTap: onPickImages,
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.brown.shade100),
                ),
                child: const Center(
                  child: Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 36,
                    color: Colors.brown,
                  ),
                ),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0; i < images.length; i++)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(images[i].path),
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                // + 추가 타일
                InkWell(
                  onTap: onPickImages,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.brown.shade100),
                    ),
                    child: const Icon(Icons.add, color: Colors.brown),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 16),

          // ---- 주문자 정보 ----
          Text(
            '주문자 정보',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          _infoRow('이름', data['customerName']),
          _infoRow('전화번호', data['contact']),
          _infoRow('픽업 일시', '${data['date'] ?? ''} ${data['time'] ?? ''}'),
          _infoRow('결제 금액', won(data['budget'])),

          const SizedBox(height: 18),

          // ---- 케이크 정보 ----
          Text(
            '케이크 정보',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.grey.shade800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          _infoRow('사이즈', data['size']),
          _infoRow('맛', data['flavor']),
          _infoRow('요청사항', data['notes']),
        ],
      ),
    );
  }

  Widget _infoRow(String key, dynamic value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.brown.shade100),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              key,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? '-',
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
