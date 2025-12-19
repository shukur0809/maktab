import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/supabase_config.dart';

// Admin ma'lumotlari
class AdminData {
  final int totalBranches;
  final int totalUsers;
  final int totalStudents;
  final int totalStaff;
  final double todayRevenue;
  final double todayExpenses;
  final int todayPayments;
  final int todayVisitors;
  final List<Map<String, dynamic>> branchStats;
  final List<Map<String, dynamic>> recentUsers;
  final List<Map<String, dynamic>> systemLogs;

  AdminData({
    required this.totalBranches,
    required this.totalUsers,
    required this.totalStudents,
    required this.totalStaff,
    required this.todayRevenue,
    required this.todayExpenses,
    required this.todayPayments,
    required this.todayVisitors,
    required this.branchStats,
    required this.recentUsers,
    required this.systemLogs,
  });
}

// Admin provider
final adminDataProvider = FutureProvider<AdminData>((ref) async {
  final today = DateTime.now();
  final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

  // Filiallar
  final branchesResponse = await supabase
      .from('branches')
      .select('id')
      .eq('is_active', true);

  // Foydalanuvchilar
  final usersResponse = await supabase
      .from('users')
      .select('id, status, role')
      .eq('status', 'active');

  // O'quvchilar
  final studentsResponse = await supabase
      .from('students')
      .select('id, status');

  // Xodimlar
  final staffResponse = await supabase
      .from('staff')
      .select('id, status');

  // Bugungi daromad
  final todayRevenueResponse = await supabase
      .from('payments')
      .select('final_amount')
      .eq('payment_date', todayStr)
      .eq('payment_status', 'paid');

  final todayRevenue = todayRevenueResponse.fold<double>(
    0,
    (sum, item) => sum + ((item['final_amount'] as num?)?.toDouble() ?? 0),
  );

  // Bugungi xarajatlar
  final todayExpensesResponse = await supabase
      .from('expenses')
      .select('amount')
      .eq('expense_date', todayStr);

  final todayExpenses = todayExpensesResponse.fold<double>(
    0,
    (sum, item) => sum + ((item['amount'] as num?)?.toDouble() ?? 0),
  );

  // Bugungi to'lovlar soni
  final todayPaymentsCount = todayRevenueResponse.length;

  // Bugungi tashrif buyuruvchilar
  final todayVisitorsResponse = await supabase
      .from('visitors')
      .select('id')
      .eq('visit_date', todayStr);

  // Filial statistikasi
  final branchStatsResponse = await supabase
      .from('branches')
      .select('''
        id,
        name,
        students:students(count),
        staff:staff(count),
        classes:classes(count)
      ''')
      .eq('is_active', true);

  // So'nggi foydalanuvchilar
  final recentUsersResponse = await supabase
      .from('users')
      .select('id, first_name, last_name, role, created_at, branches(name)')
      .order('created_at', ascending: false)
      .limit(10);

  // Tizim loglari
  final systemLogsResponse = await supabase
      .from('audit_logs')
      .select('id, user_name, action, table_name, created_at')
      .order('created_at', ascending: false)
      .limit(20);

  return AdminData(
    totalBranches: branchesResponse.length,
    totalUsers: usersResponse.length,
    totalStudents: studentsResponse.length,
    totalStaff: staffResponse.length,
    todayRevenue: todayRevenue,
    todayExpenses: todayExpenses,
    todayPayments: todayPaymentsCount,
    todayVisitors: todayVisitorsResponse.length,
    branchStats: List<Map<String, dynamic>>.from(branchStatsResponse),
    recentUsers: List<Map<String, dynamic>>.from(recentUsersResponse),
    systemLogs: List<Map<String, dynamic>>.from(systemLogsResponse),
  );
});