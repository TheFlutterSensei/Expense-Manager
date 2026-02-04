import 'package:expense_manager/helpers/datetime_helper.dart';
import 'package:expense_manager/model/expense.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditExpense extends StatefulWidget {
  final Expense expense;
  const EditExpense({super.key, required this.expense});

  @override
  State<EditExpense> createState() => _EditExpenseState();
}

class _EditExpenseState extends State<EditExpense> {
  DateTime selectedDate = DateTime.now();
  DateTime selectedTime = DateTime.now();

  final TextEditingController _title = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    selectedDate = widget.expense.date;
    selectedTime = widget.expense.time;
    _title.text = widget.expense.title;
    _amount.text = widget.expense.amount.toStringAsFixed(2);
    _notes.text = widget.expense.notes;
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2001),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        selectedTime = DateTime(
          now.year,
          now.month,
          now.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void updateExpense() {
    if (_title.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    }
    if (_amount.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Amount is required')));
      return;
    }
    final amount = double.tryParse(_amount.text) ?? 0.0;
    Navigator.pop(
      context,
      Expense(
        date: selectedDate,
        time: selectedTime,
        title: _title.text,
        amount: amount,
        notes: _notes.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit EM.'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: pickDate,
                  child: Text(formatDate(selectedDate)),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: pickTime,
                  child: Text(formatTime(selectedTime)),
                ),
              ],
            ),
            SizedBox(height: 8),
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: 'Title'),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _amount,
              decoration: InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
            ),
            SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _notes,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  border: InputBorder.none,
                  alignLabelWithHint: true,
                ),
                expands: true,
                maxLines: null,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: updateExpense,
        shape: const CircleBorder(),
        child: const Icon(Icons.save),
      ),
    );
  }
}
