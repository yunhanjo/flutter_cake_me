import 'package:flutter/material.dart';
import 'package:flutter_cake_me/features/community/community.dart';
import 'package:flutter_cake_me/features/orders/presentation/views/calendar.dart';
import 'package:flutter_cake_me/features/store/presentation/views/sales_overview.dart';
import '../features/orders/presentation/views/reserve.dart';
import '../features/orders/presentation/views/order.dart';
import '../features/store/presentation/views/my_store.dart';

// 아직 없는 페이지
// class CommunityPage extends StatelessWidget {
//   const CommunityPage({super.key});
//   @override
//   Widget build(BuildContext context) => const Scaffold(
//     appBar: AppBar(title: Text('커뮤니티')),
//     body: Center(child: Text('커뮤니티 화면')),
//   );
// }

// class SalesPage extends StatelessWidget {
//   const SalesPage({super.key});
//   @override
//   Widget build(BuildContext context) => const Scaffold(
//     appBar: AppBar(title: Text('매출현황')),
//     body: Center(child: Text('매출현황 화면')),
//   );
// }

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  // IndexedStack에 들어갈 페이지들
  final _pages = const [
    ReservePage(),
    CalendarPage(),
    SalesOverviewPage(),
    MyStorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: '예약관리',
          ),
          // NavigationDestination(
          //   icon: Icon(Icons.receipt_long_outlined),
          //   label: '주문관리',
          // ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            label: '캘린더',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: '매출현황',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_mall_directory_outlined),
            label: '매장정보',
          ),
        ],
      ),
    );
  }
}
