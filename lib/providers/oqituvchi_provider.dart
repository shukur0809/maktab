import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/supabase_config.dart';
import '../providers/auth_provider.dart';

// O'qituvchi ma'lumotlari
class TeacherData {
  final String staffId;
  final int todayClasses;
  final int totalStudents;
  final int todayAttendance;
  final List<Map<String, dynamic>> todaySchedule;
  final List<Map<String, dynamic>> myClasses;

  TeacherData({
    required this.staffId,
    required this.todayClasses,
    required this.totalStudents,
    required this.todayAttendance,
    required this.todaySchedule,
    required this.myClasses,
  });
}

// O'qituvchi provider
final teacherDataProvider = FutureProvider<TeacherData>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) throw Exception('User not found');

  // Staff ID ni topish
  final staffResponse = await supabase
      .from('staff')
      .select('id')
      .eq('user_id', user.id)
      .single();

  final staffId = staffResponse['id'] as String;
  final today = DateTime.now();
  final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

  // Bugungi darslar soni
  final todayClassesResponse = await supabase
      .from('schedule_sessions')
      .select('id')
      .eq('teacher_id', staffId)
      .eq('session_date', todayStr)
      .eq('is_cancelled', false);

  // Umumiy o'quvchilar soni
  final studentsResponse = await supabase
      .from('teacher_classes')
      .select('''
        class_id,
        classes!inner(
          students:enrollments(count)
        )
      ''')
      .eq('staff_id', staffId)
      .eq('is_active', true);

  int totalStudents = 0;
  for (var item in studentsResponse) {
    final classData = item['classes'] as Map<String, dynamic>;
    final students = classData['students'] as List;
    for (var s in students) {
      totalStudents += (s['count'] as int?) ?? 0;
    }
  }

  // Bugungi davomat
  final attendanceResponse = await supabase
      .from('attendance_students')
      .select('id')
      .eq('marked_by', user.id)
      .eq('attendance_date', todayStr);

  // Bugungi jadval
  final scheduleResponse = await supabase
      .from('schedule_sessions')
      .select('''
        id,
        start_time,
        end_time,
        topic,
        is_completed,
        classes!inner(name),
        subjects(name),
        rooms(name)
      ''')
      .eq('teacher_id', staffId)
      .eq('session_date', todayStr)
      .eq('is_cancelled', false)
      .order('start_time');

  // Mening sinflarim
  final myClassesResponse = await supabase
      .from('teacher_classes')
      .select('''
        id,
        classes!inner(
          id,
          name,
          code,
          enrollments(count)
        ),
        subjects(name)
      ''')
      .eq('staff_id', staffId)
      .eq('is_active', true);

  return TeacherData(
    staffId: staffId,
    todayClasses: todayClassesResponse.length,
    totalStudents: totalStudents,
    todayAttendance: attendanceResponse.length,
    todaySchedule: List<Map<String, dynamic>>.from(scheduleResponse),
    myClasses: List<Map<String, dynamic>>.from(myClassesResponse),
  );
});

// Davomat qo'yish
final attendanceServiceProvider = Provider((ref) => AttendanceService());

class AttendanceService {
  Future<void> markAttendance({
    required String studentId,
    required String classId,
    required String sessionId,
    required String status,
    String? notes,
  }) async {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    await supabase.from('attendance_students').upsert({
      'student_id': studentId,
      'class_id': classId,
      'session_id': sessionId,
      'attendance_date': todayStr,
      'status': status,
      'notes': notes,
      'marked_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getClassStudents(String classId) async {
    final response = await supabase
        .from('students')
        .select('''
          id,
          first_name,
          last_name,
          photo_url,
          enrollments!inner(
            id,
            class_id
          )
        ''')
        .eq('enrollments.class_id', classId)
        .eq('enrollments.is_active', true)
        .eq('status', 'active')
        .order('last_name');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> getSessionAttendance(String sessionId) async {
    final response = await supabase
        .from('attendance_students')
        .select('student_id, status, notes')
        .eq('session_id', sessionId);

    final Map<String, dynamic> attendance = {};
    for (var item in response) {
      attendance[item['student_id']] = {
        'status': item['status'],
        'notes': item['notes'],
      };
    }

    return attendance;
  }
}