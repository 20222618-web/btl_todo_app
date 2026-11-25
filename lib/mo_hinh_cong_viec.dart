import 'dart:convert';

class Task {
  String id;
  String title;
  String category;
  String note;
  DateTime dueDate;
  bool isCompleted;
  String priority; // 'Cao', 'Trung bình', 'Thấp'

  Task({
    required this.id,
    required this.title,
    required this.category,
    this.note = '',
    required this.dueDate,
    this.isCompleted = false,
    this.priority = 'Trung bình',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'note': note,
      'dueDate': dueDate.toIso8601String(),
      'isCompleted': isCompleted,
      'priority': priority,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: map['title']?.toString() ?? 'Chưa có tên',
      category: map['category']?.toString() ?? 'Tất cả',
      note: map['note']?.toString() ?? '',
      dueDate: map['dueDate'] != null
          ? (DateTime.tryParse(map['dueDate'].toString()) ?? DateTime.now())
          : DateTime.now(),
      isCompleted: map['isCompleted'] == true,
      priority: map['priority']?.toString() ?? 'Trung bình',
    );
  }

  String toJson() => json.encode(toMap());

  factory Task.fromJson(String source) => Task.fromMap(json.decode(source));
}