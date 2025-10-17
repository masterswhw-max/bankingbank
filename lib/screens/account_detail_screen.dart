import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/transaction_manager.dart';
import '../utils/responsive_utils.dart';

class AccountDetailScreen extends StatefulWidget {
  final User user;
  final String accountType;
  final String accountTitle;
  final String accountNumber;
  double balance;
  final Color color;
  
  AccountDetailScreen({
    super.key,
    required this.user,
    required this.accountType,
    required this.accountTitle,
    required this.accountNumber,
    required this.balance,
    required this.color,
  });

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  List<Transaction> _transactions = [];
  List<Transaction> _filteredTransactions = [];
  String _selectedFilter = 'All';
  final TextEditingController _searchController = TextEditingController();
  bool _balanceVisible = true;
  
  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _updateBalance();
  }
  
  void _updateBalance() {
    final updatedUser = TransactionManager.currentUser;
    if (updatedUser != null) {
      setState(() {
        if (widget.accountType == 'Checking') {
          widget.balance = updatedUser.balance.checking;
        } else if (widget.accountType == 'Savings') {
          widget.balance = updatedUser.balance.savings;
        }
      });
    }
  }
  
  Future<void> _loadTransactions() async {
    final allTransactions = TransactionManager.getTransactions();
    setState(() {
      _transactions = allTransactions.where((t) => 
        t.accountType == widget.accountType || t.accountType == null
      ).toList();
      _filteredTransactions = _transactions;
    });
    _updateBalance();
  }
  
  void _filterTransactions() {
    setState(() {
      _filteredTransactions = _transactions.where((transaction) {
        final matchesSearch = transaction.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
                            transaction.description.toLowerCase().contains(_searchController.text.toLowerCase());
        
        final matchesFilter = _selectedFilter == 'All' ||
                            (_selectedFilter == 'Income' && (transaction.type == 'income' || transaction.type == 'deposit')) ||
                            (_selectedFilter == 'Expenses' && (transaction.type == 'expense' || transaction.type == 'payment' || transaction.type == 'transfer'));
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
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
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          size: ResponsiveUtils.getIconSize(24),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        widget.accountTitle,
                        style: TextStyle(
                          fontSize: ResponsiveUtils.fontSize(20),
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          Icons.download,
                          color: widget.color,
                          size: ResponsiveUtils.getIconSize(24),
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: ResponsiveUtils.getSafePadding(),
                    child: Column(
                      children: [
                        // Account Info Card
                        Container(
                          width: double.infinity,
                          padding: ResponsiveUtils.getCardPadding(),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [widget.color, widget.color.withOpacity(0.8)],
                            ),
                            borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(16)),
                            boxShadow: [
                              BoxShadow(
                                color: widget.color.withOpacity(0.3),
                                blurRadius: ResponsiveUtils.adaptiveSpacing(20),
                                offset: Offset(0, ResponsiveUtils.adaptiveSpacing(8)),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Account Balance',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: ResponsiveUtils.fontSize(14),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => setState(() => _balanceVisible = !_balanceVisible),
                                    child: Icon(
                                      _balanceVisible ? Icons.visibility : Icons.visibility_off,
                                      color: Colors.white70,
                                      size: ResponsiveUtils.getIconSize(20),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(8)),
                              Text(
                                _balanceVisible 
                                    ? '\$${NumberFormat('#,##0.00').format(widget.balance)}'
                                    : '••••••',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: ResponsiveUtils.fontSize(32),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                              Row(
                                children: [
                                  Text(
                                    'Account Number: ',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: ResponsiveUtils.fontSize(14),
                                    ),
                                  ),
                                  Text(
                                    widget.accountNumber,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: ResponsiveUtils.fontSize(14),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: ResponsiveUtils.adaptiveSpacing(24)),

                        // Search and Filter
                        Container(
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
                          child: Column(
                            children: [
                              // Search bar
                              TextField(
                                controller: _searchController,
                                onChanged: (_) => _filterTransactions(),
                                decoration: InputDecoration(
                                  hintText: 'Search transactions',
                                  prefixIcon: Icon(Icons.search, color: const Color(0xFF64748B), size: ResponsiveUtils.getIconSize(20)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                                ),
                              ),
                              SizedBox(height: ResponsiveUtils.adaptiveSpacing(16)),
                              
                              // Filter pills
                              Row(
                                children: [
                                  _buildFilterPill('All'),
                                  SizedBox(width: ResponsiveUtils.adaptiveSpacing(8)),
                                  _buildFilterPill('Income'),
                                  SizedBox(width: ResponsiveUtils.adaptiveSpacing(8)),
                                  _buildFilterPill('Expenses'),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: ResponsiveUtils.adaptiveSpacing(24)),

                        // Transaction Summary
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryCard(
                                'This Month Income',
                                _getMonthlyIncome(),
                                const Color(0xFF10B981),
                                Icons.trending_up,
                              ),
                            ),
                            SizedBox(width: ResponsiveUtils.adaptiveSpacing(12)),
                            Expanded(
                              child: _buildSummaryCard(
                                'This Month Expenses',
                                _getMonthlyExpenses(),
                                const Color(0xFFEF4444),
                                Icons.trending_down,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: ResponsiveUtils.adaptiveSpacing(24)),

                        // Transactions List
                        Container(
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: ResponsiveUtils.getCardPadding(),
                                child: Text(
                                  'Recent Transactions',
                                  style: TextStyle(
                                    fontSize: ResponsiveUtils.fontSize(18),
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              if (_filteredTransactions.isEmpty)
                                Padding(
                                  padding: ResponsiveUtils.getCardPadding(),
                                  child: Center(
                                    child: Text(
                                      'No transactions found',
                                      style: TextStyle(
                                        color: const Color(0xFF64748B),
                                        fontSize: ResponsiveUtils.fontSize(16),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                Column(
                                  children: _filteredTransactions.map((transaction) => 
                                    _buildTransactionItem(transaction)
                                  ).toList(),
                                ),
                            ],
                          ),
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

  Widget _buildFilterPill(String filter) {
    final isSelected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
        _filterTransactions();
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.adaptiveSpacing(16),
          vertical: ResponsiveUtils.adaptiveSpacing(8),
        ),
        decoration: BoxDecoration(
          color: isSelected ? widget.color : Colors.transparent,
          borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(20)),
          border: Border.all(
            color: isSelected ? widget.color : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          filter,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontSize: ResponsiveUtils.fontSize(14),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, double amount, Color color, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: ResponsiveUtils.getIconSize(16)),
              SizedBox(width: ResponsiveUtils.adaptiveSpacing(4)),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: const Color(0xFF64748B),
                    fontSize: ResponsiveUtils.fontSize(12),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.adaptiveSpacing(8)),
          Text(
            '\$${NumberFormat('#,##0.00').format(amount.abs())}',
            style: TextStyle(
              color: color,
              fontSize: ResponsiveUtils.fontSize(18),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isIncome = transaction.type == 'income' || transaction.type == 'deposit';
    final color = isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    
    return Container(
      padding: ResponsiveUtils.getCardPadding(),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: ResponsiveUtils.adaptiveSpacing(40),
            height: ResponsiveUtils.adaptiveSpacing(40),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(8)),
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              color: color,
              size: ResponsiveUtils.getIconSize(20),
            ),
          ),
          SizedBox(width: ResponsiveUtils.adaptiveSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.name,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize(16),
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  '${transaction.description} • ${DateFormat('MMM dd, HH:mm').format(transaction.date)}',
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
                '${isIncome ? '+' : ''}\$${NumberFormat('#,##0.00').format(transaction.amount.abs())}',
                style: TextStyle(
                  fontSize: ResponsiveUtils.fontSize(16),
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveUtils.adaptiveSpacing(8),
                  vertical: ResponsiveUtils.adaptiveSpacing(2),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(ResponsiveUtils.adaptiveSpacing(4)),
                ),
                child: Text(
                  transaction.status,
                  style: TextStyle(
                    fontSize: ResponsiveUtils.fontSize(12),
                    color: const Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _getMonthlyIncome() {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    
    return _transactions
        .where((t) => 
            (t.type == 'income' || t.type == 'deposit') &&
            t.date.isAfter(thisMonth))
        .fold(0.0, (sum, t) => sum + t.amount.abs());
  }

  double _getMonthlyExpenses() {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    
    return _transactions
        .where((t) => 
            (t.type == 'expense' || t.type == 'payment' || t.type == 'transfer') &&
            t.date.isAfter(thisMonth))
        .fold(0.0, (sum, t) => sum + t.amount.abs());
  }
}