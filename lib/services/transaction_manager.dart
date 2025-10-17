import '../models/user.dart';
import 'database_service.dart';

class TransactionManager {
  static User? _currentUser;
  static List<Transaction> _transactions = [];

  static Future<void> setCurrentUser(User user) async {
    _currentUser = user;
    await _loadUserTransactions();
  }

  static User? get currentUser => _currentUser;

  static Future<void> _loadUserTransactions() async {
    try {
      _transactions = await DatabaseService.getTransactions();
    } catch (e) {
      print('Failed to load user transactions: $e');
      _transactions = [];
    }
  }

  static List<Transaction> getTransactions() {
    return List.from(_transactions);
  }

  static Future<void> refreshTransactions() async {
    await _loadUserTransactions();
  }
  
  static Balance getCurrentBalance() {
    return _currentUser?.balance ?? Balance(checking: 0, savings: 0, total: 0);
  }
  


  static Future<void> addTransaction(Transaction transaction) async {
    // Add to in-memory list first
    _transactions.insert(0, transaction);
    
    if (_currentUser != null) {
      // Update balance based on transaction type
      double amount = transaction.amount.abs();
      
      if (transaction.type == 'expense' || transaction.type == 'transfer' || transaction.type == 'payment') {
        _currentUser!.balance.checking = (_currentUser!.balance.checking - amount).clamp(0, double.infinity);
        _currentUser!.balance.total = (_currentUser!.balance.total - amount).clamp(0, double.infinity);
      } else if (transaction.type == 'income' || transaction.type == 'deposit') {
        _currentUser!.balance.checking += amount;
        _currentUser!.balance.total += amount;
      }
      
      // Save to database
      try {
        await DatabaseService.addTransaction(transaction);
        await DatabaseService.updateUserBalance(_currentUser!.balance);
      } catch (e) {
        print('Failed to save transaction to database: $e');
      }
    }
  }

  static Future<void> processTransfer(String recipientName, double amount, String note) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Transfer to $recipientName',
      description: note.isNotEmpty ? note : 'Money transfer',
      amount: -amount,
      date: DateTime.now(),
      type: 'transfer',
      category: 'Transfer',
      status: 'completed',
      accountType: 'Checking',
      reference: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
    );
    
    await addTransaction(transaction);
  }

  static Future<void> processBillPayment(String billName, double amount, String category) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: billName,
      description: 'Bill payment',
      amount: -amount,
      date: DateTime.now(),
      type: 'payment',
      category: category,
      status: 'completed',
      accountType: 'Checking',
      reference: 'BILL-${DateTime.now().millisecondsSinceEpoch}',
    );
    
    await addTransaction(transaction);
  }

  static Future<void> processDeposit(double amount, String description) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Deposit',
      description: description,
      amount: amount,
      date: DateTime.now(),
      type: 'deposit',
      category: 'Deposit',
      status: 'completed',
      accountType: 'Checking',
      reference: 'DEP-${DateTime.now().millisecondsSinceEpoch}',
    );
    
    await addTransaction(transaction);
  }
}