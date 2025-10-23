import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:ui';

class SalesOverviewPage extends StatefulWidget {
  const SalesOverviewPage({super.key});

  @override
  State<SalesOverviewPage> createState() => _SalesOverviewPageState();
}

class _SalesOverviewPageState extends State<SalesOverviewPage> {
  String _range = '이번주'; // 어제/오늘/이번주/이번달/기간
  DateTimeRange? _custom;

  // ------- Mock Data -------
  // 일자별 매출(최근 14일)
  final List<_DayRevenue> _daily = List.generate(14, (i) {
    final day = DateTime.now().subtract(Duration(days: 13 - i));
    final value = 150000 + (i * 17000) % 210000; // 가짜 매출
    return _DayRevenue(day, value.toDouble());
  });

  // 상품별 매출 Top N
  final List<_ProductStat> _topProducts = const [
    _ProductStat('딸기생크림 케이크', 38, 1850000),
    _ProductStat('초코 레이어', 24, 1290000),
    _ProductStat('레드벨벳', 19, 990000),
    _ProductStat('도시락 케이크', 17, 680000),
  ];

  @override
  Widget build(BuildContext context) {
    final ivory = const Color(0xFFFFF8E8);
    final beige = const Color(0xFFF7EEDB);
    final pink = const Color(0xFFFFE7EF);

    final filtered = _applyFilter(_daily);
    final total = filtered.fold<double>(0, (p, e) => p + e.amount);
    final avg = filtered.isEmpty ? 0 : total / filtered.length;
    final maxVal = filtered.isEmpty
        ? 0
        : filtered.map((e) => e.amount).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '매출 현황',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: '기간 선택',
            onPressed: () async {
              final picked = await _pickRange(context, _custom);
              if (picked != null) {
                setState(() {
                  _custom = picked;
                  _range = '기간';
                });
              }
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _QuickRangeChips(
                selected: _range,
                onSelect: (v) => setState(() => _range = v),
              ),
            ),
          ),

          // KPI 카드 3개
          SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: _KpiCard(title: '총 매출', value: _won(total), bg: ivory),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    title: '평균 일매출',
                    value: _won(avg.toDouble()),
                    bg: beige,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiCard(
                    title: '최고 일매출',
                    value: _won(maxVal.toDouble()),
                    bg: pink,
                  ),
                ),
              ],
            ),
          ),

          // 매출 추이 그래프
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _SectionCard(
                title: '매출 추이',
                child: SizedBox(
                  height: 200,
                  child: _RevenueBarChart(data: filtered),
                ),
              ),
            ),
          ),

          // 요약 테이블
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _SummaryRow(
                leftTitle: '주문 수',
                leftValue: filtered.length.toString(),
                rightTitle: '객단가(평균)',
                rightValue: filtered.isEmpty
                    ? '-'
                    : _won(avg * 0.65), // 대략값(모의)
              ),
            ),
          ),

          // Top 상품
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: _SectionCard(
                title: '베스트 상품',
                child: Column(
                  children: [
                    for (final p in _topProducts)
                      _TopProductTile(
                        name: p.name,
                        count: p.count,
                        revenue: p.revenue,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_DayRevenue> _applyFilter(List<_DayRevenue> items) {
    if (_range == '기간' && _custom != null) {
      final s = DateTime(
        _custom!.start.year,
        _custom!.start.month,
        _custom!.start.day,
      );
      final e = DateTime(
        _custom!.end.year,
        _custom!.end.month,
        _custom!.end.day,
        23,
        59,
        59,
      );
      return items
          .where(
            (d) =>
                d.date.isAfter(s.subtract(const Duration(seconds: 1))) &&
                d.date.isBefore(e.add(const Duration(seconds: 1))),
          )
          .toList();
    }

    DateTime now = DateTime.now();
    late DateTime start;
    late DateTime end;

    switch (_range) {
      case '어제':
        start = DateTime(now.year, now.month, now.day - 1);
        end = DateTime(now.year, now.month, now.day);
        break;
      case '오늘':
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 1));
        break;
      case '이번주':
        final weekday = now.weekday; // 월=1
        start = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: weekday - 1));
        end = start.add(const Duration(days: 7));
        break;
      case '이번달':
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1);
        break;
      default:
        start = DateTime(now.year, now.month, now.day);
        end = start.add(const Duration(days: 7));
    }

    return items
        .where((d) => d.date.isAfter(start) && d.date.isBefore(end))
        .toList();
  }

  Future<DateTimeRange?> _pickRange(
    BuildContext context,
    DateTimeRange? initial,
  ) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 1);

    // 아이보리 계열
    const ivory = Color(0xFFFFF5E6);
    const ivoryDark = Color.fromARGB(255, 198, 182, 157);

    return await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange:
          initial ??
          DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now),
      helpText: '기간 선택',
      saveText: 'OK',
      builder: (context, child) {
        final base = Theme.of(context);
        return Theme(
          data: base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primary: ivoryDark,
              onPrimary: Colors.black87,
              surface: ivory,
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

  static String _won(double v) => NumberFormat('#,###원').format(v.round());
}

// ===================== UI Bits =====================

class _QuickRangeChips extends StatelessWidget {
  const _QuickRangeChips({required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = ['어제', '오늘', '이번주', '이번달', '기간'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((t) {
          final active = t == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(t),
              selected: active,
              selectedColor: Colors.pink[50],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
                side: BorderSide(
                  color: active
                      ? const Color.fromARGB(255, 246, 191, 209)
                      : const Color(0xFFFFE0E0),
                ),
              ),
              onSelected: (_) => onSelect(t),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.title, required this.value, required this.bg});
  final String title;
  final String value;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    // (선택) 이 구역만 텍스트 확대를 살짝 제한
    final media = MediaQuery.of(context);
    final capped = media.textScaleFactor.clamp(1.0, 1.2);

    return MediaQuery(
      data: media.copyWith(textScaleFactor: capped),
      child: Container(
        // height 고정 제거 -> 최소 높이로 변경
        constraints: const BoxConstraints(minHeight: 96),
        decoration: BoxDecoration(
          color: bg,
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade700, height: 1.1),
            ),
            const SizedBox(height: 8), // 간격 조금 넉넉히
            // 값은 공간을 넘치면 자동 축소
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.brown.shade100),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.leftTitle,
    required this.leftValue,
    required this.rightTitle,
    required this.rightValue,
  });
  final String leftTitle, leftValue, rightTitle, rightValue;

  @override
  Widget build(BuildContext context) {
    final box = (String title, String value) => Expanded(
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFFF7EEDB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.brown.shade100),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: Colors.grey.shade700)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );

    return Row(
      children: [
        box(leftTitle, leftValue),
        const SizedBox(width: 12),
        box(rightTitle, rightValue),
      ],
    );
  }
}

