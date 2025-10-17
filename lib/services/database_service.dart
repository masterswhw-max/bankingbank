import '../models/user.dart';
import 'simple_database.dart';

class DatabaseService {
  static Future<void> initializeDatabase() async {
    await SimpleDatabase.initialize();
  }

  static Future<User?> authenticateUser(String username, String password) async {
    return await SimpleDatabase.authenticateUser(username, password);
  }

  static Future<Map<String, dynamic>?> validateExistingMember(String email, String phone) async {
    return await SimpleDatabase.validateExistingMember(email, phone);
  }

  static Future<bool> registerExistingMember(String username, String password, String email, String phone) async {
    return await SimpleDatabase.registerExistingMember(username, password, email, phone);
  }

  static Future<User?> getCurrentUser() async {
    return await SimpleDatabase.getCurrentUser();
  }

  static Future<void> updateUserBalance(Balance newBalance) async {
    await SimpleDatabase.updateUserBalance(newBalance);
  }

  static Future<void> addTransaction(Transaction transaction) async {
    await SimpleDatabase.addTransaction(transaction);
  }

  static Future<List<Transaction>> getTransactions() async {
    return await SimpleDatabase.getTransactions();
  }

  static Future<void> transferToMember(String recipientUsername, double amount) async {
    await SimpleDatabase.transferToMember(recipientUsername, amount);
  }

  static Future<void> logout() async {
    await SimpleDatabase.logout();
  }

  static Future<List<Map<String, dynamic>>> getUnregisteredMembers() async {
    return await SimpleDatabase.getUnregisteredMembers();
  }
}