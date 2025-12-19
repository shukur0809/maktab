import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ishchi_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../utils/date_helper.dart';
import 'payment_page.dart';
import 'visitor_page.dart';

class IshchiPage extends ConsumerWidget {
  const IshchiPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final employeeDataAsync = ref.watch(employeeDataProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: "Ishchi Paneli",
        backgroundColor: Colors.green,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(employeeDataProvider);
        },
        child: employeeDataAsync.when(
          data: (data) => _buildContent(context, user!.fullName, data),
          loading: () => const LoadingWidget(message: 'Yuklanmoqda...'),
          error: (error, stack) => CustomErrorWidget(
            message: 'Xatolik: $error',
            onRetry: () => ref.invalidate(employeeDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String userName, EmployeeData data) {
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
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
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
              icon: Icons.payment,
              title: 'Bugungi to\'lovlar',
              value: '${data.todayPayments}',
              color: Colors.blue,
            ),
            DashboardCard(
              icon: Icons.attach_money,
              title: 'Jami summa',
              value: '${(data.todayTotal / 1000).toStringAsFixed(0)}K',
              color: Colors.green,
            ),
            DashboardCard(
              icon: Icons.shopping_cart,
              title: 'Xarajatlar',
              value: '${data.todayExpenses}',
              color: Colors.orange,
            ),
            DashboardCard(
              icon: Icons.people,
              title: 'Tashrif buyuruvchilar',
              value: '${data.visitorCount}',
              color: Colors.purple,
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
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context: context,
                icon: Icons.payment,
                label: 'To\'lov qabul qilish',
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PaymentPage(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context: context,
                icon: Icons.person_add,
                label: 'Tashrif buyuruvchi',
                color: Colors.purple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VisitorPage(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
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
                onPressed: () {
                  // Barcha to'lovlarni ko'rish
                },
                child: const Text('Barchasi'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...data.recentPayments.take(5).map((payment) => _buildPaymentCard(payment)),
        ],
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

  Widget _buildPaymentCard(Map<String, dynamic> payment) {
    final student = payment['students'] as Map<String, dynamic>?;
    final studentName = student != null
        ? '${student['first_name']} ${student['last_name']}'
        : 'N/A';
    final amount = (payment['final_amount'] as num?)?.toDouble() ?? 0;
    final paymentType = payment['payment_type'] ?? '';
    final paymentTime = payment['payment_time'] ?? '';
    final receiptNumber = payment['receipt_number'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    studentName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    paymentType,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (receiptNumber.isNotEmpty)
                    Text(
                      'Kvitansiya: $receiptNumber',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyHelper.format(amount),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                if (paymentTime.isNotEmpty)
                  Text(
                    paymentTime,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}