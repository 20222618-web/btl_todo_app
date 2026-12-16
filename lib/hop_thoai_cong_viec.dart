import 'package:flutter/material.dart';
import 'mo_hinh_cong_viec.dart';

class HopThoaiCongViec extends StatefulWidget {
  final CongViec? congViecSua;
  final Function(String tieuDe, String danhMuc, String ghiChu, DateTime hanHoanThanh, String mucDoUuTien) khiLuu;

  const HopThoaiCongViec({super.key, this.congViecSua, required this.khiLuu});

  @override
  State<HopThoaiCongViec> createState() => _TrangThaiHopThoaiCongViec();
}

class _TrangThaiHopThoaiCongViec extends State<HopThoaiCongViec> {
  late final _oTieuDe = TextEditingController(text: widget.congViecSua?.tieuDe ?? '');
  late final _oGhiChu = TextEditingController(text: widget.congViecSua?.ghiChu ?? '');
  late String _danhMuc = widget.congViecSua?.danhMuc ?? 'Học tập';
  late String _uuTien = widget.congViecSua?.mucDoUuTien ?? 'Trung bình';
  late DateTime _ngayGioHan = widget.congViecSua?.hanHoanThanh ??
      DateTime.now().add(const Duration(hours: 1));

  @override
  void dispose() {
    _oTieuDe.dispose();
    _oGhiChu.dispose();
    super.dispose();
  }

  String _dinhDangGio(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.congViecSua == null ? 'Thêm công việc mới' : 'Chỉnh sửa công việc',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(controller: _oTieuDe, decoration: const InputDecoration(labelText: 'Tên công việc *', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: _oGhiChu, decoration: const InputDecoration(labelText: 'Ghi chú', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _danhMuc,
                  decoration: const InputDecoration(labelText: 'Danh mục', border: OutlineInputBorder()),
                  items: ['Học tập', 'Cá nhân', 'Công việc'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _danhMuc = v!),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _uuTien,
                  decoration: const InputDecoration(labelText: 'Ưu tiên', border: OutlineInputBorder()),
                  items: ['Cao', 'Trung bình', 'Thấp'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                  onChanged: (v) => setState(() => _uuTien = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ngayChon = await showDatePicker(
                      context: context,
                      initialDate: _ngayGioHan,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (ngayChon != null) {
                      setState(() {
                        _ngayGioHan = DateTime(
                          ngayChon.year, ngayChon.month, ngayChon.day,
                          _ngayGioHan.hour, _ngayGioHan.minute,
                        );
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text('${_ngayGioHan.day}/${_ngayGioHan.month}/${_ngayGioHan.year}'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final gioChon = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_ngayGioHan),
                    );
                    if (gioChon != null) {
                      setState(() {
                        _ngayGioHan = DateTime(
                          _ngayGioHan.year, _ngayGioHan.month, _ngayGioHan.day,
                          gioChon.hour, gioChon.minute,
                        );
                      });
                    }
                  },
                  icon: const Icon(Icons.access_time_rounded, size: 16),
                  label: Text(_dinhDangGio(_ngayGioHan)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              if (_oTieuDe.text.trim().isEmpty) return;
              widget.khiLuu(_oTieuDe.text.trim(), _danhMuc, _oGhiChu.text.trim(), _ngayGioHan, _uuTien);
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0F766E)),
            child: const Text('Lưu công việc'),
          ),
        ],
      ),
    );
  }
}