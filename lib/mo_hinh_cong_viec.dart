class CongViec {
  final String maSo;
  String tieuDe;
  String danhMuc;
  String ghiChu;
  String mucDoUuTien;
  DateTime hanHoanThanh;
  bool daHoanThanh;

  CongViec({
    required this.maSo,
    required this.tieuDe,
    required this.danhMuc,
    this.ghiChu = '',
    required this.hanHoanThanh,
    this.mucDoUuTien = 'Trung bình',
    this.daHoanThanh = false,
  });

  // Tự động kiểm tra trễ hạn chính xác đến từng phút
  bool get daTreHan {
    if (daHoanThanh) return false;
    return hanHoanThanh.isBefore(DateTime.now());
  }

  Map<String, dynamic> sangJson() => {
    'maSo': maSo,
    'tieuDe': tieuDe,
    'danhMuc': danhMuc,
    'ghiChu': ghiChu,
    'hanHoanThanh': hanHoanThanh.toIso8601String(),
    'mucDoUuTien': mucDoUuTien,
    'daHoanThanh': daHoanThanh,
  };

  factory CongViec.tuJson(Map<String, dynamic> j) => CongViec(
    maSo: j['maSo'] ?? '',
    tieuDe: j['tieuDe'] ?? '',
    danhMuc: j['danhMuc'] ?? 'Cá nhân',
    ghiChu: j['ghiChu'] ?? '',
    hanHoanThanh: DateTime.tryParse(j['hanHoanThanh'] ?? '') ?? DateTime.now(),
    mucDoUuTien: j['mucDoUuTien'] ?? 'Trung bình',
    daHoanThanh: j['daHoanThanh'] ?? false,
  );
}