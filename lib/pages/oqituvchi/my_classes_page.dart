import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/oqituvchi_provider.dart';
import '../../widgets/common_widgets.dart';

class MyClassesPage extends ConsumerWidget {
  final String staffId;

  const MyClassesPage({super.key, required this.staffId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teacherDataAsync = ref.watch(teacherDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mening sinflarim'),
        backgroundColor: Colors.blue,
      ),
      body: teacherDataAsync.when(
        data: (data) {
          if (data.myClasses.isEmpty) {
            return const EmptyStateWidget(
              message: 'Sizga biriktirilgan sinflar topilmadi',
              icon: Icons.class_,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.myClasses.length,
            itemBuilder: (context, index) {
              return _buildClassCard(context, data.myClasses[index]);
            },
          );
        },
        loading: () => const LoadingWidget(),
        error: (error, stack) => CustomErrorWidget(
          message: 'Xatolik: $error',
          onRetry: () => ref.invalidate(teacherDataProvider),
        ),
      ),
    );
  }

  Widget _buildClassCard(BuildContext context, Map<String, dynamic> classData) {
    final classInfo = classData['classes'] as Map<String, dynamic>;
    final className = classInfo['name'] ?? 'N/A';
    final classCode = classInfo['code'] ?? '';
    final subjectName = classData['subjects']?['name'] ?? 'N/A';

    final enrollments = classInfo['enrollments'] as List?;
    final studentCount = enrollments?.isNotEmpty == true
        ? enrollments!.first['count'] ?? 0
        : 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // Sinf tafsilotlarini ko'rish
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
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.class_,
                      color: Colors.blue,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          className,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (classCode.isNotEmpty)
                          Text(
                            'Kod: $classCode',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoChip(
                    icon: Icons.book,
                    label: subjectName,
                    color: Colors.purple,
                  ),
                  _buildInfoChip(
                    icon: Icons.people,
                    label: '$studentCount o\'quvchi',
                    color: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}