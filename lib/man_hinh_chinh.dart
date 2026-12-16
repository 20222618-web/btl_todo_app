import 'dart:async';
import 'package:flutter/material.dart';
import 'dich_vu_xac_thuc.dart';
import 'mo_hinh_cong_viec.dart';
import 'luu_tru_cong_viec.dart';
import 'hop_thoai_cong_viec.dart';
import 'man_hinh_dang_nhap.dart';
import 'thanh_tieu_de.dart';
import 'khung_thong_ke.dart';
import 'bo_loc_cong_viec.dart';
import 'the_cong_viec.dart';
import 'tab_lich_bieu.dart';
import 'tab_bao_cao.dart';

class ManHinhChinh extends StatefulWidget {
  final TaiKhoan taiKhoanHienTai;
  const ManHinhChinh({super.key, required this.taiKhoanHienTai});

  @override
  State<ManHinhChinh> createState() => _TrangThaiManHinhChinh();
}

class _TrangThaiManHinhChinh extends State<ManHinhChinh> {
  List<CongViec> _danhSachCongViec = [];
  String _locDanhMuc = 'Tất cả', _locTrangThai = 'Tất cả', _tuKhoaTimKiem = '';
  int _tabHienTai = 0;
  Timer? _boDemThoiGian;

  @override
  void initState() {
    super.initState();
    LuuTruCongViec.taiDanhSach(widget.taiKhoanHienTai.tenDangNhap).then((ds) {
      setState(() => _danhSachCongViec = ds);
      final soViecTre = ds.where((cv) => cv.daTreHan).length;
      if (soViecTre > 0 && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cảnh báo: Bạn đang có $soViecTre công việc bị trễ hạn!'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    });
    _boDemThoiGian = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _boDemThoiGian?.cancel();
    super.dispose();
  }

  void _capNhatVaLuu() {
    setState(() {});
    LuuTruCongViec.luuDanhSach(widget.taiKhoanHienTai.tenDangNhap, _danhSachCongViec);
  }

  void _moHopThoai([CongViec? congViecSua]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => HopThoaiCongViec(
        congViecSua: congViecSua,
        khiLuu: (tieuDe, danhMuc, ghiChu, ngayHan, uuTien) {
          if (congViecSua == null) {
            _danhSachCongViec.add(CongViec(
              maSo: DateTime.now().millisecondsSinceEpoch.toString(),
              tieuDe: tieuDe,
              danhMuc: danhMuc,
              ghiChu: ghiChu,
              hanHoanThanh: ngayHan,
              mucDoUuTien: uuTien,
            ));
          } else {
            congViecSua..tieuDe = tieuDe..danhMuc = danhMuc..ghiChu = ghiChu..hanHoanThanh = ngayHan..mucDoUuTien = uuTien;
          }
          _capNhatVaLuu();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final manHinhRong = MediaQuery.of(context).size.width > 850;
    final soViecXong = _danhSachCongViec.where((cv) => cv.daHoanThanh).length;
    final dsTreHan = _danhSachCongViec.where((cv) => cv.daTreHan).toList();
    final tongSoViec = _danhSachCongViec.length;
    final tiLeHoanThanh = tongSoViec == 0 ? 0.0 : soViecXong / tongSoViec;

    final dsLoc = _danhSachCongViec.where((cv) {
      final khopDM = _locDanhMuc == 'Tất cả' || cv.danhMuc == _locDanhMuc;
      final khopTK = cv.tieuDe.toLowerCase().contains(_tuKhoaTimKiem.toLowerCase());
      final khopTT = _locTrangThai == 'Tất cả' || (_locTrangThai == 'Đã xong' ? cv.daHoanThanh : !cv.daHoanThanh);
      return khopDM && khopTK && khopTT;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: ThanhTieuDe(
        danhSachTreHan: dsTreHan,
        khiDangXuat: () async {
          await DichVuXacThuc.dangXuat();
          if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ManHinhDangNhap()));
        },
      ),
      body: Row(
        children: [
          if (manHinhRong)
            NavigationRail(
              selectedIndex: _tabHienTai,
              onDestinationSelected: (i) => setState(() => _tabHienTai = i),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), label: Text('Tổng quan')),
                NavigationRailDestination(icon: Icon(Icons.calendar_month_outlined), label: Text('Lịch biểu')),
                NavigationRailDestination(icon: Icon(Icons.pie_chart_outline), label: Text('Báo cáo')),
              ],
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_tabHienTai == 0) ...[
                  KhungThongKe(hoTen: widget.taiKhoanHienTai.hoTen, tongSo: tongSoViec, dangLam: tongSoViec - soViecXong, daXong: soViecXong, tiLeHoanThanh: tiLeHoanThanh),
                  const SizedBox(height: 14),
                  BoLocCongViec(
                    locTrangThai: _locTrangThai,
                    locDanhMuc: _locDanhMuc,
                    khiTimKiem: (v) => setState(() => _tuKhoaTimKiem = v),
                    khiDoiTrangThai: (v) => setState(() => _locTrangThai = v),
                    khiDoiDanhMuc: (v) => setState(() => _locDanhMuc = v),
                  ),
                  const SizedBox(height: 12),
                  ...dsLoc.map((cv) => TheCongViec(
                    congViec: cv,
                    khiChonXong: () { cv.daHoanThanh = !cv.daHoanThanh; _capNhatVaLuu(); },
                    khiBamSua: () => _moHopThoai(cv),
                    khiBamXoa: () { _danhSachCongViec.remove(cv); _capNhatVaLuu(); },
                  )),
                ] else if (_tabHienTai == 1)
                  TabLichBieu(
                    danhSachCongViec: _danhSachCongViec,
                    khiChonXong: (cv) { cv.daHoanThanh = !cv.daHoanThanh; _capNhatVaLuu(); },
                    khiBamSua: _moHopThoai,
                    khiBamXoa: (cv) { _danhSachCongViec.remove(cv); _capNhatVaLuu(); },
                  )
                else
                  TabBaoCao(tongSo: tongSoViec, daXong: soViecXong, tiLeHoanThanh: tiLeHoanThanh),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: manHinhRong
          ? null
          : BottomNavigationBar(
        currentIndex: _tabHienTai,
        onTap: (i) => setState(() => _tabHienTai = i),
        selectedItemColor: const Color(0xFF0F766E),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Tổng quan'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Lịch biểu'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Báo cáo'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _moHopThoai(),
        backgroundColor: const Color(0xFF0F766E),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Thêm việc', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}