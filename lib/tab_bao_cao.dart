import 'package:flutter/material.dart';

class TabBaoCao extends StatelessWidget {
  final int tongSo;
  final int daXong;
  final double tiLeHoanThanh;

  const TabBaoCao({
    super.key,
    required this.tongSo,
    required this.daXong,
    required this.tiLeHoanThanh,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thống kê năng suất',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Tỷ lệ hoàn thành: ${(tiLeHoanThanh * 100).toStringAsFixed(0)}% ($daXong/$tongSo công việc)',
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: tiLeHoanThanh,
              minHeight: 10,
              color: const Color(0xFF0F766E),
            ),
          ],
        ),
      ),
    );
  }
}