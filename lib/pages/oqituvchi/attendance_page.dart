import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/oqituvchi_provider.dart';
import '../../widgets/common_widgets.dart';

class AttendancePage extends ConsumerStatefulWidget {
  final String staffId;
  final String? sessionId;

  const AttendancePage({
    super.key,
    required this.staffId,
    this.sessionId,
  });

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  String? selectedClassId;
  String? selectedSessionId;
  Map<String, Map<String, dynamic>> attendance = {};
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    selectedSessionId = widget.sessionId;
  }

  @override
  Widget build(BuildContext context) {
    final teacherDataAsync = ref.watch(teacherDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Davomat qo\'yish'),
        backgroundColor: Colors.orange,
      ),
      body: teacherDataAsync.when(
        data: (data) {
          if (selectedClassId == null && data.myClasses.isNotEmpty) {
            return _buildClassSelection(data.myClasses);
          } else if (selectedClassId != null) {
            return _buildAttendanceForm();
          }
          return const EmptyStateWidget(
            message: 'Sizga biriktirilgan sinflar topilmadi',
            icon: Icons.class_,
          );
        },
        loading: () => const LoadingWidget(),
        error: (error, stack) => CustomErrorWidget(
          message: 'Xatolik: $error',
          onRetry: () => ref.invalidate(teacherDataProvider),
        ),
      ),
      floatingActionButton: selectedClassId != null
          ? FloatingActionButton.extended(
              onPressed: isSaving ? null : _saveAttendance,
              backgroundColor: Colors.orange,
              icon: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(isSaving ? 'Saqlanmoqda...' : 'Saqlash'),
            )
          : null,
    );
  }

  Widget _buildClassSelection(List<Map<String, dynamic>> classes) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classes.length,
      itemBuilder: (context, index) {
        final classData = classes[index];
        final classInfo = classData['classes'] as Map<String, dynamic>;
        final className = classInfo['name'] ?? 'N/A';
        final classCode = classInfo['code'] ?? '';
        final subjectName = classData['subjects']?['name'] ?? 'N/A';

        final enrollments = classInfo['enrollments'] as List?;
        final studentCount = enrollments?.isNotEmpty == true
            ? enrollments!.first['count'] ?? 0
            : 0;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.class_, color: Colors.orange),
            ),
            title: Text(
              className,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (classCode.isNotEmpty) Text('Kod: $classCode'),
                Text('Fan: $subjectName'),
                Text('O\'quvchilar: $studentCount ta'),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              setState(() {
                selectedClassId = classInfo['id'];
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildAttendanceForm() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ref
          .read(attendanceServiceProvider)
          .getClassStudents(selectedClassId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingWidget(message: 'O\'quvchilar yuklanmoqda...');
        }

        if (snapshot.hasError) {
          return CustomErrorWidget(
            message: 'Xatolik: ${snapshot.error}',
            onRetry: () => setState(() {}),
          );
        }

        final students = snapshot.data ?? [];

        if (students.isEmpty) {
          return const EmptyStateWidget(
            message: 'Bu sinfda o\'quvchilar topilmadi',
            icon: Icons.person_off,
          );
        }

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.orange.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildQuickButton('Barchasi', 'present'),
                  _buildQuickButton('Yo\'q', 'absent'),
                  _buildQuickButton('Kech qoldi', 'late'),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: students.length,
                itemBuilder: (context, index) {
                  return _buildStudentCard(students[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickButton(String label, String status) {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          for (var key in attendance.keys) {
            attendance[key] = {'status': status, 'notes': null};
          }
        });
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.orange,
        side: const BorderSide(color: Colors.orange),
      ),
      child: Text(label),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> student) {
    final studentId = student['id'] as String;
    final firstName = student['first_name'] ?? '';
    final lastName = student['last_name'] ?? '';
    final photoUrl = student['photo_url'] as String?;

    final currentStatus = attendance[studentId]?['status'] ?? 'present';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.orange.withOpacity(0.2),
              backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
              child: photoUrl == null
                  ? Text(
                      firstName.isNotEmpty ? firstName[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$firstName $lastName',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _getStatusText(currentStatus),
                    style: TextStyle(
                      fontSize: 14,
                      color: _getStatusColor(currentStatus),
                    ),
                  ),
                ],
              ),
            ),
            _buildStatusButton(studentId, 'present', Icons.check_circle, Colors.green),
            const SizedBox(width: 8),
            _buildStatusButton(studentId, 'late', Icons.access_time, Colors.orange),
            const SizedBox(width: 8),
            _buildStatusButton(studentId, 'absent', Icons.cancel, Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton(
    String studentId,
    String status,
    IconData icon,
    Color color,
  ) {
    final isSelected = attendance[studentId]?['status'] == status;

    return IconButton(
      onPressed: () {
        setState(() {
          attendance[studentId] = {'status': status, 'notes': null};
        });
      },
      icon: Icon(icon),
      color: isSelected ? color : Colors.grey,
      style: IconButton.styleFrom(
        backgroundColor: isSelected ? color.withOpacity(0.1) : null,
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'present':
        return 'Keldi';
      case 'absent':
        return 'Kelmadi';
      case 'late':
        return 'Kech qoldi';
      default:
        return 'Noma\'lum';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'present':
        return Colors.green;
      case 'absent':
        return Colors.red;
      case 'late':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Future<void> _saveAttendance() async {
    if (attendance.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Davomatni belgilang')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final service = ref.read(attendanceServiceProvider);

      for (var entry in attendance.entries) {
        await service.markAttendance(
          studentId: entry.key,
          classId: selectedClassId!,
          sessionId: selectedSessionId ?? '',
          status: entry.value['status'],
          notes: entry.value['notes'],
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Davomat muvaffaqiyatli saqlandi'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Xatolik: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }
}