class _TopProductTile extends StatelessWidget {
  const _TopProductTile({
    required this.name,
    required this.count,
    required this.revenue,
  });
  final String name;
  final int count;
  final int revenue;

  @override
  Widget build(BuildContext context) {
    final won = NumberFormat('#,###원').format(revenue);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE7EF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.pink.shade100),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(name, overflow: TextOverflow.ellipsis, maxLines: 1),
          ),
          Text('x$count', style: TextStyle(color: Colors.grey.shade700)),
          const SizedBox(width: 8),
          Text(won, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

// ===================== Mini Bar Chart =====================

class _RevenueBarChart extends StatelessWidget {
  const _RevenueBarChart({required this.data});
  final List<_DayRevenue> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('데이터가 없습니다.'));
    }
    return LayoutBuilder(
      builder: (context, c) =>
          CustomPaint(painter: _BarPainter(data), size: Size(c.maxWidth, 200)),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.data);
  final List<_DayRevenue> data;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFFFF8E8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      bg,
    );

    final maxVal = data
        .map((e) => e.amount)
        .fold<double>(0, (p, v) => v > p ? v : p);
    if (maxVal <= 0) return;

    final barW = size.width / (data.length * 1.6);
    final gap = barW * 0.6;
    final chartH = size.height - 28; // 라벨 여유
    final baseY = chartH;

    final barPaint = Paint()..color = const Color(0xFFFFC8D9);
    final labelStyle = const TextStyle(fontSize: 10, color: Colors.black54);
    final tp = TextPainter(
      textAlign: TextAlign.center,
      //textDirection: TextDirection.leftToRight,
    );

    for (int i = 0; i < data.length; i++) {
      final x = (barW + gap) * i + gap;
      final h = (data[i].amount / maxVal) * (chartH - 8);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, baseY - h, barW, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, barPaint);

      // x 라벨(일자)
      final label = DateFormat('M/d').format(data[i].date);
      tp.text = TextSpan(text: label, style: labelStyle);
      tp.layout(maxWidth: barW + gap);
      tp.paint(
        canvas,
        Offset(x - (gap * .2.toDouble()), chartH + 4.toDouble()),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) =>
      oldDelegate.data != data;
}

// ===================== Models =====================

class _DayRevenue {
  final DateTime date;
  final double amount;
  _DayRevenue(this.date, this.amount);
}

class _ProductStat {
  final String name;
  final int count;
  final int revenue;
  const _ProductStat(this.name, this.count, this.revenue);
}
