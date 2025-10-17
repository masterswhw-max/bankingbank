import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class SimpleDatabase {
  static const String _usersKey = 'users_data';
  static const String _transactionsKey = 'transactions_data';
  static const String _currentUserKey = 'current_user';
  
  static String? _currentUsername;

  static Future<void> initialize() async {
    await initializeDatabase();
  }

  static Future<void> initializeDatabase() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Initialize with default users if not exists
    if (!prefs.containsKey(_usersKey)) {
      await _createDefaultUsers();
    }
  }

  static Future<void> _createDefaultUsers() async {
    final users = {
      'johndoe': {
        'password': 'Password1',
        'name': 'John Doe',
        'email': 'john.doe@ezbank.com',
        'phone': '+1 (555) 123-4567',
        'address': '123 Main St, New York, NY 10001',
        'memberSince': '2020-01-15T00:00:00.000Z',
        'accountType': 'Premium',
        'checking': 8230.32,
        'savings': 4220.00,
        'total': 12450.32,
      },
      'janesmith': {
        'password': 'SecurePass2',
        'name': 'Jane Smith',
        'email': 'jane.smith@ezbank.com',
        'phone': '+1 (555) 987-6543',
        'address': '456 Oak Ave, Los Angeles, CA 90210',
        'memberSince': '2019-03-22T00:00:00.000Z',
        'accountType': 'Member',
        'checking': 15750.80,
        'savings': 8900.45,
        'total': 24651.25,
      },
      'mikejohnson': {
        'password': 'MyPass123',
        'name': 'Mike Johnson',
        'email': 'mike.johnson@ezbank.com',
        'phone': '+1 (555) 456-7890',
        'address': '789 Pine St, Chicago, IL 60601',
        'memberSince': '2021-07-10T00:00:00.000Z',
        'accountType': 'Member',
        'checking': 3420.15,
        'savings': 1850.30,
        'total': 5270.45,
      },
      'sarahwilson': {
        'password': 'StrongPass4',
        'name': 'Sarah Wilson',
        'email': 'sarah.wilson@ezbank.com',
        'phone': '+1 (555) 321-0987',
        'address': '321 Elm Dr, Miami, FL 33101',
        'memberSince': '2018-11-05T00:00:00.000Z',
        'accountType': 'Member',
        'checking': 25680.90,
        'savings': 45320.75,
        'total': 71001.65,
      },
    };

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  static Future<User?> authenticateUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    
    if (usersJson != null) {
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      final userData = users[username] as Map<String, dynamic>?;
      
      if (userData != null && userData['password'] == password) {
        _currentUsername = username;
        await prefs.setString(_currentUserKey, username);
        
        return User(
          name: userData['name'],
          email: userData['email'],
          phone: userData['phone'],
          address: userData['address'],
          memberSince: DateTime.parse(userData['memberSince']),
          accountType: userData['accountType'],
          balance: Balance(
            checking: userData['checking'].toDouble(),
            savings: userData['savings'].toDouble(),
            total: userData['total'].toDouble(),
          ),
          cards: [],
        );
      }
    }
    return null;
  }

  static Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_currentUserKey);
    
    if (username != null) {
      _currentUsername = username;
      final usersJson = prefs.getString(_usersKey);
      
      if (usersJson != null) {
        final users = jsonDecode(usersJson) as Map<String, dynamic>;
        final userData = users[username] as Map<String, dynamic>?;
        
        if (userData != null) {
          return User(
            name: userData['name'],
            email: userData['email'],
            phone: userData['phone'],
            address: userData['address'],
            memberSince: DateTime.parse(userData['memberSince']),
            accountType: userData['accountType'],
            balance: Balance(
              checking: userData['checking'].toDouble(),
              savings: userData['savings'].toDouble(),
              total: userData['total'].toDouble(),
            ),
            cards: [],
          );
        }
      }
    }
    return null;
  }

  static Future<void> updateUserBalance(Balance balance) async {
    if (_currentUsername == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    
    if (usersJson != null) {
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      final userData = users[_currentUsername!] as Map<String, dynamic>?;
      
      if (userData != null) {
        userData['checking'] = balance.checking;
        userData['savings'] = balance.savings;
        userData['total'] = balance.total;
        
        await prefs.setString(_usersKey, jsonEncode(users));
      }
    }
  }

  static Future<void> addTransaction(Transaction transaction) async {
    if (_currentUsername == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getString(_transactionsKey) ?? '{}';
    final allTransactions = jsonDecode(transactionsJson) as Map<String, dynamic>;
    
    final userTransactions = allTransactions[_currentUsername!] as List<dynamic>? ?? [];
    
    userTransactions.insert(0, {
      'id': transaction.id,
      'name': transaction.name,
      'description': transaction.description,
      'amount': transaction.amount,
      'date': transaction.date.toIso8601String(),
      'type': transaction.type,
      'category': transaction.category,
      'status': transaction.status,
      'reference': transaction.reference,
      'accountType': transaction.accountType,
    });
    
    allTransactions[_currentUsername!] = userTransactions;
    await prefs.setString(_transactionsKey, jsonEncode(allTransactions));
  }

  static Future<List<Transaction>> getTransactions() async {
    if (_currentUsername == null) return [];
    
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getString(_transactionsKey) ?? '{}';
    final allTransactions = jsonDecode(transactionsJson) as Map<String, dynamic>;
    
    final userTransactions = allTransactions[_currentUsername!] as List<dynamic>? ?? [];
    
    return userTransactions.map((t) => Transaction(
      id: t['id'],
      name: t['name'],
      description: t['description'],
      amount: t['amount'].toDouble(),
      date: DateTime.parse(t['date']),
      type: t['type'],
      category: t['category'],
      status: t['status'],
      reference: t['reference'],
      accountType: t['accountType'],
    )).toList();
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    _currentUsername = null;
  }

  static Future<Map<String, dynamic>?> validateExistingMember(String email, String phone) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    
    if (usersJson != null) {
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      
      for (final entry in users.entries) {
        final userData = entry.value as Map<String, dynamic>;
        if (userData['email'] == email && userData['phone'] == phone) {
          return {
            'username': entry.key,
            'name': userData['name'],
            'email': userData['email'],
            'phone': userData['phone'],
          };
        }
      }
    }
    return null;
  }

  static Future<bool> registerExistingMember(String username, String password, String email, String phone) async {
    final memberData = await validateExistingMember(email, phone);
    if (memberData == null) return false;
    
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    
    if (usersJson != null) {
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      final existingUsername = memberData['username'] as String;
      
      if (users.containsKey(existingUsername)) {
        final userData = users[existingUsername] as Map<String, dynamic>;
        userData['password'] = password;
        
        // Also add with new username if different
        if (username != existingUsername) {
          users[username] = Map<String, dynamic>.from(userData);
        }
        
        await prefs.setString(_usersKey, jsonEncode(users));
        return true;
      }
    }
    return false;
  }

  static Future<void> transferToMember(String recipientUsername, double amount) async {
    if (_currentUsername == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    
    if (usersJson != null) {
      final users = jsonDecode(usersJson) as Map<String, dynamic>;
      final senderData = users[_currentUsername!] as Map<String, dynamic>?;
      final recipientData = users[recipientUsername] as Map<String, dynamic>?;
      
      if (senderData != null && recipientData != null) {
        // Update sender balance
        senderData['checking'] = (senderData['checking'] as double) - amount;
        senderData['total'] = (senderData['total'] as double) - amount;
        
        // Update recipient balance
        recipientData['checking'] = (recipientData['checking'] as double) + amount;
        recipientData['total'] = (recipientData['total'] as double) + amount;
        
        await prefs.setString(_usersKey, jsonEncode(users));
      }
    }
  }

  static Future<List<Map<String, dynamic>>> getUnregisteredMembers() async {
    // Return empty list for now - this would typically come from a server
    return [];
  }
}