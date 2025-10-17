import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/transaction_manager.dart';
import '../utils/responsive_utils.dart';
import 'account_detail_screen.dart';

class AccountsScreen extends StatefulWidget {
  final User user;
  
  const AccountsScreen({super.key, required this.user});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  late User _currentUser;
  
  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _refreshUserData();
  }
  
  @override
  void didUpdateWidget(AccountsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _currentUser = widget.user;
      _refreshUserData();
    }
  }
  
  Future<void> _refreshUserData() async {
    final updatedUser = TransactionManager.currentUser;
    if (updatedUser != null && mounted) {
      setState(() {
        _currentUser.balance.checking = updatedUser.balance.checking;
        _currentUser.balance.savings = updatedUser.balance.savings;
        _currentUser.balance.total = updatedUser.balance.total;
        widget.user.balance.checking = updatedUser.balance.checking;
        widget.user.balance.savings = updatedUser.balance.savings;
        widget.user.balance.total = updatedUser.balance.total;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveUtils.getMaxContentWidth(),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: ResponsiveUtils.getSafePadding(),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        'My Accounts',
                        style: TextStyle(
                          fontSize: ResponsiveUtils.fontSize(24),
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.refresh,
                          color: const Color(0xFF2563EB),
                          size: ResponsiveUtils.getIconSize(24),
                        ),
                        onPressed: _refreshUserData,
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: ResponsiveUtils.getSafePadding(),
                    child: Column(
                      children: [
                        // Total Balance Card
                        Container(
                          width: double.infinity,
                          padding: ResponsiveUtils.getCardPadding(),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                            ),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(16)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2563EB).withOpacity(0.3),
                                blurRadius: ResponsiveUtils.adaptiveSpacing(20),
                                offset: Offset(0, ResponsiveUtils.adaptiveSpacing(8)),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Balance',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: ResponsiveUtils.fontSize(14),
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(8)),
                              Text(
                                '\$${NumberFormat('#,##0.00').format(_currentUser.balance.total)}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ResponsiveUtils.fontSize(32),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: ResponsiveUtils.adaptiveSpacing(24)),

                        // Account Cards
                        _buildAccountCard(
                          'Checking Account',
                          '****1234',
                          _currentUser.balance.checking,
                          Icons.account_balance_wallet,
                          const Color(0xFF2563EB),
                          'Checking',
                        ),

                        SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),

                        _buildAccountCard(
                          'Savings Account',
                          '****5678',
                          _currentUser.balance.savings,
                          Icons.savings,
                          const Color(0xFF10B981),
                          'Savings',
                        ),

                        SizedBox(height: ResponsiveUtils.adaptiveSpacing(100)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAccountCard(String title, String accountNumber, double balance, IconData icon, Color color, String accountType) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AccountDetailScreen(
              user: _currentUser,
              accountType: accountType,
              accountTitle: title,
              accountNumber: accountNumber,
              balance: balance,
              color: color,
            ),
          ),
        ).then((_) => _refreshUserData());
      },
      child: Container(
        width: double.infinity,
        padding: ResponsiveUtils.getCardPadding(),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: ResponsiveUtils.adaptiveSpacing(10),
              offset: Offset(0, ResponsiveUtils.adaptiveSpacing(2)),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: ResponsiveUtils.adaptiveSpacing(48),
              height: ResponsiveUtils.adaptiveSpacing(48),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(12)),
              ),
              child: Icon(
                icon,
                color: color,
                size: ResponsiveUtils.getIconSize(24),
              ),
            ),
            SizedBox(width: ResponsiveUtils.adaptiveSpacing(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize(16),
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.adaptiveSpacing(4)),
                  Text(
                    accountNumber,
                    style: TextStyle(
                      fontSize: ResponsiveUtils.fontSize(14),
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${NumberFormat('#,##0.00').format(balance)}',
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize(18),
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: ResponsiveUtils.adaptiveSpacing(4)),
                Icon(
                  Icons.arrow_forward_ios,
                  color: const Color(0xFF64748B),
                  size: ResponsiveUtils.getIconSize(16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}