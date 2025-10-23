import 'package:flutter/material.dart';

class MyStorePage extends StatefulWidget {
  const MyStorePage({super.key});

  @override
  State<MyStorePage> createState() => _MyStorePageState();
}

class _MyStorePageState extends State<MyStorePage> {
  final List<_CheckItem> _items = [
    _CheckItem(text: '재료 주문'),
    _CheckItem(text: '공과금 납부'),
    _CheckItem(text: '케이크 박스, 시트 재고 확인'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF6ED),
      body: Stack(
        children: [
          // ===== 상단 콘텐츠 =====
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cake Shop',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Representative',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Account Information',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 버튼 2개 (매장 정보 수정 / 로그아웃)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            minimumSize: const Size.fromHeight(56),
                          ),
                          onPressed: () {},
                          child: const Text(
                            '매장 정보 수정',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            side: const BorderSide(color: Colors.black12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            minimumSize: const Size.fromHeight(56),
                          ),
                          onPressed: () {
                            // 기능 넣지 말라고 하셨으니 비워둠
                          },
                          child: const Text(
                            '로그아웃',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ===== 아래에서 끌어올리는 체크리스트 =====
          _ChecklistBottomSheet(
            items: _items,
            onToggle: (i, v) =>
                setState(() => _items[i] = _items[i].copyWith(done: v)),
            onTextChanged: (i, v) =>
                setState(() => _items[i] = _items[i].copyWith(text: v)),
            onDelete: (i) => setState(() => _items.removeAt(i)),
            onAdd: () => setState(() => _items.add(_CheckItem(text: '새 항목'))),
          ),
        ],
      ),
    );
  }
}

// ===== 모델 =====
class _CheckItem {
  final String text;
  final bool done;
  const _CheckItem({required this.text, this.done = false});

  _CheckItem copyWith({String? text, bool? done}) =>
      _CheckItem(text: text ?? this.text, done: done ?? this.done);
}

// ===== 드래그 가능한 바텀시트(체크리스트) =====
class _ChecklistBottomSheet extends StatelessWidget {
  const _ChecklistBottomSheet({
    required this.items,
    required this.onToggle,
    required this.onTextChanged,
    required this.onDelete,
    required this.onAdd,
  });

  final List<_CheckItem> items;
  final void Function(int index, bool value) onToggle;
  final void Function(int index, String value) onTextChanged;
  final void Function(int index) onDelete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.12, // 접힌 높이
      minChildSize: 0.10,
      maxChildSize: 0.60, // 최대 펼침 높이
      builder: (context, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFAF6ED),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // 그립 핸들
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 8),

              // 헤더
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text(
                      'Check List',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: '항목 추가',
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: onAdd,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Colors.black26),

              // 리스트
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return Dismissible(
                      key: ValueKey('check_{$i}_${item.text}_${item.done}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE7EF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete_outline),
                      ),
                      onDismissed: (_) => onDelete(i),
                      child: _EditableChecklistTile(
                        text: item.text,
                        done: item.done,
                        onChanged: (v) => onToggle(i, v),
                        onTextChanged: (v) => onTextChanged(i, v),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ===== 개별 체크리스트 타일(체크/수정 가능) =====
class _EditableChecklistTile extends StatelessWidget {
  const _EditableChecklistTile({
    required this.text,
    required this.done,
    required this.onChanged,
    required this.onTextChanged,
  });

  final String text;
  final bool done;
  final ValueChanged<bool> onChanged;
  final ValueChanged<String> onTextChanged;

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: text);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        children: [
          Checkbox(
            value: done,
            onChanged: (v) => onChanged(v ?? false),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onTextChanged,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: '항목 입력',
              ),
              style: TextStyle(
                decoration: done
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
                color: done ? Colors.black38 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
