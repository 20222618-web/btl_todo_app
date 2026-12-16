import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TaiKhoan {
  final String tenDangNhap;
  final String hoTen;
  final String matKhau;

  TaiKhoan({
    required this.tenDangNhap,
    required this.hoTen,
    required this.matKhau,
  });

  Map<String, dynamic> sangJson() => {
    'tenDangNhap': tenDangNhap,
    'hoTen': hoTen,
    'matKhau': matKhau,
  };

  factory TaiKhoan.tuJson(Map<String, dynamic> j) => TaiKhoan(
    tenDangNhap: j['tenDangNhap'] ?? '',
    hoTen: j['hoTen'] ?? '',
    matKhau: j['matKhau'] ?? '',
  );
}

class DichVuXacThuc {
  static const _khoaDanhSach = 'ds_tai_khoan_v1';
  static const _khoaHienTai = 'tai_khoan_hien_tai_v1';

  static Future<List<TaiKhoan>> _layTatCaTaiKhoan() async {
    final boNho = await SharedPreferences.getInstance();
    final duLieuTho = boNho.getString(_khoaDanhSach);
    return duLieuTho == null
        ? []
        : (jsonDecode(duLieuTho) as List).map((e) => TaiKhoan.tuJson(e)).toList();
  }

  static Future<String?> dangKy(String tenDangNhap, String hoTen, String matKhau) async {
    final ten = tenDangNhap.trim().toLowerCase();
    final tenDayDu = hoTen.trim();
    if (ten.length < 3 || tenDayDu.isEmpty || matKhau.length < 4) {
      return 'Vui lòng nhập đầy đủ (tên >= 3, mật khẩu >= 4 ký tự).';
    }
    final danhSach = await _layTatCaTaiKhoan();
    if (danhSach.any((x) => x.tenDangNhap == ten)) {
      return 'Tên đăng nhập này đã tồn tại.';
    }

    final taiKhoanMoi = TaiKhoan(tenDangNhap: ten, hoTen: tenDayDu, matKhau: matKhau);
    danhSach.add(taiKhoanMoi);

    final boNho = await SharedPreferences.getInstance();
    await boNho.setString(_khoaDanhSach, jsonEncode(danhSach.map((e) => e.sangJson()).toList()));
    await boNho.setString(_khoaHienTai, jsonEncode(taiKhoanMoi.sangJson()));
    return null;
  }

  static Future<String?> dangNhap(String tenDangNhap, String matKhau) async {
    final ten = tenDangNhap.trim().toLowerCase();
    final danhSach = await _layTatCaTaiKhoan();
    final viTri = danhSach.indexWhere((x) => x.tenDangNhap == ten && x.matKhau == matKhau);
    if (viTri == -1) return 'Sai tên đăng nhập hoặc mật khẩu.';

    final boNho = await SharedPreferences.getInstance();
    await boNho.setString(_khoaHienTai, jsonEncode(danhSach[viTri].sangJson()));
    return null;
  }

  static Future<TaiKhoan?> layTaiKhoanHienTai() async {
    final boNho = await SharedPreferences.getInstance();
    final duLieuTho = boNho.getString(_khoaHienTai);
    return duLieuTho == null ? null : TaiKhoan.tuJson(jsonDecode(duLieuTho));
  }

  static Future<void> dangXuat() async =>
      (await SharedPreferences.getInstance()).remove(_khoaHienTai);
}