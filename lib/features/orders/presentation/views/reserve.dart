// lib/features/orders/presentation/views/reserve.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'order_add.dart';
import 'order_info.dart';
import 'package:flutter_cake_me/features/orders/presentation/viewmodels/reserve.dart';

class ReservePage extends StatefulWidget {
  const ReservePage({super.key});

  @override
  State<ReservePage> createState() => _ReservePageState();
}

class _ReservePageState extends State<ReservePage> {
  String _selectedFilter = '오늘';
  DateTimeRange? _customRange;
  bool _showSearch = false;
  String _searchText = '';

  @override
  Widget build(BuildContext context) {
    final filtered = _applyFilter(_mockReservations)
        .where(
          (e) =>
              _searchText.isEmpty ||
              e.customer.contains(_searchText) ||
              e.phone.contains(_searchText),
        )
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: _showSearch
            ? _buildSearchBar()
            : const Text(
                ' 🍰  예약 목록',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                _searchText = '';
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () async {
              final picked = await _pickRange(context, _customRange);
              if (picked != null) {
                setState(() {
                  _customRange = picked;
                  _selectedFilter = '기간';
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderAddPage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _DateChips(
              selected: _selectedFilter,
              onSelect: (v) => setState(() => _selectedFilter = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('예약이 없습니다.'))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ReserveCard(item: filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SizedBox(
      height: 40,
      child: TextField(
        autofocus: true,
        onChanged: (v) => setState(() => _searchText = v),
        decoration: const InputDecoration(
          hintText: ' 이름 또는 전화번호 검색',
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 8),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Future<DateTimeRange?> _pickRange(
    BuildContext context,
    DateTimeRange? initial,
  ) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 1);

    const ivory = Color(0xFFFFF5E6);
    const ivoryDark = Color.fromARGB(255, 198, 182, 157);

    return await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange:
          initial ??
          DateTimeRange(start: now.subtract(const Duration(days: 3)), end: now),
      helpText: '기간 선택',
      saveText: 'OK',
      builder: (context, child) {
        final base = Theme.of(context);
        return Theme(
          data: base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primary: ivoryDark,
              onPrimary: const Color.fromARGB(221, 45, 19, 19),
              surface: const Color(0xFFFFF5E6),
              onSurface: Colors.black87,
            ),
            dialogBackgroundColor: ivory,
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Colors.black87),
            ),
          ),
          child: child!,
        );
      },
    );
  }

  /// ✅ 타입: Reserve 로 통일
  List<Reserve> _applyFilter(List<Reserve> items) {
    final now = DateTime.now();
    late DateTime start;
    late DateTime end;

    switch (_selectedFilter) {
      case '어제':
        start = DateTime(now.year, now.month, now.day - 1);
        end = DateTime(now.year, now.month, now.day);
        break;
      case '오늘':
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      case '내일':
        start = DateTime(now.year, now.month, now.day + 1);
        end = start.add(const Duration(days: 1));
        break;
      case '기간':
        if (_customRange != null) {
          start = DateTime(
            _customRange!.start.year,
            _customRange!.start.month,
            _customRange!.start.day,
          );
          end = DateTime(
            _customRange!.end.year,
            _customRange!.end.month,
            _customRange!.end.day + 1,
          );
          break;
        }
        // 지정 안 했으면 오늘로
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      default:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
    }

    return items
        .where((e) => e.pickupAt.isAfter(start) && e.pickupAt.isBefore(end))
        .toList();
  }
}

class _DateChips extends StatelessWidget {
  const _DateChips({required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final filters = ['어제', '오늘', '내일'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: filters.map((f) {
          final isActive = f == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f),
              selected: isActive,
              selectedColor: Colors.pink[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
                side: BorderSide(
                  color: isActive
                      ? const Color.fromARGB(255, 246, 191, 209)
                      : const Color(0xFFFFE0E0),
                ),
              ),
              onSelected: (_) => onSelect(f),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ReserveCard extends StatelessWidget {
  const _ReserveCard({required this.item});
  final Reserve item;

  @override
  Widget build(BuildContext context) {
    final beige = const Color.fromARGB(255, 255, 251, 243);
    final when = DateFormat('M/d(E) HH:mm', 'ko_KR').format(item.pickupAt);
    final price = NumberFormat('#,###원').format(item.price);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OrderInfoPage(reserve: item)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.brown.shade100),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 썸네일
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                item.thumbUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 64,
                  height: 64,
                  color: beige,
                  alignment: Alignment.center,
                  child: const Text('🍰', style: TextStyle(fontSize: 24)),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // 본문
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    when,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${item.customer} (${item.phone})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${item.size} / ${item.flavor}',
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
    );
  }
}

// ---------------- Mock Data (Reserve 모델 가정) ----------------
final _mockReservations = <Reserve>[
  Reserve(
    customer: '이효은',
    phone: '010-1111-2222',
    pickupAt: DateTime.now(),
    price: 20000,
    thumbUrl: 'assets/images/cake1.jpeg',
    size: '1호',
    flavor: '초코',
    design: '사진 참고',
    lettering: 'Happy Birthday!',
    notes: '하트초 1개',
    status: 'pending',
  ),
  Reserve(
    customer: '김케익',
    phone: '010-3333-4444',
    pickupAt: DateTime.now().add(const Duration(days: 1)),
    price: 25000,
    thumbUrl: 'assets/images/cake2.jpeg',
    size: '도시락',
    flavor: '바닐라',
    design: '',
    lettering: '',
    notes: '',
    status: '',
  ),
  Reserve(
    customer: '생일남',
    phone: '010-5555-6666',
    pickupAt: DateTime.now().subtract(const Duration(days: 1)),
    price: 23000,
    thumbUrl: 'assets/images/cake3.jpeg',
    size: '2호',
    flavor: '딸기',
    design: '',
    lettering: '',
    notes: '',
    status: '',
  ),
  Reserve(
    customer: '서시장',
    phone: '010-7777-8888',
    pickupAt: DateTime.now().add(const Duration(days: 3)),
    price: 23000,
    thumbUrl: 'assets/images/cake4.jpeg',
    size: '3호',
    flavor: '레드벨벳',
    design: '',
    lettering: '',
    notes: '',
    status: '',
  ),
];
