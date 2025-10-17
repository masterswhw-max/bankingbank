class User {
  final String name;
  final String email;
  final String phone;
  final String address;
  final DateTime memberSince;
  final String accountType;
  Balance balance;
  final List<BankCard> cards;

  User({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.memberSince,
    required this.accountType,
    required this.balance,
    required this.cards,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      memberSince: DateTime.parse(json['memberSince']),
      accountType: json['accountType'],
      balance: Balance.fromJson(json['balance']),
      cards: (json['cards'] as List).map((card) => BankCard.fromJson(card)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'memberSince': memberSince.toIso8601String(),
      'accountType': accountType,
      'balance': balance.toJson(),
      'cards': cards.map((card) => card.toJson()).toList(),
    };
  }
}

class Balance {
  double checking;
  double savings;
  double total;

  Balance({
    required this.checking,
    required this.savings,
    required this.total,
  });

  factory Balance.fromJson(Map<String, dynamic> json) {
    return Balance(
      checking: json['checking'].toDouble(),
      savings: json['savings'].toDouble(),
      total: json['total'].toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'checking': checking,
      'savings': savings,
      'total': total,
    };
  }
}

class BankCard {
  final String id;
  final String type;
  final String name;
  final String number;
  final double balance;
  final double? limit;
  final String expiry;
  final String status;
  final List<int> gradientColors;

  BankCard({
    required this.id,
    required this.type,
    required this.name,
    required this.number,
    required this.balance,
    this.limit,
    required this.expiry,
    required this.status,
    required this.gradientColors,
  });

  factory BankCard.fromJson(Map<String, dynamic> json) {
    return BankCard(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      number: json['number'],
      balance: json['balance'].toDouble(),
      limit: json['limit']?.toDouble(),
      expiry: json['expiry'],
      status: json['status'],
      gradientColors: List<int>.from(json['gradientColors']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'number': number,
      'balance': balance,
      'limit': limit,
      'expiry': expiry,
      'status': status,
      'gradientColors': gradientColors,
    };
  }
}

class Transaction {
  final String id;
  final String name;
  final String description;
  final double amount;
  final DateTime date;
  final String type;
  final String category;
  final String status;
  final String? reference;
  final String? accountType;

  Transaction({
    required this.id,
    required this.name,
    required this.description,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
    required this.status,
    this.reference,
    this.accountType,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      amount: json['amount'].toDouble(),
      date: DateTime.parse(json['date']),
      type: json['type'],
      category: json['category'],
      status: json['status'],
      reference: json['reference'],
      accountType: json['accountType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type,
      'category': category,
      'status': status,
      'reference': reference,
      'accountType': accountType,
    };
  }
}

class Contact {
  final String id;
  final String name;
  final String phone;
  final String? avatar;
  final bool recent;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.avatar,
    required this.recent,
  });

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      avatar: json['avatar'],
      recent: json['recent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'avatar': avatar,
      'recent': recent,
    };
  }
}