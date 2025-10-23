import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  // 날짜별 예약 매핑
  late final Map<DateTime, List<_Reserve>> _events;

  @override
  void initState() {
    super.initState();
    _events = _buildEvents(_mockReservations);
  }

  // 같은 날 비교를 위해 00:00으로 normalize
  DateTime _kDay(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<DateTime, List<_Reserve>> _buildEvents(List<_Reserve> list) {
    final map = <DateTime, List<_Reserve>>{};
    for (final r in list) {
      final key = _kDay(r.pickupAt);
      map.putIfAbsent(key, () => []).add(r);
    }
    return map;
  }

  List<_Reserve> _getEventsForDay(DateTime day) {
    return _events[_kDay(day)] ?? const [];
  }

  @override
  Widget build(BuildContext context) {
    final ivory = const Color(0xFFFFF8E8);
    final beige = const Color(0xFFF7EEDB);

    final todays = _getEventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('  캘린더'),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // 달력
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Container(
              decoration: BoxDecoration(
                color: ivory,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.brown.shade100),
              ),
              child: TableCalendar<_Reserve>(
                locale: 'ko_KR',
                firstDay: DateTime.utc(2023, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
                eventLoader: _getEventsForDay,
                startingDayOfWeek: StartingDayOfWeek.monday,
                headerStyle: const HeaderStyle(
                  titleCentered: true,
                  formatButtonVisible: false,
                ),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: const Color(0xFFFFE7EF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  selectedDecoration: BoxDecoration(
                    color: const Color(0xFFF7EEDB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  markerDecoration: BoxDecoration(
                    color: Colors.pink.shade200,
                    shape: BoxShape.circle,
                  ),
                ),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onPageChanged: (focused) => _focusedDay = focused,
              ),
            ),
          ),

          // 선택 날짜 표시
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                Text(
                  DateFormat('M월 d일 (E)', 'ko_KR').format(_selectedDay),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text('총 ${todays.length}건'),
              ],
            ),
          ),

          const Divider(height: 1),

          // 리스트
          Expanded(
            child: todays.isEmpty
                ? const Center(child: Text('예약이 없습니다.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
                    itemBuilder: (_, i) => _ReserveTileLite(item: todays[i]),
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemCount: todays.length,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReserveTileLite extends StatelessWidget {
  const _ReserveTileLite({required this.item});
  final _Reserve item;

  @override
  Widget build(BuildContext context) {
    final beige = const Color(0xFFF7EEDB);
    final time = DateFormat('HH:mm').format(item.pickupAt);
    final price = NumberFormat('#,###원').format(item.price);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.brown.shade100),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              item.thumbUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 56,
                height: 56,
                color: beige,
                alignment: Alignment.center,
                child: const Text('🍰', style: TextStyle(fontSize: 20)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 첫 줄: 시간 · 고객 / 금액
                Row(
                  children: [
                    Text(
                      '$time  ${item.customer}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      price,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // 둘째 줄: 전화 / 사이즈 / 맛
                Wrap(
                  spacing: 6,
                  runSpacing: -6,
                  children: [
                    _pill('${item.phone}'),
                    _pill('${item.size}'),
                    _pill('${item.flavor}'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF7EEDB),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.brown.shade100),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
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

  _Reserve(
    this.customer,
    this.phone,
    this.pickupAt,
    this.price,
    this.thumbUrl,
    this.size,
    this.flavor,
  );
}

final _mockReservations = [
  _Reserve(
    '이효은',
    '010-1111-2222',
    DateTime.now(),
    20000,
    'assets/images/cake1.jpeg',
    '1호',
    '초코',
  ),
  _Reserve(
    '김케익',
    '010-3333-4444',
    DateTime.now().add(const Duration(hours: 2)),
    25000,
    'assets/images/cake2.jpeg',
    '도시락',
    '바닐라',
  ),
  _Reserve(
    '생일남',
    '010-5555-6666',
    DateTime.now().add(const Duration(days: 1, hours: 1)),
    23000,
    'assets/images/cake3.jpeg',
    '2호',
    '딸기',
  ),
  _Reserve(
    '서시장',
    '010-7777-8888',
    DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    23000,
    'assets/images/cake4.jpeg',
    '3호',
    '레드벨벳',
  ),
];
