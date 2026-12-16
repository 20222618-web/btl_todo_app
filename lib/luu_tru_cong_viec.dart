import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'mo_hinh_cong_viec.dart';

class LuuTruCongViec {
  static String _taoKhoa(String tenDangNhap) =>
      'ds_cong_viec_${tenDangNhap.trim().toLowerCase()}';

  static Future<void> luuDanhSach(String tenDangNhap, List<CongViec> danhSach) async {
    final boNho = await SharedPreferences.getInstance();
    await boNho.setString(
      _taoKhoa(tenDangNhap),
      jsonEncode(danhSach.map((e) => e.sangJson()).toList()),
    );
  }

  static Future<List<CongViec>> taiDanhSach(String tenDangNhap) async {
    final boNho = await SharedPreferences.getInstance();
    final duLieuTho = boNho.getString(_taoKhoa(tenDangNhap));
    return duLieuTho == null
        ? []
        : (jsonDecode(duLieuTho) as List).map((e) => CongViec.tuJson(e)).toList();
  }
}