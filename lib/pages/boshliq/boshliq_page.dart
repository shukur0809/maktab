import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/boshliq_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../utils/date_helper.dart';

class BoshliqPage extends ConsumerWidget {
  const BoshliqPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final adminDataAsync = ref.watch(adminDataProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: "Boshqaruv Markazi",
        backgroundColor: Colors.redAccent,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(adminDataProvider);
        },
        child: adminDataAsync.when(
          data: (data) => _buildContent(context, user!.fullName, data),
          loading: () => const LoadingWidget(message: 'Yuklanmoqda...'),
          error: (error, stack) => CustomErrorWidget(
            message: 'Xatolik: $error',
            onRetry: () => ref.invalidate(adminDataProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String userName, AdminData data) {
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
                colors: [Color(0xFFEF5350), Color(0xFFD32F2F)],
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

        // Tizim statistikasi
        const Text(
          'Tizim statistikasi',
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
              icon: Icons.apartment,
              title: 'Filiallar',
              value: '${data.totalBranches}',
              color: Colors.deepPurple,
            ),
            DashboardCard(
              icon: Icons.people,
              title: 'Foydalanuvchilar',
              value: '${data.totalUsers}',
              color: Colors.blue,
            ),
            DashboardCard(
              icon: Icons.school,
              title: 'O\'quvchilar',
              value: '${data.totalStudents}',
              color: Colors.green,
            ),
            DashboardCard(
              icon: Icons.work,
              title: 'Xodimlar',
              value: '${data.totalStaff}',
              color: Colors.orange,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Bugungi faoliyat
        const Text(
          'Bugungi faoliyat',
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
              icon: Icons.payment,
              title: 'To\'lovlar',
              value: '${data.todayPayments}',
              color: Colors.teal,
            ),
            DashboardCard(
              icon: Icons.attach_money,
              title: 'Daromad',
              value: '${(data.todayRevenue / 1000).toStringAsFixed(0)}K',
              color: Colors.green,
            ),
            DashboardCard(
              icon: Icons.shopping_cart,
              title: 'Xarajatlar',
              value: '${(data.todayExpenses / 1000).toStringAsFixed(0)}K',
              color: Colors.red,
            ),
            DashboardCard(
              icon: Icons.person_add,
              title: 'Tashrif buyuruvchilar',
              value: '${data.todayVisitors}',
              color: Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Filial statistikasi
        if (data.branchStats.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filiallar bo\'yicha',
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
          ...data.branchStats.map((branch) => _buildBranchCard(branch)),
        ],
        const SizedBox(height: 24),

        // So'nggi foydalanuvchilar
        if (data.recentUsers.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'So\'nggi foydalanuvchilar',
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
          ...data.recentUsers.take(5).map((user) => _buildUserCard(user)),
        ],
        const SizedBox(height: 24),

        // Tizim loglari
        if (data.systemLogs.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tizim loglari',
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
          ...data.systemLogs.take(10).map((log) => _buildLogCard(log)),
        ],
      ],
    );
  }

  Widget _buildBranchCard(Map<String, dynamic> branch) {
    final branchName = branch['name'] ?? 'N/A';
    final students = branch['students'] as List?;
    final staff = branch['staff'] as List?;
    final classes = branch['classes'] as List?;

    final studentCount = students?.isNotEmpty == true ? students!.first['count'] ?? 0 : 0;
    final staffCount = staff?.isNotEmpty == true ? staff!.first['count'] ?? 0 : 0;
    final classCount = classes?.isNotEmpty == true ? classes!.first['count'] ?? 0 : 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.apartment,
                    color: Colors.deepPurple,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    branchName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatChip(Icons.school, '$studentCount', 'O\'quvchi', Colors.green),
                _buildStatChip(Icons.work, '$staffCount', 'Xodim', Colors.orange),
                _buildStatChip(Icons.class_, '$classCount', 'Sinf', Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final firstName = user['first_name'] ?? '';
    final lastName = user['last_name'] ?? '';
    final role = user['role'] ?? '';
    final branch = user['branches'] as Map<String, dynamic>?;
    final branchName = branch?['name'] ?? 'N/A';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor(role).withOpacity(0.2),
          child: Icon(_getRoleIcon(role), color: _getRoleColor(role)),
        ),
        title: Text(
          '$firstName $lastName',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$role • $branchName'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getRoleColor(role).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _getRoleLabel(role),
            style: TextStyle(
              fontSize: 12,
              color: _getRoleColor(role),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    final userName = log['user_name'] ?? 'Sistema';
    final action = log['action'] ?? '';
    final tableName = log['table_name'] ?? '';
    final createdAt = log['created_at'] ?? '';
    
    final date = DateTime.tryParse(createdAt);
    final timeFormat = DateFormat('HH:mm');
    final timeStr = date != null ? timeFormat.format(date) : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        dense: true,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getActionColor(action).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getActionIcon(action),
            color: _getActionColor(action),
            size: 20,
          ),
        ),
        title: Text(
          '$userName • ${_getActionLabel(action)}',
          style: const TextStyle(fontSize: 14),
        ),
        subtitle: Text(
          tableName,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Text(
          timeStr,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.red;
      case 'director':
        return Colors.blueGrey;
      case 'teacher':
        return Colors.orange;
      case 'employee':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'director':
        return Icons.business;
      case 'teacher':
        return Icons.school;
      case 'employee':
        return Icons.work;
      default:
        return Icons.person;
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'director':
        return 'Direktor';
      case 'teacher':
        return 'O\'qituvchi';
      case 'employee':
        return 'Ishchi';
      default:
        return role;
    }
  }

  Color _getActionColor(String action) {
    switch (action) {
      case 'insert':
        return Colors.green;
      case 'update':
        return Colors.blue;
      case 'delete':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getActionIcon(String action) {
    switch (action) {
      case 'insert':
        return Icons.add_circle;
      case 'update':
        return Icons.edit;
      case 'delete':
        return Icons.delete;
      default:
        return Icons.info;
    }
  }

  String _getActionLabel(String action) {
    switch (action) {
      case 'insert':
        return 'qo\'shdi';
      case 'update':
        return 'o\'zgartirdi';
      case 'delete':
        return 'o\'chirdi';
      default:
        return action;
    }
  }
}