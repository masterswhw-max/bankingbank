import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/transaction_manager.dart';

class DepositScreen extends StatefulWidget {
  final User user;
  
  const DepositScreen({super.key, required this.user});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final _amountController = TextEditingController();

  void _deposit() async {
    final amount = double.tryParse(_amountController.text);
    if (amount != null && amount > 0) {
      await TransactionManager.processDeposit(amount, 'Cash deposit');
      
      // Update widget user balance
      final updatedUser = TransactionManager.currentUser;
      if (updatedUser != null) {
        widget.user.balance.checking = updatedUser.balance.checking;
        widget.user.balance.savings = updatedUser.balance.savings;
        widget.user.balance.total = updatedUser.balance.total;
      }
      
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Deposit')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _deposit,
              child: const Text('Deposit'),
            ),
          ],
        ),
      ),
    );
  }
}