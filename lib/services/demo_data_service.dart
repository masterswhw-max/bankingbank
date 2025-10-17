import '../models/user.dart';

class DemoDataService {
  static User? _currentUser;
  static List<Transaction> _transactions = [];

  static User? get currentUser => _currentUser;

  static void setCurrentUser(User user) {
    _currentUser = user;
    _initializeDemoTransactions();
  }

  static void _initializeDemoTransactions() {
    _transactions = [
      Transaction(
        id: '001',
        name: 'Netflix',
        description: 'Monthly subscription',
        amount: -15.99,
        date: DateTime.now().subtract(const Duration(hours: 2)),
        type: 'expense',
        category: 'Entertainment',
        status: 'completed',
        accountType: 'Checking',
      ),
      Transaction(
        id: '002',
        name: 'Salary',
        description: 'Monthly salary deposit',
        amount: 3250.00,
        date: DateTime.now().subtract(const Duration(days: 1)),
        type: 'income',
        category: 'Salary',
        status: 'completed',
        accountType: 'Checking',
      ),
      Transaction(
        id: '003',
        name: 'Groceries',
        description: 'Walmart purchase',
        amount: -89.32,
        date: DateTime.now().subtract(const Duration(days: 2)),
        type: 'expense',
        category: 'Food',
        status: 'completed',
        accountType: 'Checking',
      ),
    ];
  }

  static List<Transaction> getTransactions() {
    return List.from(_transactions);
  }

  static List<Transaction> getTransactionsByAccount(String accountType) {
    return _transactions.where((t) => 
      t.accountType == accountType || t.accountType == null
    ).toList();
  }

  static void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction);
    
    // Update balance
    if (_currentUser != null) {
      if (transaction.type == 'expense' || transaction.type == 'transfer' || transaction.type == 'payment') {
        _currentUser!.balance.checking -= transaction.amount.abs();
        _currentUser!.balance.total -= transaction.amount.abs();
      } else if (transaction.type == 'income' || transaction.type == 'deposit') {
        _currentUser!.balance.checking += transaction.amount.abs();
        _currentUser!.balance.total += transaction.amount.abs();
      }
    }
  }

  static void updateBalance(Balance newBalance) {
    if (_currentUser != null) {
      _currentUser!.balance = newBalance;
    }
  }
}