import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ExpensetrackerPage extends StatefulWidget {
  const ExpensetrackerPage({super.key});

  @override
  State<ExpensetrackerPage> createState() => _ExpensetrackerPageState();
}

class _ExpensetrackerPageState extends State<ExpensetrackerPage> {
  Map<String, double> categoryTotals = {};
  List<Map<String, dynamic>> expenses = [];

  String get selectedMonthLabel {
  return '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}';
}

  List<Widget> buildCategoryWidgets() {
    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final double total = categoryTotals.values.fold(0.0, (a, b) => a + b);

    return sorted.map((entry) {
      final percent = total == 0 ? 0.0 : entry.value / total;

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: _buildCategoryItem(
          entry.key,
          '\$${entry.value.toStringAsFixed(2)}',
          percent.clamp(0.0, 1.0),
        ),
      );
    }).toList();
  }

  double totalExpenses = 0;
  double thisMonthExpenses = 0;
  int totalCategories = 0;
  int thisMonthTransactions = 0;

  DateTime selectedMonth = DateTime.now();

  final List<String> monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

Future<void> loadExpenseData() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final snapshot = await FirebaseFirestore.instance
      .collection('expenses')
      .where('userId', isEqualTo: user.uid)
      .get();

  double totalAllTime = 0;
  double totalMonth = 0;
  int monthTransactions = 0;

  final Map<String, double> monthCategoryTotals = {};
  final Set<String> monthCategories = {};
  final List<Map<String, dynamic>> monthExpenses = [];

  final selected = selectedMonth;

  for (var doc in snapshot.docs) {
    final data = doc.data();

    final amount = data['amount'];
    final amountDouble = amount is int
        ? amount.toDouble()
        : (amount is double ? amount : 0.0);

    final category = data['category'] ?? 'Other';
    final name = data['name'] ?? 'Expense';

    final timestamp = data['createdAt'];
    if (timestamp == null) continue;

    final date = (timestamp as Timestamp).toDate();

    // ✔ ALL TIME TOTAL
    totalAllTime += amountDouble;

    // ✔ FILTER MONTH
    final isSelectedMonth =
        date.month == selected.month &&
        date.year == selected.year;

    if (isSelectedMonth) {
      totalMonth += amountDouble;
      monthTransactions++;

      monthExpenses.add({
        'id': doc.id,
        'name': name,
        'amount': amountDouble,
        'category': category,
        'date': timestamp,
      });

      monthCategoryTotals[category] =
          (monthCategoryTotals[category] ?? 0) + amountDouble;

      monthCategories.add(category);
    }
  }

  monthExpenses.sort(
    (a, b) => (b['date'] as Timestamp)
        .compareTo(a['date'] as Timestamp),
  );

  setState(() {
    totalExpenses = totalAllTime;
    thisMonthExpenses = totalMonth;
    thisMonthTransactions = monthTransactions;

    categoryTotals = monthCategoryTotals;
    expenses = monthExpenses;
    totalCategories = monthCategories.length;
  });
}

  Future<void> _deleteExpense(String expenseId) async {
  await FirebaseFirestore.instance
      .collection('expenses')
      .doc(expenseId)
      .delete();

  await loadExpenseData();
}

