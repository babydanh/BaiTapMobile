import 'package:flutter/material.dart';

class CounterStatefulWidget extends StatefulWidget {
  const CounterStatefulWidget({super.key});
  @override
  State<CounterStatefulWidget> createState() => _CounterStatefulWidgetState();
}

class _CounterStatefulWidgetState extends State<CounterStatefulWidget> {
  int _counter = 0;

  // Thay đổi logic từ Tăng sang Giảm
  void _decrement() => setState(() => _counter--);

  // Thêm logic Reset về 0
  void _reset() => setState(() => _counter = 0);

  @override
  Widget build(BuildContext context) => Column( // Đổi thành Column để có không gian cho 2 nút
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Text('StatefulWidget: '),
          Text('$_counter', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          ElevatedButton(
            onPressed: _decrement,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Giảm'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _reset,
            child: const Text('Reset'),
          ),
        ],
      ),
    ],
  );
}