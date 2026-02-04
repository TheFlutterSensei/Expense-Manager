import 'package:expense_manager/helpers/datetime_helper.dart';
import 'package:expense_manager/model/expense.dart';
import 'package:expense_manager/screens/add_expense.dart';
import 'package:expense_manager/screens/edit_expense.dart';
import 'package:flutter/material.dart';
import 'package:grouped_list/grouped_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Expense> _expenses = [];
  bool _isDesc = true;

  double get totalExpenses {
    return _expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  double totalForDate(DateTime date) {
    return _expenses
        .where(
          (e) =>
              e.date.year == date.year &&
              e.date.month == date.month &&
              e.date.day == date.day,
        )
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EM.'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isDesc = !_isDesc;
              });
            },
            icon: Icon(_isDesc ? Icons.arrow_downward : Icons.arrow_upward),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(25),
            width: double.infinity,
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Column(
              children: [
                Text(
                  'Total Expenses',
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
                Text(
                  '₹${totalExpenses.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 35, fontWeight: FontWeight.w100),
                ),
              ],
            ),
          ),

          Expanded(
            child: GroupedListView<Expense, DateTime>(
              elements: _expenses,
              groupBy: (expense) => expense.dateOnly,
              groupSeparatorBuilder: (date) => Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatDate(date), style: TextStyle(fontSize: 12)),
                    SizedBox(
                      width: 45,
                      child: Text(
                        totalForDate(date).toStringAsFixed(2),
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              order: _isDesc ? GroupedListOrder.DESC : GroupedListOrder.ASC,
              itemBuilder: (context, expense) {
                return ListTile(
                  tileColor: Theme.of(context).colorScheme.surfaceContainer,

                  title: Text(expense.title, style: TextStyle(fontSize: 14)),
                  subtitle: Text(
                    formatTime(expense.time),
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: Text(
                    expense.amount.toStringAsFixed(2),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                  ),
                  onTap: () async {
                    final updatedExpense = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditExpense(expense: expense),
                      ),
                    );
                    if (updatedExpense != null) {
                      setState(() {
                        final index = _expenses.indexOf(expense);
                        _expenses[index] = updatedExpense;
                      });
                    }
                  },
                  onLongPress: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text(
                            'Delete record?',
                            style: TextStyle(fontSize: 16),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _expenses.remove(expense);
                                });
                                Navigator.pop(context);
                              },
                              child: Text('Yes'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text('No'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newExpense = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddExpense()),
          );
          if (newExpense != null) {
            setState(() {
              _expenses.add(newExpense);
            });
          }
        },
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
