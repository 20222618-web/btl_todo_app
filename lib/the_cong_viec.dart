import 'package:flutter/material.dart';
import 'mo_hinh_cong_viec.dart';

class TheCongViec extends StatelessWidget {
  final CongViec congViec;
  final VoidCallback khiChonXong;
  final VoidCallback khiBamSua;
  final VoidCallback khiBamXoa;

  const TheCongViec({
    super.key,
    required this.congViec,
    required this.khiChonXong,
    required this.khiBamSua,
    required this.khiBamXoa,
  });

  @override
  Widget build(BuildContext context) {
    final biTreHan = congViec.daTreHan;
    final dt = congViec.hanHoanThanh;
    final gioPhut = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: biTreHan ? const Color(0xFFFEF2F2) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: biTreHan ? Colors.red.shade300 : Colors.transparent),
      ),
      child: ListTile(
        leading: Checkbox(
          value: congViec.daHoanThanh,
          activeColor: const Color(0xFF0F766E),
          onChanged: (_) => khiChonXong(),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                congViec.tieuDe,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: biTreHan ? Colors.red.shade900 : Colors.black87,
                  decoration: congViec.daHoanThanh ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            if (biTreHan)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                child: const Text('TRỄ HẠN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        subtitle: Text(
          '${congViec.danhMuc} • ${congViec.mucDoUuTien} • Hạn: $gioPhut - ${dt.day}/${dt.month}',
          style: TextStyle(color: biTreHan ? Colors.red.shade700 : null),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: khiBamSua),
            IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: khiBamXoa),
          ],
        ),
      ),
    );
  }
}