import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/direktor_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../utils/date_helper.dart';

class DirektorPage extends ConsumerWidget {
  const DirektorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final directorDataAsync = ref.watch(directorDataProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: "Direktor Kabineti",
        backgroundColor: Colors.blueGrey,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(directorDataProvider);
        },
        child: directorDataAsync.when(
          data: (data) => _buildContent(context, user!.fullName, data),
          loading: () => const LoadingWidget(message: 'Yuklanmoqda...'),
          error: (error, stack) => CustomErrorWidget(
            message: 'Xatolik: $error',
            onRetry: () => ref.invalidate(directorDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String userName, DirectorData data) {
    final now = DateTime.now();
    final dateStr = DateHelper.formatUzbek(now, includeWeekday: false);

    final netProfit = data.monthlyRevenue - data.monthlyExpenses;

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
                colors: [Color(0xFF607D8B), Color(0xFF455A64)],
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

        // Asosiy statistika
        const Text(
          'Umumiy ko\'rsatkichlar',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            DashboardCard(
              icon: Icons.people,
              title: 'Jami o\'quvchilar',
              value: '${data.totalStudents}',
              color: Colors.blue,
            ),
            DashboardCard(
              icon: Icons.school,
              title: 'O\'qituvchilar',
              value: '${data.totalTeachers}',
              color: Colors.orange,
            ),
            DashboardCard(
              icon: Icons.class_,
              title: 'Sinflar',
              value: '${data.totalClasses}',
              color: Colors.purple,
            ),
            DashboardCard(
              icon: Icons.check_circle,
              title: 'Faol o\'quvchilar',
              value: '${data.activeStudents}',
              color: Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Moliyaviy hisobot
        const Text(
          'Oylik moliyaviy hisobot',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildFinancialRow(
                  'Daromad',
                  data.monthlyRevenue,
                  Colors.green,
                ),
                const Divider(height: 24),
                _buildFinancialRow(
                  'Xarajatlar',
                  data.monthlyExpenses,
                  Colors.red,
                ),
                const Divider(height: 24),
                _buildFinancialRow(
                  'Sof foyda',
                  netProfit,
                  netProfit >= 0 ? Colors.blue : Colors.red,
                  isBold: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Sinflar statistikasi
        if (data.classStats.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sinflar bo\'yicha',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('Barchasi'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...data.classStats.take(5).map((classData) => _buildClassCard(classData)),
        ],
        const SizedBox(height: 24),

        // So'nggi to'lovlar
        if (data.recentPayments.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'So\'nggi to\'lovlar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('Barchasi'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...data.recentPayments.take(5).map((payment) => 
            _buildPaymentCard(payment)),
        ],
      ],
    );
  }

  Widget _buildFinancialRow(
    String label,
    double amount,
    Color color, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          CurrencyHelper.format(amount),
          style: TextStyle(
            fontSize: isBold ? 20 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildClassCard(Map<String, dynamic> classData) {
    final className = classData['name'] ?? 'N/A';
    final classCode = classData['code'] ?? '';
    final enrollments = classData['enrollments'] as List?;
    final studentCount = enrollments?.isNotEmpty == true
        ? enrollments!.first['count'] ?? 0
        : 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.purple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.class_, color: Colors.purple),
        ),
        title: Text(
          className,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: classCode.isNotEmpty ? Text('Kod: $classCode') : null,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$studentCount ta',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final student = payment['students'] as Map<String, dynamic>?;
    final studentName = student != null
        ? '${student['first_name']} ${student['last_name']}'
        : 'N/A';
    final amount = (payment['final_amount'] as num?)?.toDouble() ?? 0;
    final paymentType = payment['payment_type'] ?? '';
    final paymentDate = payment['payment_date'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.payment, color: Colors.green),
        ),
        title: Text(
          studentName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$paymentType • $paymentDate'),
        trailing: Text(
          CurrencyHelper.format(amount),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ),
    );
  }
}