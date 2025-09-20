// lib/features/orders/presentation/views/order_revi.dart
import 'package:flutter/material.dart';

class OrderEditPage extends StatelessWidget {
  const OrderEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ctr = TextEditingController();
    return Scaffold(
      appBar: AppBar(title: const Text('주문 수정 메모')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: ctr,
              maxLines: 6,
              decoration: const InputDecoration(hintText: '요약 확인 후 메모를 남겨주세요'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                // TODO: Firestore에 notes 저장 혹은 임시 로컬 상태
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('저장되었습니다.')));
              },
              child: const Text('저장'),
            ),
            const SizedBox(height: 24),
            const _MemoList(),
          ],
        ),
      ),
    );
  }
}

class _MemoList extends StatelessWidget {
  const _MemoList();

  @override
  Widget build(BuildContext context) {
    final items = const ['문구 철자 재확인 필요', '픽업 시간 30분 앞당김 요청', '초 1개 서비스'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('이전 메모', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...items.map(
          (e) => ListTile(
            dense: true,
            leading: const Icon(Icons.note_outlined),
            title: Text(e),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ),
      ],
    );
  }
}
