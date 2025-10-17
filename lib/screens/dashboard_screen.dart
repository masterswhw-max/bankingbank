import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/transaction_manager.dart';
import 'bills_screen.dart';

class DashboardScreen extends StatefulWidget {
  final User user;
  final VoidCallback? onNavigateToTransfer;
  final VoidCallback? onNavigateToDeposit;
  final VoidCallback? onNavigateToBills;
  
  const DashboardScreen({
    super.key, 
    required this.user,
    this.onNavigateToTransfer,
    this.onNavigateToDeposit,
    this.onNavigateToBills,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _balanceVisible = true;
  late User _currentUser;
  
  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _initializeUser();
  }
  
  Future<void> _initializeUser() async {
    // Only set current user if it's different to avoid resetting transactions
    if (TransactionManager.currentUser?.name != _currentUser.name) {
      await TransactionManager.setCurrentUser(_currentUser);
    }
    // Update balance from TransactionManager
    if (TransactionManager.currentUser != null) {
      setState(() {
        _currentUser = TransactionManager.currentUser!;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          Text(
            'Welcome, ${_currentUser.name}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Balance Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Balance',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _balanceVisible = !_balanceVisible),
                      child: Icon(
                        _balanceVisible ? Icons.visibility : Icons.visibility_off,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _balanceVisible 
                      ? '\$${NumberFormat('#,##0.00').format(_currentUser.balance.total)}'
                      : '••••••',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Checking',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          Text(
                            '\$${NumberFormat('#,##0.00').format(_currentUser.balance.checking)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Savings',
                            style: TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          Text(
                            '\$${NumberFormat('#,##0.00').format(_currentUser.balance.savings)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Quick Actions
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickAction(
                  'Transfer',
                  Icons.send,
                  Colors.blue,
                  () => widget.onNavigateToTransfer?.call(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickAction(
                  'Pay Bills',
                  Icons.receipt,
                  Colors.green,
                  () => _navigateToBills(),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildQuickAction(
                  'Deposit',
                  Icons.add_circle,
                  Colors.purple,
                  () => widget.onNavigateToDeposit?.call(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickAction(
                  'More',
                  Icons.more_horiz,
                  Colors.orange,
                  () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToBills() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BillsScreen(user: _currentUser),
      ),
    );
    if (result == true) {
      // Refresh balance from TransactionManager
      if (TransactionManager.currentUser != null) {
        setState(() {
          _currentUser = TransactionManager.currentUser!;
        });
      }
    }
  }

  Widget _buildQuickAction(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

}