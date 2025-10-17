import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/transaction_manager.dart';

class BillsScreen extends StatefulWidget {
  final User user;
  
  const BillsScreen({super.key, required this.user});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _amountController = TextEditingController();
  final _accountController = TextEditingController();
  String? _selectedBillType;
  
  final List<Map<String, dynamic>> _billTypes = [
    {'name': 'Electricity', 'icon': Icons.flash_on, 'color': Colors.yellow},
    {'name': 'Water', 'icon': Icons.water_drop, 'color': Colors.blue},
    {'name': 'Internet', 'icon': Icons.wifi, 'color': Colors.purple},
    {'name': 'Gas', 'icon': Icons.local_gas_station, 'color': Colors.orange},
    {'name': 'Phone', 'icon': Icons.phone, 'color': Colors.green},
    {'name': 'Cable TV', 'icon': Icons.tv, 'color': Colors.red},
  ];

  void _payBill() async {
    final amount = double.tryParse(_amountController.text);
    if (amount != null && amount > 0 && _selectedBillType != null && _accountController.text.isNotEmpty) {
      final confirmed = await _showConfirmationDialog(amount);
      if (confirmed) {
        await TransactionManager.processBillPayment(
          '$_selectedBillType Bill - ${_accountController.text}',
          amount,
          'Bills',
        );
        
        final updatedUser = TransactionManager.currentUser;
        if (updatedUser != null) {
          widget.user.balance.checking = updatedUser.balance.checking;
          widget.user.balance.savings = updatedUser.balance.savings;
          widget.user.balance.total = updatedUser.balance.total;
        }
        
        _showSuccessDialog();
      }
    }
  }

  Future<bool> _showConfirmationDialog(double amount) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bill Type: $_selectedBillType'),
            Text('Account: ${_accountController.text}'),
            Text('Amount: \$${amount.toStringAsFixed(2)}'),
            const SizedBox(height: 10),
            const Text('Are you sure you want to proceed with this payment?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Successful'),
        content: const Text('Your bill payment has been processed successfully.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pay Bills')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Bill Type',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedBillType,
              decoration: const InputDecoration(
                labelText: 'Bill Type',
                border: OutlineInputBorder(),
              ),
              items: _billTypes.map((bill) {
                return DropdownMenuItem<String>(
                  value: bill['name'],
                  child: Row(
                    children: [
                      Icon(bill['icon'], color: bill['color']),
                      const SizedBox(width: 10),
                      Text(bill['name']),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedBillType = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _accountController,
              decoration: const InputDecoration(
                labelText: 'Account Number',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _payBill,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text('Pay Bill', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}