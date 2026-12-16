import 'package:flutter/material.dart';

class BoLocCongViec extends StatelessWidget {
  final String locTrangThai;
  final String locDanhMuc;
  final ValueChanged<String> khiTimKiem;
  final ValueChanged<String> khiDoiTrangThai;
  final ValueChanged<String> khiDoiDanhMuc;

  const BoLocCongViec({
    super.key,
    required this.locTrangThai,
    required this.locDanhMuc,
    required this.khiTimKiem,
    required this.khiDoiTrangThai,
    required this.khiDoiDanhMuc,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm công việc...',
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                onChanged: khiTimKiem,
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: locTrangThai,
              items: ['Tất cả', 'Chưa xong', 'Đã xong']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                if (v != null) khiDoiTrangThai(v);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['Tất cả', 'Học tập', 'Cá nhân', 'Công việc'].map((dm) {
            return ChoiceChip(
              label: Text(dm),
              selected: locDanhMuc == dm,
              selectedColor: const Color(0xFF0F766E),
              labelStyle: TextStyle(color: locDanhMuc == dm ? Colors.white : Colors.black87),
              onSelected: (_) => khiDoiDanhMuc(dm),
            );
          }).toList(),
        ),
      ],
    );
  }
}