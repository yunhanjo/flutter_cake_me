// lib/features/orders/presentation/views/order_info.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_cake_me/features/orders/presentation/viewmodels/reserve.dart';

class OrderInfoPage extends StatelessWidget {
  final Reserve reserve;
  const OrderInfoPage({super.key, required this.reserve});

  @override
  Widget build(BuildContext context) {
    final data = reserve;
    final pickup = DateFormat(
      'M월 d일 (E)  HH:mm',
      'ko_KR',
    ).format(data.pickupAt);

    return Scaffold(
      appBar: AppBar(
        title: Text('${data.customer}님의 예약 정보'),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.edit))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.asset(
                data.thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFF7EEDB), // 아이보리 톤
                  alignment: Alignment.center,
                  child: const Text('🍰', style: TextStyle(fontSize: 28)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader('주문자 정보'),
          const SizedBox(height: 8),
          _InfoRow('이름', data.customer),
          _InfoRow('전화번호', data.phone),
          _InfoRow('픽업정보', pickup.split('  ')[0]),
          _InfoRow('결제금액', NumberFormat('#,###원').format(data.price)),
          const SizedBox(height: 12),
          _SectionHeader('케이크 정보'),
          const SizedBox(height: 8),
          _InfoRow('사이즈', data.size),
          _InfoRow('맛', data.flavor),
          _InfoRow('디자인', data.design),
          _InfoRow('문구', data.lettering),
          _InfoRow('요청사항', data.notes),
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

class _Reserve {
  final String customer;
  final String phone;
  final DateTime pickupAt;
  final int price;
  final String thumbUrl;
  final String size;
  final String flavor;
  final String design = '사진 참고';
  final String lettering = 'Happy Birthday!';
  final String notes = '하트초 1개';

  _Reserve(
    this.customer,
    this.phone,
    this.pickupAt,
    this.price, {
    this.thumbUrl = 'assets/images/cake1.jpeg',
    this.size = '1호',
    this.flavor = '바닐라',
  });
}
