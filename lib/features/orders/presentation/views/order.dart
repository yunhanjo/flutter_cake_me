import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> with TickerProviderStateMixin {
  final List<String> _tabs = const ['전체', '확정대기', '결제대기', '완료'];

  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('주문 목록'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabs: [for (final t in _tabs) Tab(text: t)],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tab,
          children: List.generate(
            _tabs.length,
            (i) => _OrderList(status: _tabs[i]),
          ),
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final items = _mockOrders;
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemBuilder: (_, i) => _OrderCard(data: items[i]),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: items.length,
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.data});
  final _Order data;

  @override
  Widget build(BuildContext context) {
    final when = DateFormat('M/d(E) HH:mm').format(data.pickupAt);
    final price = NumberFormat('#,###원').format(data.price);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey.shade100,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    data.thumbUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '13:00 10/23/목',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '김똑똑 010-1234-5678',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '1호 생딸기',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const Spacer(),
                          Text(
                            price,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StateTag extends StatelessWidget {
  const _StateTag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blueGrey.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade700),
      ),
    );
  }
}

/// --------------- mock ----------------
class _Order {
  final String customer, memo, tag, thumbUrl;
  final int price;
  final DateTime pickupAt;
  _Order(
    this.customer,
    this.memo,
    this.tag,
    this.thumbUrl,
    this.price,
    this.pickupAt,
  );
}

final _mockOrders = [
  _Order(
    '김똑똑',
    '확정 가격 52,000원',
    '확정대기',
    'assets/images/cake1.jpeg',
    52000,
    DateTime.now(),
  ),
  _Order(
    '김상용',
    '채팅 중',
    '채팅',
    'assets/images/cake2.jpeg',
    23000,
    DateTime.now(),
  ),
  _Order(
    '이윤호',
    '예상 가격 41,000원~',
    '견적',
    'assets/images/cake3.jpeg',
    41000,
    DateTime.now(),
  ),
];
