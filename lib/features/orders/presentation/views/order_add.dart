// lib/features/orders/presentation/views/order_add.dart
import 'package:flutter/material.dart';

class OrderAddPage extends StatelessWidget {
  const OrderAddPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('카카오톡 채널 연결')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _KakaoPreview(),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              // TODO: 카카오 채널 deep link
            },
            icon: const Icon(Icons.open_in_new),
            label: const Text('카카오채널로 이동'),
          ),
          const SizedBox(height: 8),
          Text(
            '채널 연동 후 들어온 메시지는 자동으로 주문 후보로 정리돼요.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _KakaoPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffE5EEF6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 18),
              ),
              SizedBox(width: 8),
              Text(
                '김똑똑님의 예약 정보',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Spacer(),
              Icon(Icons.more_horiz),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              'https://images.unsplash.com/photo-1541976076758-347942db1973?q=80&w=900',
              height: 140,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.chat_bubble_outline, size: 16),
              const SizedBox(width: 6),
              Text('대화로 이동', style: TextStyle(color: Colors.blue.shade700)),
            ],
          ),
        ],
      ),
    );
  }
}
