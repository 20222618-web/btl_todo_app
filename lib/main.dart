import 'package:flutter/material.dart';
import 'dich_vu_xac_thuc.dart';
import 'man_hinh_chinh.dart';
import 'man_hinh_dang_nhap.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UngDungQuanLyCongViec());
}

class UngDungQuanLyCongViec extends StatelessWidget {
  const UngDungQuanLyCongViec({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quản Lý Công Việc Cá Nhân',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        useMaterial3: true,
      ),
      home: FutureBuilder<TaiKhoan?>(
        future: DichVuXacThuc.layTaiKhoanHienTai(),
        builder: (context, duLieu) {
          if (duLieu.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return duLieu.data != null
              ? ManHinhChinh(taiKhoanHienTai: duLieu.data!)
              : const ManHinhDangNhap();
        },
      ),
    );
  }
}