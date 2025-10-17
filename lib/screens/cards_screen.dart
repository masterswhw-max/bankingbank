import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../utils/responsive_utils.dart';

class CardsScreen extends StatefulWidget {
  final User user;
  
  const CardsScreen({super.key, required this.user});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  int _activeCardIndex = 0;
  bool _numberVisible = false;
  bool _onlineTransactions = true;
  bool _contactlessPayments = true;
  bool _internationalUsage = false;

  List<BankCard> _cards = [];
  late User _currentUser;
  
  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadUserCards();
    _refreshUserData();
  }
  
  Future<void> _refreshUserData() async {
    final updatedUser = await DatabaseService.getCurrentUser();
    if (updatedUser != null && mounted) {
      setState(() {
        _currentUser = updatedUser;
      });
    }
  }
  
  void _loadUserCards() async {
    final currentUser = await DatabaseService.getCurrentUser();
    setState(() {
      _cards = currentUser?.cards.isNotEmpty == true ? currentUser!.cards : _defaultCards;
    });
  }
  
  final List<BankCard> _defaultCards = [
    BankCard(
      id: '1',
      type: 'Debit',
      name: 'EZ Bank Debit',
      number: '•••• •••• •••• 1234',
      balance: 8230.32,
      expiry: '12/28',
      status: 'Active',
      gradientColors: [0xFF6366F1, 0xFF8B5CF6],
    ),
    BankCard(
      id: '2',
      type: 'Platinum Credit',
      name: 'EZ Bank Platinum',
      number: '•••• •••• •••• 5678',
      balance: 2500.00,
      limit: 10000.00,
      expiry: '08/27',
      status: 'Active',
      gradientColors: [0xFF1F2937, 0xFF374151],
    ),
    BankCard(
      id: '3',
      type: 'Gold Credit',
      name: 'EZ Bank Gold',
      number: '•••• •••• •••• 9012',
      balance: 1200.00,
      limit: 5000.00,
      expiry: '03/26',
      status: 'Frozen',
      gradientColors: [0xFFF59E0B, 0xFFEA580C],
    ),
  ];

  final List<Transaction> _cardTransactions = [
    Transaction(
      id: '001',
      name: 'Amazon',
      description: 'Online purchase',
      amount: -89.99,
      date: DateTime.now().subtract(const Duration(hours: 3)),
      type: 'expense',
      category: 'Shopping',
      status: 'completed',
    ),
    Transaction(
      id: '002',
      name: 'Starbucks',
      description: 'Coffee purchase',
      amount: -4.50,
      date: DateTime.now().subtract(const Duration(days: 1)),
      type: 'expense',
      category: 'Food',
      status: 'completed',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header with glassmorphism
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B).withOpacity(0.85) : Colors.white.withOpacity(0.85),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Cards',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: Color(0xFF2563EB)),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Card carousel
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      onPageChanged: (index) => setState(() => _activeCardIndex = index),
                      itemCount: _cards.length,
                      controller: PageController(viewportFraction: 0.85),
                      itemBuilder: (context, index) {
                        final card = _cards[index];
                        final isActive = index == _activeCardIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: isActive ? 0 : 10,
                          ),
                          transform: Matrix4.identity()..scale(isActive ? 1.0 : 0.95),
                          child: _buildCard(card),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: _cards.asMap().entries.map((entry) {
                      final isActive = entry.key == _activeCardIndex;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  // Card actions
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            _cards[_activeCardIndex].status == 'Active' ? 'Freeze Card' : 'Unfreeze Card',
                            Icons.ac_unit,
                            const Color(0xFF2563EB),
                            _toggleCardFreeze,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            'Make Payment',
                            Icons.payment,
                            const Color(0xFF10B981),
                            _showMakePayment,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Card details section
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Card Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Card Type', _cards[_activeCardIndex].type),
                        _buildDetailRow('Status', _cards[_activeCardIndex].status, 
                            statusColor: _cards[_activeCardIndex].status == 'Active' 
                                ? const Color(0xFF10B981) 
                                : const Color(0xFFEF4444)),
                        if (_cards[_activeCardIndex].limit != null)
                          _buildDetailRow('Credit Limit', '\$${NumberFormat('#,##0.00').format(_cards[_activeCardIndex].limit!)}'),
                        if (_cards[_activeCardIndex].limit != null)
                          _buildDetailRow('Outstanding Balance', '\$${NumberFormat('#,##0.00').format(_cards[_activeCardIndex].balance)}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Card controls
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Card Controls',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildControlRow(
                          'Online Transactions',
                          Icons.shield,
                          _onlineTransactions,
                          (value) => setState(() => _onlineTransactions = value),
                        ),
                        _buildControlRow(
                          'Contactless Payments',
                          Icons.contactless,
                          _contactlessPayments,
                          (value) => setState(() => _contactlessPayments = value),
                        ),
                        _buildControlRow(
                          'International Usage',
                          Icons.public,
                          _internationalUsage,
                          (value) => setState(() => _internationalUsage = value),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Recent transactions
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._cardTransactions.map((transaction) => _buildTransactionItem(transaction)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 100), // Bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BankCard card) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(card.gradientColors[0]),
            Color(card.gradientColors[1]),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(card.gradientColors[0]).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative blur circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EZ BANK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: card.status == 'Active' 
                              ? const Color(0xFF10B981).withOpacity(0.2)
                              : const Color(0xFFEF4444).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          card.status,
                          style: TextStyle(
                            color: card.status == 'Active' 
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _numberVisible = !_numberVisible),
                    child: Icon(
                      _numberVisible ? Icons.visibility : Icons.visibility_off,
                      color: Colors.white.withOpacity(0.8),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                _numberVisible ? '4532 1234 5678 1234' : card.number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card.limit != null ? 'Available Credit' : 'Account Balance',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '\$${NumberFormat('#,##0.00').format(_currentUser.balance.checking)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Valid Thru',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        card.expiry,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? statusColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: statusColor ?? Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlRow(String title, IconData icon, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF2563EB),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Transaction transaction) {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_upward,
              color: Color(0xFFEF4444),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                Text(
                  '${transaction.description} • ${DateFormat('MMM dd').format(transaction.date)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '\$${NumberFormat('#,##0.00').format(transaction.amount.abs())}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _toggleCardFreeze() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_cards[_activeCardIndex].status == 'Active' ? 'Freeze Card' : 'Unfreeze Card'),
        content: Text(
          _cards[_activeCardIndex].status == 'Active'
              ? 'Are you sure you want to freeze this card? You won\'t be able to make transactions.'
              : 'Are you sure you want to unfreeze this card?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _cards[_activeCardIndex] = BankCard(
                  id: _cards[_activeCardIndex].id,
                  type: _cards[_activeCardIndex].type,
                  name: _cards[_activeCardIndex].name,
                  number: _cards[_activeCardIndex].number,
                  balance: _cards[_activeCardIndex].balance,
                  limit: _cards[_activeCardIndex].limit,
                  expiry: _cards[_activeCardIndex].expiry,
                  status: _cards[_activeCardIndex].status == 'Active' ? 'Frozen' : 'Active',
                  gradientColors: _cards[_activeCardIndex].gradientColors,
                );
              });
              Navigator.pop(context);
            },
            child: Text(_cards[_activeCardIndex].status == 'Active' ? 'Freeze' : 'Unfreeze'),
          ),
        ],
      ),
    );
  }

  void _showCardSettings() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Card Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change PIN'),
              onTap: () {
                Navigator.pop(context);
                _showChangePin();
              },
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text('Card Limits'),
              onTap: () {
                Navigator.pop(context);
                _showCardLimits();
              },
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Block Card'),
              onTap: () {
                Navigator.pop(context);
                _showBlockCard();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePin() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change PIN'),
        content: const Text('PIN change functionality would be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCardLimits() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Card Limits'),
        content: const Text('Daily limit: \$5,000\nMonthly limit: \$50,000'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBlockCard() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Block Card'),
        content: const Text('Are you sure you want to permanently block this card?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Block'),
          ),
        ],
      ),
    );
  }
  
  void _showMakePayment() {
    final amountController = TextEditingController();
    final merchantController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Make Card Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: merchantController,
              decoration: const InputDecoration(
                labelText: 'Merchant/Store',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (amountController.text.isNotEmpty && merchantController.text.isNotEmpty) {
                final amount = double.tryParse(amountController.text);
                if (amount != null && amount > 0) {
                  final transaction = Transaction(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: merchantController.text,
                    description: 'Card payment - ${_cards[_activeCardIndex].name}',
                    amount: -amount,
                    date: DateTime.now(),
                    type: 'expense',
                    category: 'Shopping',
                    status: 'completed',
                    accountType: 'Checking',
                  );
                  await DatabaseService.addTransaction(transaction);
                  
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Payment of \$${amount.toStringAsFixed(2)} processed successfully')),
                  );
                }
              }
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }
}