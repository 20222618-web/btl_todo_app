import 'package:flutter/material.dart';
import 'mo_hinh_cong_viec.dart';

class TaskItemCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskItemCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Học tập':
        return const Color(0xFF2563EB);
      case 'Công việc':
        return const Color(0xFFD97706);
      case 'Cá nhân':
        return const Color(0xFF9333EA);
      default:
        return const Color(0xFF0D9488);
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Cao':
        return const Color(0xFFEF4444);
      case 'Trung bình':
        return const Color(0xFFF59E0B);
      case 'Thấp':
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Học tập':
        return Icons.menu_book_rounded;
      case 'Công việc':
        return Icons.business_center_rounded;
      case 'Cá nhân':
        return Icons.person_rounded;
      default:
        return Icons.bookmark_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = !task.isCompleted && task.dueDate.isBefore(now);
    final isToday = !task.isCompleted &&
        task.dueDate.year == now.year &&
        task.dueDate.month == now.month &&
        task.dueDate.day == now.day;

    final catColor = _getCategoryColor(task.category);
    final priorityColor = _getPriorityColor(task.priority);

    final hourStr = task.dueDate.hour.toString().padLeft(2, '0');
    final minuteStr = task.dueDate.minute.toString().padLeft(2, '0');
    final formattedDateTime = '$hourStr:$minuteStr • ${task.dueDate.day}/${task.dueDate.month}/${task.dueDate.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: task.isCompleted
            ? const Color(0xFFF1F5F9)
            : (isOverdue ? const Color(0xFFFFF1F2) : Colors.white),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: isOverdue
              ? const Color(0xFFFECDD3)
              : (task.isCompleted ? Colors.transparent : const Color(0xFFE2E8F0)),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                color: task.isCompleted ? Colors.grey.shade400 : priorityColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: onToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: task.isCompleted ? const Color(0xFF0F766E) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: task.isCompleted ? const Color(0xFF0F766E) : const Color(0xFFCBD5E1),
                              width: 2,
                            ),
                          ),
                          child: task.isCompleted
                              ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                      color: task.isCompleted ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: priorityColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.flag_rounded, size: 12, color: priorityColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        task.priority,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: priorityColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (task.note.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                task.note,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: catColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(_getCategoryIcon(task.category), size: 13, color: catColor),
                                      const SizedBox(width: 5),
                                      Text(
                                        task.category,
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: catColor),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 14,
                                      color: isOverdue ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      formattedDateTime,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isOverdue ? FontWeight.bold : FontWeight.w500,
                                        color: isOverdue ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                                      ),
                                    ),
                                    if (isOverdue) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFE4E6),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'Quá hạn',
                                          style: TextStyle(fontSize: 10, color: Color(0xFFE11D48), fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ] else if (isToday) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'Hôm nay',
                                          style: TextStyle(fontSize: 10, color: Color(0xFFD97706), fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Color(0xFF3B82F6), size: 20),
                            onPressed: onEdit,
                            splashRadius: 20,
                            tooltip: 'Chỉnh sửa',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 20),
                            onPressed: onDelete,
                            splashRadius: 20,
                            tooltip: 'Xóa',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}