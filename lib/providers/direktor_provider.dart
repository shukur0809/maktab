import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/supabase_config.dart';

// Direktor ma'lumotlari
class DirectorData {
  final int totalStudents;
  final int totalTeachers;
  final int totalClasses;
  final double monthlyRevenue;
  final double monthlyExpenses;
  final int activeStudents;
  final int inactiveStudents;
  final List<Map<String, dynamic>> classStats;
  final List<Map<String, dynamic>> recentPayments;
  final List<Map<String, dynamic>> topExpenses;

  DirectorData({
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalClasses,
    required this.monthlyRevenue,
    required this.monthlyExpenses,
    required this.activeStudents,
    required this.inactiveStudents,
    required this.classStats,
    required this.recentPayments,
    required this.topExpenses,
  });
}

// Direktor provider
final directorDataProvider = FutureProvider<DirectorData>((ref) async {
  final now = DateTime.now();
  final currentMonth = now.month;
  final currentYear = now.year;

  // Umumiy o'quvchilar
  final studentsResponse = await supabase
      .from('students')
      .select('id, status');

  final totalStudents = studentsResponse.length;
  final activeStudents = studentsResponse.where((s) => s['status'] == 'active').length;
  final inactiveStudents = totalStudents - activeStudents;

  // O'qituvchilar
  final teachersResponse = await supabase
      .from('staff')
      .select('id')
      .eq('is_teacher', true)
      .eq('status', 'active');

  // Sinflar
  final classesResponse = await supabase
      .from('classes')
      .select('id')
      .eq('is_active', true);

  // Oylik daromad
  final revenueResponse = await supabase
      .from('payments')
      .select('final_amount')
      .eq('payment_status', 'paid')
      .gte('payment_date', '$currentYear-${currentMonth.toString().padLeft(2, '0')}-01');

  final monthlyRevenue = revenueResponse.fold<double>(
    0,
    (sum, item) => sum + ((item['final_amount'] as num?)?.toDouble() ?? 0),
  );

  // Oylik xarajatlar
  final expensesResponse = await supabase
      .from('expenses')
      .select('amount')
      .gte('expense_date', '$currentYear-${currentMonth.toString().padLeft(2, '0')}-01');

  final monthlyExpenses = expensesResponse.fold<double>(
    0,
    (sum, item) => sum + ((item['amount'] as num?)?.toDouble() ?? 0),
  );

  // Sinf statistikasi
  final classStatsResponse = await supabase
      .from('classes')
      .select('''
        id,
        name,
        code,
        enrollments!inner(count)
      ''')
      .eq('is_active', true)
      .order('name');

  // So'nggi to'lovlar
  final recentPaymentsResponse = await supabase
      .from('payments')
      .select('''
        id,
        final_amount,
        payment_date,
        payment_type,
        students!inner(first_name, last_name)
      ''')
      .eq('payment_status', 'paid')
      .order('payment_date', ascending: false)
      .order('payment_time', ascending: false)
      .limit(10);

  // Eng katta xarajatlar
  final topExpensesResponse = await supabase
      .from('expenses')
      .select('id, title, amount, expense_date, category')
      .gte('expense_date', '$currentYear-${currentMonth.toString().padLeft(2, '0')}-01')
      .order('amount', ascending: false)
      .limit(10);

  return DirectorData(
    totalStudents: totalStudents,
    totalTeachers: teachersResponse.length,
    totalClasses: classesResponse.length,
    monthlyRevenue: monthlyRevenue,
    monthlyExpenses: monthlyExpenses,
    activeStudents: activeStudents,
    inactiveStudents: inactiveStudents,
    classStats: List<Map<String, dynamic>>.from(classStatsResponse),
    recentPayments: List<Map<String, dynamic>>.from(recentPaymentsResponse),
    topExpenses: List<Map<String, dynamic>>.from(topExpensesResponse),
  );
});