class ValidationUtils {
  // FR 19: Validate transfer amount is positive and within limits
  static String? validateTransferAmount(double amount, double availableBalance) {
    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }
    
    // Check if amount exceeds available balance (FR 21)
    if (amount > availableBalance) {
      return 'Insufficient balance. Available: \$${availableBalance.toStringAsFixed(2)}';
    }
    
    // Set reasonable transaction limits
    const double maxSingleTransfer = 5000.00;
    if (amount > maxSingleTransfer) {
      return 'Single transfer limit is \$${maxSingleTransfer.toStringAsFixed(2)}';
    }
    
    return null;
  }
  
  // FR 18: Validate account numbers are numeric and 10-16 digits
  static String? validateAccountNumber(String accountNumber) {
    if (accountNumber.isEmpty) {
      return 'Account number is required';
    }
    
    final trimmed = accountNumber.trim();
    
    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      return 'Account number must contain only digits';
    }
    
    if (trimmed.length < 10 || trimmed.length > 16) {
      return 'Account number must be 10-16 digits long';
    }
    
    return null;
  }
  
  static String? validateRoutingNumber(String routingNumber) {
    if (routingNumber.isEmpty) {
      return 'Routing number is required';
    }
    
    final trimmed = routingNumber.trim();
    
    if (!RegExp(r'^[0-9]{9}$').hasMatch(trimmed)) {
      return 'Routing number must be exactly 9 digits';
    }
    
    return null;
  }
}