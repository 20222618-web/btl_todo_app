import 'package:flutter/material.dart';
import 'dich_vu_xac_thuc.dart';
import 'man_hinh_chinh.dart';

class ManHinhDangNhap extends StatefulWidget {
  const ManHinhDangNhap({super.key});

  @override
  State<ManHinhDangNhap> createState() => _TrangThaiManHinhDangNhap();
}

class _TrangThaiManHinhDangNhap extends State<ManHinhDangNhap> {
  bool _laCheDoDangNhap = true;
  final _oNhapHoTen = TextEditingController();
  final _oNhapTenDangNhap = TextEditingController();
  final _oNhapMatKhau = TextEditingController();

  @override
  void dispose() {
    _oNhapHoTen.dispose();
    _oNhapTenDangNhap.dispose();
    _oNhapMatKhau.dispose();
    super.dispose();
  }

  Future<void> _xuLyXacNhan() async {
    final thongBaoLoi = _laCheDoDangNhap
        ? await DichVuXacThuc.dangNhap(_oNhapTenDangNhap.text, _oNhapMatKhau.text)
        : await DichVuXacThuc.dangKy(_oNhapTenDangNhap.text, _oNhapHoTen.text, _oNhapMatKhau.text);

    if (!mounted) return;
    if (thongBaoLoi != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(thongBaoLoi), backgroundColor: Colors.red),
      );
      return;
    }

    final taiKhoan = await DichVuXacThuc.layTaiKhoanHienTai();
    if (mounted && taiKhoan != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ManHinhChinh(taiKhoanHienTai: taiKhoan)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF0F766E)]),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.task_alt_rounded, size: 48, color: Color(0xFF0F766E)),
                  const SizedBox(height: 8),
                  const Text('Không Gian Làm Việc', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Đăng nhập')),
                      ButtonSegment(value: false, label: Text('Đăng ký')),
                    ],
                    selected: {_laCheDoDangNhap},
                    onSelectionChanged: (luaChon) => setState(() => _laCheDoDangNhap = luaChon.first),
                  ),
                  const SizedBox(height: 16),
                  if (!_laCheDoDangNhap) ...[
                    TextField(controller: _oNhapHoTen, decoration: const InputDecoration(labelText: 'Họ và tên', border: OutlineInputBorder())),
                    const SizedBox(height: 12),
                  ],
                  TextField(controller: _oNhapTenDangNhap, decoration: const InputDecoration(labelText: 'Tên đăng nhập', border: OutlineInputBorder())),
                  const SizedBox(height: 12),
                  TextField(controller: _oNhapMatKhau, obscureText: true, decoration: const InputDecoration(labelText: 'Mật khẩu', border: OutlineInputBorder())),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _xuLyXacNhan,
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E), padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: Text(_laCheDoDangNhap ? 'Đăng nhập' : 'Tạo tài khoản', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}