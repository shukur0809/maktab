import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/supabase_config.dart';
import '../providers/auth_provider.dart';

// Ishchi ma'lumotlari
class EmployeeData {
  final int todayPayments;
  final double todayTotal;
  final int todayExpenses;
  final int visitorCount;
  final List<Map<String, dynamic>> recentPayments;
  final List<Map<String, dynamic>> todayVisitors;

  EmployeeData({
    required this.todayPayments,
    required this.todayTotal,
    required this.todayExpenses,
    required this.visitorCount,
    required this.recentPayments,
    required this.todayVisitors,
  });
}

// Ishchi provider
final employeeDataProvider = FutureProvider<EmployeeData>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) throw Exception('User not found');

  final today = DateTime.now();
  final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

  // Bugungi to'lovlar
  final paymentsResponse = await supabase
      .from('payments')
      .select('id, final_amount')
      .eq('payment_date', todayStr)
      .eq('payment_status', 'paid');

  final paymentsCount = paymentsResponse.length;
  final paymentsTotal = paymentsResponse.fold<double>(
    0,
    (sum, item) => sum + ((item['final_amount'] as num?)?.toDouble() ?? 0),
  );

  // Bugungi xarajatlar
  final expensesResponse = await supabase
      .from('expenses')
      .select('id')
      .eq('expense_date', todayStr);

  // Tashrif buyuruvchilar
  final visitorsResponse = await supabase
      .from('visitors')
      .select('id')
      .eq('visit_date', todayStr);

  // So'nggi to'lovlar (oxirgi 10 ta)
  final recentPaymentsResponse = await supabase
      .from('payments')
      .select('''
        id,
        final_amount,
        payment_type,
        payment_time,
        receipt_number,
        students!inner(
          first_name,
          last_name
        )
      ''')
      .eq('payment_date', todayStr)
      .eq('payment_status', 'paid')
      .order('payment_time', ascending: false)
      .limit(10);

  // Bugungi tashrif buyuruvchilar
  final todayVisitorsResponse = await supabase
      .from('visitors')
      .select('''
        id,
        first_name,
        last_name,
        phone,
        visitor_type,
        interested_course,
        created_at
      ''')
      .eq('visit_date', todayStr)
      .order('created_at', ascending: false);

  return EmployeeData(
    todayPayments: paymentsCount,
    todayTotal: paymentsTotal,
    todayExpenses: expensesResponse.length,
    visitorCount: visitorsResponse.length,
    recentPayments: List<Map<String, dynamic>>.from(recentPaymentsResponse),
    todayVisitors: List<Map<String, dynamic>>.from(todayVisitorsResponse),
  );
});

// To'lov qo'shish servisi
final paymentServiceProvider = Provider((ref) => PaymentService());

class PaymentService {
  Future<void> createPayment({
    required String studentId,
    required String classId,
    required double amount,
    required String paymentType,
    required String paymentMethod,
    double discountPercent = 0,
    String? notes,
  }) async {
    final discountAmount = amount * (discountPercent / 100);
    final finalAmount = amount - discountAmount;

    await supabase.from('payments').insert({
      'student_id': studentId,
      'class_id': classId,
      'payment_type': paymentType,
      'amount': amount,
      'discount_percent': discountPercent,
      'discount_amount': discountAmount,
      'final_amount': finalAmount,
      'payment_method': paymentMethod,
      'payment_status': 'paid',
      'notes': notes,
    });
  }

  Future<List<Map<String, dynamic>>> searchStudents(String query) async {
    final response = await supabase
        .from('students')
        .select('''
          id,
          first_name,
          last_name,
          phone,
          photo_url,
          class_id,
          classes(name)
        ''')
        .eq('status', 'active')
        .or('first_name.ilike.%$query%,last_name.ilike.%$query%,phone.ilike.%$query%')
        .limit(20);

    return List<Map<String, dynamic>>.from(response);
  }
}

// Tashrif buyuruvchi servisi
final visitorServiceProvider = Provider((ref) => VisitorService());

class VisitorService {
  Future<void> createVisitor({
    required String firstName,
    required String lastName,
    required String phone,
    required String visitorType,
    String? interestedCourse,
    String? notes,
  }) async {
    await supabase.from('visitors').insert({
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'visitor_type': visitorType,
      'interested_course': interestedCourse,
      'notes': notes,
    });
  }
}