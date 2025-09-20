// lib/features/orders/presentation/views/reserve.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReservePage extends StatelessWidget {
  const ReservePage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = _mockReservations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('예약 목록'),
        centerTitle: false,
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.tune), onPressed: () {}),
        ],
      ),
      bottomNavigationBar: _BottomNav(currentIndex: 0),
      body: Column(
        children: [
          const _FiltersBar(),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (_, i) => _ReserveTile(item: items[i]),
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemCount: items.length,
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltersBar extends StatefulWidget {
  const _FiltersBar();

  @override
  State<_FiltersBar> createState() => _FiltersBarState();
}

class _FiltersBarState extends State<_FiltersBar> {
  bool showHidden = false;

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('M/d').format(DateTime.now());
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          _Chip('예약중'),
          const SizedBox(width: 6),
          _Chip('오늘($today)'),
          const Spacer(),
          Text('숨긴예약 표시', style: Theme.of(context).textTheme.bodySmall),
          Switch(
            value: showHidden,
            onChanged: (v) => setState(() => showHidden = v),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue.shade200),
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.black87)),
    );
  }
}

class _ReserveTile extends StatelessWidget {
  const _ReserveTile({required this.item});
  final _Reserve item;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm').format(item.pickupAt);
    final price = NumberFormat('#,###원').format(item.price);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          item.thumbUrl,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
        ),
      ),
      title: Text(
        '$time  ${item.customer}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        item.memo ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        price,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      onTap: () {},
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex});
  final int currentIndex;
  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (_) {},
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.event_note_outlined),
          label: '예약관리',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: '주문대기',
        ),
        NavigationDestination(icon: Icon(Icons.forum_outlined), label: '커뮤니티'),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          label: '매출현황',
        ),
        NavigationDestination(
          icon: Icon(Icons.store_mall_directory_outlined),
          label: '매장정보',
        ),
      ],
    );
  }
}

/// ---------------- Mock Data ----------------
class _Reserve {
  final String customer;
  final DateTime pickupAt;
  final int price;
  final String thumbUrl;
  final String? memo;
  _Reserve(
    this.customer,
    this.pickupAt,
    this.price,
    this.thumbUrl, {
    this.memo,
  });
}

final _mockReservations = [
  _Reserve(
    '이효은',
    DateTime.now().add(const Duration(hours: 1)),
    20000,
    'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?q=80&w=300',
  ),
  _Reserve(
    '김케익',
    DateTime.now().add(const Duration(hours: 2)),
    25000,
    'https://images.unsplash.com/photo-1606851092834-30b86ad3223e?q=80&w=300',
    memo: '생일샷',
  ),
  _Reserve(
    '생일남',
    DateTime.now().add(const Duration(hours: 4)),
    23000,
    'https://images.unsplash.com/photo-1541976076758-347942db1973?q=80&w=300',
  ),
  _Reserve(
    '서시장',
    DateTime.now().add(const Duration(hours: 5)),
    23000,
    'https://images.unsplash.com/photo-1541959835305-66a8627cfa70?q=80&w=300',
  ),
];
