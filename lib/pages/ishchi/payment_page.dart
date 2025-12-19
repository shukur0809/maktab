import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/ishchi_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../utils/date_helper.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key});

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _amountController = TextEditingController();
  final _discountController = TextEditingController();
  final _notesController = TextEditingController();

  // Currency format qo'shildi
  final currencyFormat = NumberFormat('#,##0', 'uz_UZ');

  Map<String, dynamic>? selectedStudent;
  String paymentType = 'monthly_fee';
  String paymentMethod = 'cash';
  bool isSearching = false;
  bool isSaving = false;
  List<Map<String, dynamic>> searchResults = [];

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To\'lov qabul qilish'),
        backgroundColor: Colors.green,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // O'quvchi qidirish
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'O\'quvchini tanlang',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Ism, familiya yoki telefon raqam',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: isSearching
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: Padding(
                                  padding: EdgeInsets.all(12),
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : null,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        if (value.length >= 3) {
                          _searchStudents(value);
                        } else {
                          setState(() {
                            searchResults = [];
                          });
                        }
                      },
                    ),
                    if (searchResults.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: searchResults.length,
                          itemBuilder: (context, index) {
                            return _buildStudentSearchItem(searchResults[index]);
                          },
                        ),
                      ),
                    ],
                    if (selectedStudent != null) ...[
                      const SizedBox(height: 12),
                      _buildSelectedStudent(),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // To'lov turi
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'To\'lov turi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: paymentType,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.payment),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'monthly_fee', child: Text('Oylik to\'lov')),
                        DropdownMenuItem(value: 'registration', child: Text('Ro\'yxatga olish')),
                        DropdownMenuItem(value: 'exam', child: Text('Imtihon to\'lovi')),
                        DropdownMenuItem(value: 'other', child: Text('Boshqa')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          paymentType = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Summa va chegirma
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Summa',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'To\'lov summasi',
                        prefixIcon: Icon(Icons.attach_money),
                        suffixText: 'so\'m',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Summani kiriting';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _discountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Chegirma (foizda)',
                        prefixIcon: Icon(Icons.discount),
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (_amountController.text.isNotEmpty && _discountController.text.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _buildTotalAmount(),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // To'lov usuli
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'To\'lov usuli',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'cash', label: Text('Naqd'), icon: Icon(Icons.money)),
                        ButtonSegment(value: 'card', label: Text('Karta'), icon: Icon(Icons.credit_card)),
                        ButtonSegment(value: 'transfer', label: Text('O\'tkazma'), icon: Icon(Icons.account_balance)),
                      ],
                      selected: {paymentMethod},
                      onSelectionChanged: (Set<String> selected) {
                        setState(() {
                          paymentMethod = selected.first;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Izohlar
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Izohlar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Qo\'shimcha ma\'lumot (ixtiyoriy)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Saqlash tugmasi
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: selectedStudent == null || isSaving ? null : _savePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'TO\'LOVNI SAQLASH',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _searchStudents(String query) async {
    setState(() => isSearching = true);

    try {
      final results = await ref.read(paymentServiceProvider).searchStudents(query);
      setState(() {
        searchResults = results;
        isSearching = false;
      });
    } catch (e) {
      setState(() => isSearching = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Qidirishda xatolik: $e')),
        );
      }
    }
  }

  Widget _buildStudentSearchItem(Map<String, dynamic> student) {
    final firstName = student['first_name'] ?? '';
    final lastName = student['last_name'] ?? '';
    final phone = student['phone'] ?? '';
    final className = student['classes']?['name'] ?? 'N/A';

    return ListTile(
      leading: CircleAvatar(
        backgroundImage: student['photo_url'] != null
            ? NetworkImage(student['photo_url'])
            : null,
        child: student['photo_url'] == null
            ? Text(firstName.isNotEmpty ? firstName[0].toUpperCase() : '?')
            : null,
      ),
      title: Text('$firstName $lastName'),
      subtitle: Text('$phone • $className'),
      onTap: () {
        setState(() {
          selectedStudent = student;
          searchResults = [];
          _searchController.clear();
        });
      },
    );
  }

  Widget _buildSelectedStudent() {
    final firstName = selectedStudent!['first_name'] ?? '';
    final lastName = selectedStudent!['last_name'] ?? '';
    final phone = selectedStudent!['phone'] ?? '';
    final className = selectedStudent!['classes']?['name'] ?? 'N/A';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundImage: selectedStudent!['photo_url'] != null
                ? NetworkImage(selectedStudent!['photo_url'])
                : null,
            child: selectedStudent!['photo_url'] == null
                ? Text(firstName.isNotEmpty ? firstName[0].toUpperCase() : '?')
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
                Text('$phone • $className'),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              setState(() {
                selectedStudent = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTotalAmount() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    final discount = double.tryParse(_discountController.text) ?? 0;
    final discountAmount = amount * (discount / 100);
    final total = amount - discountAmount;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Asosiy summa:'),
              Text(
                currencyFormat.format(amount),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          if (discount > 0) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Chegirma ($discount%):'),
                Text(
                  '- ${currencyFormat.format(discountAmount)}',
                  style: const TextStyle(color: Colors.red),
                ),
              ],
            ),
          ],
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Jami:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                currencyFormat.format(total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!.validate() || selectedStudent == null) {
      return;
    }

    setState(() => isSaving = true);

    try {
      final amount = double.parse(_amountController.text);
      final discount = double.tryParse(_discountController.text) ?? 0;

      await ref.read(paymentServiceProvider).createPayment(
        studentId: selectedStudent!['id'],
        classId: selectedStudent!['class_id'],
        amount: amount,
        paymentType: paymentType,
        paymentMethod: paymentMethod,
        discountPercent: discount,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('To\'lov muvaffaqiyatli qabul qilindi'),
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