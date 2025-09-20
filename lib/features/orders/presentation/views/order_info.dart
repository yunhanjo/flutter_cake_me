// lib/features/orders/presentation/views/order_info.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderInfoPage extends StatelessWidget {
  const OrderInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = _mockDetail;
    final pickup = DateFormat(
      'M월 d일 (E)  HH:mm',
      'ko_KR',
    ).format(data.pickupAt);

    return Scaffold(
      appBar: AppBar(
        title: Text('${data.customer}님의 예약 정보'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.open_in_new),
          ), // 카카오 채널 이동 같은 버튼
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(data.image, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader('예약 정보'),
          const SizedBox(height: 8),
          _InfoRow('이름', data.customer),
          _InfoRow('번호', data.phoneMasked),
          _InfoRow('가격', NumberFormat('#,### 원').format(data.price)),
          _InfoRow('날짜', pickup.split('  ')[0]),
          _InfoRow('시간', pickup.split('  ')[1]),
          const SizedBox(height: 12),
          _SectionHeader('기타 주문서 정보'),
          const SizedBox(height: 8),
          _InfoRow('사이즈', data.size),
          _InfoRow('케이크 맛', data.flavor),
          _InfoRow('디자인', data.design),
          _InfoRow('문구', data.lettering),
          _InfoRow('메모', data.notes),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.edit, size: 16, color: Colors.black38),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x11000000))),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// --------------- mock ----------------
final _mockDetail = _OrderDetail(
  customer: '김똑똑',
  phoneMasked: '010-****-1234',
  price: 25000,
  pickupAt: DateTime.now().add(const Duration(days: 1, hours: 3)),
  image: 'https://images.unsplash.com/photo-1546549039-5f5f04b2f5f2?q=80&w=900',
  size: '1호',
  flavor: '바닐라(기본)',
  design: '사진합성',
  lettering: 'happy/ birthday / girl',
  notes: '촛불 1개 / 상자포장',
);

class _OrderDetail {
  final String customer,
      phoneMasked,
      image,
      size,
      flavor,
      design,
      lettering,
      notes;
  final int price;
  final DateTime pickupAt;
  _OrderDetail({
    required this.customer,
    required this.phoneMasked,
    required this.price,
    required this.pickupAt,
    required this.image,
    required this.size,
    required this.flavor,
    required this.design,
    required this.lettering,
    required this.notes,
  });
}
