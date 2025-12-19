import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/oqituvchi_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../utils/date_helper.dart';
import 'attendance_page.dart';
import 'my_classes_page.dart';

class OqituvchiPage extends ConsumerWidget {
  const OqituvchiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final teacherDataAsync = ref.watch(teacherDataProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: "O'qituvchi Paneli",
        backgroundColor: Colors.orange,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(teacherDataProvider);
        },
        child: teacherDataAsync.when(
          data: (data) => _buildContent(context, user!.fullName, data),
          loading: () => const LoadingWidget(message: 'Yuklanmoqda...'),
          error: (error, stack) => CustomErrorWidget(
            message: 'Xatolik: $error',
            onRetry: () => ref.invalidate(teacherDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String userName, TeacherData data) {
    final now = DateTime.now();
    final dateStr = DateHelper.formatUzbek(now);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Salomlashish
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFFFF9800), Color(0xFFFF6F00)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assalomu alaykum,',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dateStr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Statistika kartochkalari
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            DashboardCard(
              icon: Icons.schedule,
              title: 'Bugungi darslar',
              value: '${data.todayClasses}',
              color: Colors.blue,
            ),
            DashboardCard(
              icon: Icons.people,
              title: 'Jami o\'quvchilar',
              value: '${data.totalStudents}',
              color: Colors.green,
            ),
            DashboardCard(
              icon: Icons.check_circle,
              title: 'Bugungi davomat',
              value: '${data.todayAttendance}',
              color: Colors.purple,
            ),
            DashboardCard(
              icon: Icons.class_,
              title: 'Mening sinflarim',
              value: '${data.myClasses.length}',
              color: Colors.teal,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Tez harakatlar
        const Text(
          'Tez harakatlar',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildQuickActions(context, data.staffId),
        const SizedBox(height: 24),

        // Bugungi darslar jadvali
        if (data.todaySchedule.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Bugungi darslar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  // Barcha darslarni ko'rish
                },
                child: const Text('Barchasi'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...data.todaySchedule.take(3).map((session) => _buildSessionCard(context, session, data.staffId)),
        ],
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, String staffId) {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            context: context,
            icon: Icons.checklist,
            label: 'Davomat',
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AttendancePage(staffId: staffId),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            context: context,
            icon: Icons.class_,
            label: 'Mening sinflarim',
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyClassesPage(staffId: staffId),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, Map<String, dynamic> session, String staffId) {
    final className = session['classes']?['name'] ?? 'N/A';
    final subjectName = session['subjects']?['name'] ?? 'N/A';
    final roomName = session['rooms']?['name'] ?? 'N/A';
    final topic = session['topic'] ?? '';
    final startTime = session['start_time'] ?? '';
    final endTime = session['end_time'] ?? '';
    final isCompleted = session['is_completed'] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AttendancePage(
                staffId: staffId,
                sessionId: session['id'],
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check_circle : Icons.schedule,
                      color: isCompleted ? Colors.green : Colors.orange,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          className,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          subjectName,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$startTime - $endTime',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              if (topic.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  topic,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.room, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    roomName,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}