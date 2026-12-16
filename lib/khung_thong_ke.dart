import 'package:flutter/material.dart';

class KhungThongKe extends StatelessWidget {
  final String hoTen;
  final int tongSo;
  final int dangLam;
  final int daXong;
  final double tiLeHoanThanh;

  const KhungThongKe({
    super.key,
    required this.hoTen,
    required this.tongSo,
    required this.dangLam,
    required this.daXong,
    required this.tiLeHoanThanh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F766E), Color(0xFF14B8A6)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Xin chào, $hoTen!', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _oChiSo('Tổng việc', '$tongSo'),
              _oChiSo('Đang làm', '$dangLam'),
              _oChiSo('Hoàn thành', '$daXong'),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(value: tiLeHoanThanh, minHeight: 7, backgroundColor: Colors.black26, color: Colors.amber),
        ],
      ),
    );
  }

  Widget _oChiSo(String nhan, String giaTri) => Column(
    children: [
      Text(giaTri, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      Text(nhan, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ],
  );
}