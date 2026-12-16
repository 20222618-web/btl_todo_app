import 'package:flutter/material.dart';
import 'mo_hinh_cong_viec.dart';

class ThanhTieuDe extends StatelessWidget implements PreferredSizeWidget {
  final List<CongViec> danhSachTreHan;
  final VoidCallback khiDangXuat;

  const ThanhTieuDe({
    super.key,
    required this.danhSachTreHan,
    required this.khiDangXuat,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _moHopThoaiTreHan(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Công việc trễ hạn', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: danhSachTreHan.isEmpty
            ? const Text('Tuyệt vời! Không có công việc nào bị trễ hạn.')
            : SizedBox(
          width: 300,
          child: ListView(
            shrinkWrap: true,
            children: danhSachTreHan.map((cv) {
              final dt = cv.hanHoanThanh;
              final gio = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(cv.tieuDe, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  'Hạn chót: $gio - ${dt.day}/${dt.month}/${dt.year}',
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final soViecTre = danhSachTreHan.length;

    return AppBar(
      backgroundColor: Colors.white,
      title: const Text('Quản Lý Công Việc Cá Nhân', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.notifications_active_outlined, color: soViecTre > 0 ? Colors.red : Colors.grey.shade700),
              tooltip: 'Cảnh báo trễ hạn',
              onPressed: () => _moHopThoaiTreHan(context),
            ),
            if (soViecTre > 0)
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: Colors.red,
                  child: Text('$soViecTre', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded, color: Colors.red),
          tooltip: 'Đăng xuất',
          onPressed: khiDangXuat,
        ),
      ],
    );
  }
}