Future<void> _showEditExpenseDialog(
    Map<String, dynamic> expense) async {
  final TextEditingController nameController =
      TextEditingController(text: expense['name']);

  final TextEditingController amountController =
      TextEditingController(
    text: expense['amount'].toString(),
  );

  String? selectedCategory = expense['category'];

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text(
              'Edit Expense',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Expense Name',
                    ),
                  ),

                  const SizedBox(height: 24),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    items: const [
                      DropdownMenuItem(
                        value: 'Food & Dining',
                        child: Text('Food & Dining'),
                      ),
                      DropdownMenuItem(
                        value: 'Transportation',
                        child: Text('Transportation'),
                      ),
                      DropdownMenuItem(
                        value: 'Shopping',
                        child: Text('Shopping'),
                      ),
                      DropdownMenuItem(
                        value: 'Entertainment',
                        child: Text('Entertainment'),
                      ),
                      DropdownMenuItem(
                        value: 'Bills & Utilities',
                        child: Text('Bills & Utilities'),
                      ),
                      DropdownMenuItem(
                        value: 'Healthcare',
                        child: Text('Healthcare'),
                      ),
                      DropdownMenuItem(
                        value: 'Education',
                        child: Text('Education'),
                      ),
                      DropdownMenuItem(
                        value: 'Other',
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (value) {
                      setStateDialog(() {
                        selectedCategory = value;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('expenses')
                      .doc(expense['id'])
                      .update({
                    'name': nameController.text,
                    'amount':
                        double.tryParse(amountController.text) ?? 0,
                    'category': selectedCategory,
                  });

                  await loadExpenseData();

                  if (mounted) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Save Changes'),
              ),
            ],
          );
        },
      );
    },
  );
}


  final user = FirebaseAuth.instance.currentUser;
  late final String username;

  @override
  void initState() {
    super.initState();
    loadExpenseData();
    username = user?.displayName ?? 'User';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 1,
        leadingWidth: 60,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Container(
              height: 34,
              width: 34,
              decoration: const BoxDecoration(
                color: Colors.indigo,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.attach_money,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        title: const Text(
          'ExpenseTracker',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(
                'Welcome, $username',
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.pushReplacementNamed(context, "/login");
              },
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'All time',
                      value: '\$${totalExpenses.toStringAsFixed(2)}',
                      subtitle: 'All time',
                      icon: Icons.attach_money,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                    title: selectedMonthLabel,
                    value: '\$${thisMonthExpenses.toStringAsFixed(2)}',
                    subtitle: '$thisMonthTransactions transactions',
                    icon: Icons.calendar_month,
                  ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Categories',
                      value: '$totalCategories',
                      subtitle: 'Active categories',
                      icon: Icons.trending_up,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  final TextEditingController nameController =
                      TextEditingController();
                  final TextEditingController amountController =
                      TextEditingController();

                  String? selectedCategory = 'Other';

                  showDialog(
                    context: context,
                    builder: (context) {
                      return StatefulBuilder(
                        builder: (context, setStateDialog) {
                          return AlertDialog(
                            title: const Text(
                              'Add New Expense',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            content: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Enter the details of your expense below',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    'Expense name',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: nameController,
                                    decoration: InputDecoration(
                                      hintText: 'e.g., Grocery shopping',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Amount (\$)',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: amountController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: '0.00',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Category',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    value: selectedCategory,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    hint: const Text('Select a Category'),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'Food & Dining',
                                        child: Text('Food & Dining'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Transportation',
                                        child: Text('Transportation'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Shopping',
                                        child: Text('Shopping'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Entertainment',
                                        child: Text('Entertainment'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Bills & Utilities',
                                        child: Text('Bills & Utilities'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Healthcare',
                                        child: Text('Healthcare'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Education',
                                        child: Text('Education'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'Other',
                                        child: Text('Other'),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      setStateDialog(() {
                                        selectedCategory = value;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  if (nameController.text.isEmpty ||
                                      amountController.text.isEmpty ||
                                      selectedCategory == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please fill all fields'),
                                      ),
                                    );
                                    return;
                                  }

                                  final user =
                                      FirebaseAuth.instance.currentUser;

                                  await FirebaseFirestore.instance
                                      .collection('expenses')
                                      .add({
                                    'name': nameController.text,
                                    'amount':
                                        double.tryParse(amountController.text) ??
                                            0,
                                    'category': selectedCategory,
                                    'userId': user?.uid,
                                    'createdAt': Timestamp.now(),
                                  });

                                  await loadExpenseData();
                                  Navigator.pop(context);
                                },
                                child: const Text('Save'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Expense'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.indigo,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () async {
                          setState(() {
                            selectedMonth = DateTime(
                              selectedMonth.year,
                              selectedMonth.month - 1,
                            );
                          });

                          await loadExpenseData();
                        },
                        icon: const Icon(
                          Icons.chevron_left,
                          color: Colors.white,
                        ),
                      ),

                      Text(
                        '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      IconButton(
                        onPressed: () async {
                          setState(() {
                            selectedMonth = DateTime(
                              selectedMonth.year,
                              selectedMonth.month + 1,
                            );
                          });

                          await loadExpenseData();
                        },
                        icon: const Icon(
                          Icons.chevron_right,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expenses by Category',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    ...buildCategoryWidgets(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                    'Recent Expenses',
                      style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
  height: 220,
  child: ListView.builder(
    itemCount: expenses.length,
    itemBuilder: (context, index) {
      final expense = expenses[index];

      return Dismissible(
        key: ValueKey(expense['id']),
        direction: DismissDirection.endToStart,

        background: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerRight,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(
                Icons.delete,
                color: Colors.white,
              ),
              SizedBox(width: 8),
              Text(
                'DELETE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),

        confirmDismiss: (direction) async {
          return await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete Expense'),
                  content: const Text(
                    'Are you sure you want to delete this expense?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      onPressed: () {
                        Navigator.pop(context, true);
                      },
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ) ??
              false;
        },

        onDismissed: (_) async {
          await _deleteExpense(expense['id']);
        },

        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _showEditExpenseDialog(expense);
          },
          child: _buildExpenseTile(
            expense['name'],
            expense['category'],
            '\$${(expense['amount'] as num).toDouble().toStringAsFixed(2)}',
          ),
        ),
      );
    },
  ),
),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: Colors.grey, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(
    String title,
    String value,
    double progress,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            Text(value),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          backgroundColor: Colors.grey.shade300,
          color: Colors.indigo,
          borderRadius: BorderRadius.circular(12),
        ),
      ],
    );
  }

  Widget _buildExpenseTile(
    String title,
    String category,
    String value,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                category,
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}