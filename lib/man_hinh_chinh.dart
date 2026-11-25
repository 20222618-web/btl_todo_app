import 'package:flutter/material.dart';
import 'mo_hinh_cong_viec.dart';
import 'luu_tru_cong_viec.dart';
import 'them_sua_cong_viec.dart';
import 'the_cong_viec.dart';

class ManHinhChinh extends StatefulWidget {
  const ManHinhChinh({super.key});

  @override
  State<ManHinhChinh> createState() => _ManHinhChinhState();
}

class _ManHinhChinhState extends State<ManHinhChinh> {
  List<Task> _tasks = [];
  String _selectedCategory = 'Tất cả';
  String _statusFilter = 'Tất cả';
  String _searchQuery = '';
  bool _isLoading = true;
  int _activeNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadSavedTasks();
  }

  Future<void> _loadSavedTasks() async {
    final loadedTasks = await TaskStorageService.loadTasks();
    setState(() {
      _tasks = loadedTasks;
      _isLoading = false;
    });
  }

  Future<void> _saveCurrentTasks() async {
    await TaskStorageService.saveTasks(_tasks);
  }

  void _addTask(String title, String category, String note, DateTime dueDate, String priority) {
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      category: category,
      note: note,
      dueDate: dueDate,
      priority: priority,
    );
    setState(() => _tasks.add(newTask));
    _saveCurrentTasks();
  }

  void _editTask(String id, String newTitle, String newCategory, String newNote, DateTime newDate, String newPriority) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.title = newTitle;
      task.category = newCategory;
      task.note = newNote;
      task.dueDate = newDate;
      task.priority = newPriority;
    });
    _saveCurrentTasks();
  }

  void _toggleTaskStatus(String id) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
    });
    _saveCurrentTasks();
  }

  void _deleteTask(String id) {
    setState(() => _tasks.removeWhere((t) => t.id == id));
    _saveCurrentTasks();
  }

  void _openAddModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditTaskSheet(onSave: _addTask),
    );
  }

  void _openEditModal(Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditTaskSheet(
        initialTitle: task.title,
        initialCategory: task.category,
        initialNote: task.note,
        initialDate: task.dueDate,
        initialPriority: task.priority,
        onSave: (title, category, note, dueDate, priority) {
          _editTask(task.id, title, category, note, dueDate, priority);
        },
      ),
    );
  }

  // Hộp thoại thông báo khi nhấp vào biểu tượng Chuông
  void _showNotificationDialog(int pendingCount) {
    final pendingTasks = _tasks.where((t) => !t.isCompleted).toList();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.notifications_active_rounded, color: Color(0xFF0F766E)),
            SizedBox(width: 8),
            Text('Thông báo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn có $pendingCount công việc chưa xong:',
                style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF475569), fontSize: 13),
              ),
              const SizedBox(height: 10),
              if (pendingTasks.isEmpty)
                const Text('Chúc mừng! Bạn đã hoàn thành toàn bộ công việc.', style: TextStyle(color: Colors.green, fontSize: 13))
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: pendingTasks.length > 5 ? 5 : pendingTasks.length,
                    itemBuilder: (context, index) {
                      final t = pendingTasks[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.error_outline_rounded, color: Colors.orange, size: 16),
                        title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('Hạn: ${t.dueDate.day}/${t.dueDate.month}/${t.dueDate.year}', style: const TextStyle(fontSize: 11)),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng', style: TextStyle(color: Color(0xFF0F766E), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 900;

    final filteredTasks = _tasks.where((task) {
      final matchesCategory = _selectedCategory == 'Tất cả' || task.category == _selectedCategory;
      final matchesSearch = task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          task.note.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesStatus = true;
      if (_statusFilter == 'Chưa xong') matchesStatus = !task.isCompleted;
      if (_statusFilter == 'Đã xong') matchesStatus = task.isCompleted;

      return matchesCategory && matchesSearch && matchesStatus;
    }).toList();

    final completedCount = _tasks.where((t) => t.isCompleted).length;
    final totalCount = _tasks.length;
    final pendingCount = totalCount - completedCount;
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: !isWideScreen ? Drawer(child: _buildSidebar()) : null,
      body: Row(
        children: [
          if (isWideScreen) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildHeaderBar(isWideScreen, pendingCount),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F766E)))
                      : SingleChildScrollView(
                    padding: EdgeInsets.all(isWideScreen ? 24.0 : 16.0),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: _buildMainViewByTab(totalCount, pendingCount, completedCount, progress, filteredTasks, isWideScreen),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: !isWideScreen ? _buildMobileBottomNav() : null,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddModal,
        backgroundColor: const Color(0xFF0F766E),
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
        label: Text(
          isWideScreen ? 'Thêm Task Mới' : 'Thêm Task',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildMainViewByTab(int totalCount, int pendingCount, int completedCount, double progress, List<Task> filteredTasks, bool isWideScreen) {
    if (_activeNavIndex == 2) {
      return _buildCalendarView();
    } else if (_activeNavIndex == 3) {
      return _buildAnalyticsView(totalCount, pendingCount, completedCount, progress);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeroBanner(totalCount, pendingCount, completedCount, progress, isWideScreen),
        const SizedBox(height: 16),
        _buildFilterSection(),
        const SizedBox(height: 14),
        _buildCategoryChips(),
        const SizedBox(height: 12),
        if (filteredTasks.isEmpty)
          _buildEmptyState()
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredTasks.length,
            itemBuilder: (ctx, i) {
              final task = filteredTasks[i];
              return TaskItemCard(
                task: task,
                onToggle: () => _toggleTaskStatus(task.id),
                onDelete: () => _deleteTask(task.id),
                onEdit: () => _openEditModal(task),
              );
            },
          ),
      ],
    );
  }

  Widget _buildCalendarView() {
    final sortedTasks = List<Task>.from(_tasks)..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_month_rounded, color: Color(0xFF0F766E), size: 26),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lịch biểu công việc', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  Text('Deadline theo mốc thời gian', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (sortedTasks.isEmpty)
          _buildEmptyState()
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedTasks.length,
            itemBuilder: (context, index) {
              final task = sortedTasks[index];
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF0F766E).withOpacity(0.1),
                    child: Text('${task.dueDate.day}/${task.dueDate.month}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F766E), fontSize: 10)),
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, decoration: task.isCompleted ? TextDecoration.lineThrough : null),
                  ),
                  subtitle: Text('Danh mục: ${task.category} • Ưu tiên: ${task.priority}', style: const TextStyle(fontSize: 11)),
                  trailing: Icon(
                    task.isCompleted ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                    color: task.isCompleted ? Colors.green : Colors.orange,
                    size: 20,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildAnalyticsView(int totalCount, int pendingCount, int completedCount, double progress) {
    int hocTapCount = _tasks.where((t) => t.category == 'Học tập').length;
    int caNhanCount = _tasks.where((t) => t.category == 'Cá nhân').length;
    int congViecCount = _tasks.where((t) => t.category == 'Công việc').length;

    int uuTienCao = _tasks.where((t) => t.priority == 'Cao').length;
    int uuTienTB = _tasks.where((t) => t.priority == 'Trung bình').length;
    int uuTienThap = _tasks.where((t) => t.priority == 'Thấp').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.analytics_rounded, color: Color(0xFF0F766E), size: 26),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Báo cáo & Thống kê', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  Text('Tổng hợp chỉ số năng suất', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _buildReportCard('Tỷ lệ xong', '${(progress * 100).toStringAsFixed(0)}%', Icons.pie_chart_rounded, Colors.teal)),
            const SizedBox(width: 10),
            Expanded(child: _buildReportCard('Chưa xong', '$pendingCount', Icons.assignment_late_rounded, Colors.orange)),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Phân tích theo danh mục', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              _buildCategoryProgressBar('Học tập', hocTapCount, totalCount, Colors.blue),
              const SizedBox(height: 10),
              _buildCategoryProgressBar('Cá nhân', caNhanCount, totalCount, Colors.purple),
              const SizedBox(height: 10),
              _buildCategoryProgressBar('Công việc', congViecCount, totalCount, Colors.orange),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Phân tích mức độ ưu tiên', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildPriorityChip('Ưu tiên Cao', '$uuTienCao', Colors.red),
                  _buildPriorityChip('Ưu tiên Trung bình', '$uuTienTB', Colors.orange),
                  _buildPriorityChip('Ưu tiên Thấp', '$uuTienThap', Colors.green),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReportCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 16, backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryProgressBar(String label, int count, int total, Color color) {
    double ratio = total == 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            Text('$count task (${(ratio * 100).toStringAsFixed(0)}%)', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: ratio, minHeight: 6, backgroundColor: Colors.grey.shade100, color: color),
        ),
      ],
    );
  }

  Widget _buildPriorityChip(String label, String count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(count, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF0F766E), size: 28),
              ),
              const SizedBox(width: 12),
              const Text('Task Workspace', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF0F172A))),
            ],
          ),
          const SizedBox(height: 36),
          _buildNavItem(0, Icons.grid_view_rounded, 'Dashboard'),
          _buildNavItem(1, Icons.task_alt_rounded, 'Tất cả công việc'),
          _buildNavItem(2, Icons.calendar_month_rounded, 'Lịch biểu'),
          _buildNavItem(3, Icons.analytics_rounded, 'Báo cáo thống kê'),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(16)),
            child: const Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Color(0xFF0F766E),
                  backgroundImage: AssetImage('assets/avatar.jpg'),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nguyên Vũ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text('20222618 - Bài tập lớn', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String title) {
    final isActive = _activeNavIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: () {
          setState(() => _activeNavIndex = index);
          if (Scaffold.of(context).isDrawerOpen) {
            Navigator.pop(context);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF0F766E).withOpacity(0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: isActive ? const Color(0xFF0F766E) : const Color(0xFF64748B), size: 20),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: isActive ? const Color(0xFF0F766E) : const Color(0xFF64748B),
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar(bool isWideScreen, int pendingCount) {
    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: isWideScreen ? 24 : 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (!isWideScreen)
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu_rounded, color: Color(0xFF0F172A)),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
              Text(
                'To-Do List Nâng Cao',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: isWideScreen ? 18 : 15, color: const Color(0xFF0F172A)),
              ),
            ],
          ),
          Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF64748B), size: 22),
                    onPressed: () => _showNotificationDialog(pendingCount),
                  ),
                  if (pendingCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        child: Text('$pendingCount', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 6),
              const CircleAvatar(
                radius: 14,
                backgroundColor: Color(0xFF0F766E),
                backgroundImage: AssetImage('assets/avatar.jpg'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(int totalCount, int pendingCount, int completedCount, double progress, bool isWideScreen) {
    return Container(
      padding: EdgeInsets.all(isWideScreen ? 24 : 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0F766E).withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatCard('TỔNG TASK', '$totalCount', Icons.grid_view_rounded, isWideScreen),
              _buildStatCard('ĐANG LÀM', '$pendingCount', Icons.pending_actions_rounded, isWideScreen),
              _buildStatCard('HOÀN THÀNH', '$completedCount', Icons.task_alt_rounded, isWideScreen),
            ],
          ),
          SizedBox(height: isWideScreen ? 16 : 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tiến độ', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
              Text('${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.2),
              color: const Color(0xFFFACC15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, bool isWideScreen) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isWideScreen ? 16 : 10, vertical: isWideScreen ? 12 : 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: isWideScreen ? 20 : 16),
          SizedBox(width: isWideScreen ? 8 : 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold)),
              Text(value, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: isWideScreen ? 18 : 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 40,
            child: TextField(
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Tìm công việc...',
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0F766E), size: 18),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _statusFilter,
              icon: const Icon(Icons.filter_alt_rounded, color: Color(0xFF0F766E), size: 16),
              items: ['Tất cả', 'Chưa xong', 'Đã xong'].map((st) {
                return DropdownMenuItem(
                  value: st,
                  child: Text(st, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _statusFilter = val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ['Tất cả', 'Học tập', 'Cá nhân', 'Công việc'].map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: ChoiceChip(
              label: Text(cat),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF475569),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                fontSize: 12,
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF0F766E),
              backgroundColor: Colors.white,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0)),
              ),
              onSelected: (_) => setState(() => _selectedCategory = cat),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Column(
          children: [
            Icon(Icons.task_alt_rounded, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 8),
            Text('Không có công việc nào!', style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileBottomNav() {
    return BottomNavigationBar(
      currentIndex: _activeNavIndex,
      onTap: (index) => setState(() => _activeNavIndex = index),
      selectedItemColor: const Color(0xFF0F766E),
      unselectedItemColor: const Color(0xFF64748B),
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded, size: 20), label: 'Dashboard'),
        BottomNavigationBarItem(icon: Icon(Icons.task_alt_rounded, size: 20), label: 'Công việc'),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded, size: 20), label: 'Lịch biểu'),
        BottomNavigationBarItem(icon: Icon(Icons.analytics_rounded, size: 20), label: 'Báo cáo'),
      ],
    );
  }
}