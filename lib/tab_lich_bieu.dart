import 'package:flutter/material.dart';
import 'mo_hinh_cong_viec.dart';
import 'the_cong_viec.dart';

class TabLichBieu extends StatelessWidget {
  final List<CongViec> danhSachCongViec;
  final Function(CongViec) khiChonXong;
  final Function(CongViec) khiBamSua;
  final Function(CongViec) khiBamXoa;

  const TabLichBieu({
    super.key,
    required this.danhSachCongViec,
    required this.khiChonXong,
    required this.khiBamSua,
    required this.khiBamXoa,
  });

  @override
  Widget build(BuildContext context) {
    final dsSapXep = List<CongViec>.from(danhSachCongViec)
      ..sort((a, b) => a.hanHoanThanh.compareTo(b.hanHoanThanh));

    if (dsSapXep.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('Chưa có công việc nào trong lịch biểu.'),
        ),
      );
    }

    return Column(
      children: dsSapXep
          .map((cv) => TheCongViec(
        congViec: cv,
        khiChonXong: () => khiChonXong(cv),
        khiBamSua: () => khiBamSua(cv),
        khiBamXoa: () => khiBamXoa(cv),
      ))
          .toList(),
    );
  }
}