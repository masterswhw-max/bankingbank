import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../services/session_service.dart';
import '../services/transaction_manager.dart';
import '../utils/responsive_utils.dart';
import 'login_screen.dart';
import 'dashboard_screen.dart';
import 'transfer_screen.dart';
import 'history_screen.dart';
import 'cards_screen.dart';
import 'settings_screen.dart';
import 'deposit_screen.dart';
import 'bills_screen.dart';
import 'accounts_screen.dart';

class MainScreen extends StatefulWidget {
  final User user;
  
  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  late User _currentUser;
  
  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _initializeUser();
  }
  
  Future<void> _initializeUser() async {
    await TransactionManager.setCurrentUser(_currentUser);
    await _refreshUserData();
  }
  
  Future<void> _refreshUserData() async {
    try {
      // Get updated balance from TransactionManager
      final updatedUser = TransactionManager.currentUser;
      if (updatedUser != null && mounted) {
        setState(() {
          _currentUser.balance.checking = updatedUser.balance.checking;
          _currentUser.balance.savings = updatedUser.balance.savings;
          _currentUser.balance.total = updatedUser.balance.total;
        });
      }
    } catch (e) {
      debugPrint('Error refreshing user data: $e');
    }
  }
  


  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    // Always refresh when navigating to ensure balance is current
    Future.delayed(const Duration(milliseconds: 100), () {
      _refreshUserData();
    });
  }

  void navigateToTransfer() {
    _onItemTapped(1);
  }
  
  void _handleTransferComplete() {
    _refreshUserData();
    setState(() {});
  }

  void navigateToDeposit() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DepositScreen(user: _currentUser)),
    ).then((_) {
      _refreshUserData();
      setState(() {}); // Force rebuild
    });
  }

  void navigateToBills() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BillsScreen(user: _currentUser)),
    ).then((_) {
      _refreshUserData();
      setState(() {}); // Force rebuild
    });
  }

  Future<void> _logout() async {
    try {
      await DatabaseService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('Error during logout: $e');
      // Force logout even if there's an error
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  void _handleSessionExpired() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session expired. Please login again.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    
    return SessionWrapper(
      onSessionExpired: _handleSessionExpired,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        body: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveUtils.getMaxContentWidth(),
            ),
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _selectedIndex = index);
                if (index == 0) _refreshUserData();
              },
          children: [
            Container(
              child: DashboardScreen(
                key: ValueKey(_currentUser.balance.total),
                user: _currentUser,
                onNavigateToTransfer: navigateToTransfer,
                onNavigateToDeposit: navigateToDeposit,
                onNavigateToBills: navigateToBills,
              ),
            ),
            Container(
              child: TransferScreen(
                key: ValueKey('transfer_${_currentUser.balance.total}'),
                user: _currentUser,
                onTransferComplete: _refreshUserData,
              ),
            ),
            Container(
              child: AccountsScreen(
                key: ValueKey('${_currentUser.balance.total}_${_currentUser.balance.checking}'),
                user: _currentUser,
              ),
            ),
            HistoryScreen(
              key: ValueKey('history_${_currentUser.balance.total}'),
              user: _currentUser,
            ),
            Container(child: CardsScreen(user: _currentUser)),
            Container(child: SettingsScreen(user: _currentUser, onLogout: _logout)),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: ResponsiveUtils.spacing(8),
                offset: Offset(0, -ResponsiveUtils.spacing(2)),
              ),
            ],
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            backgroundColor: Theme.of(context).cardColor.withOpacity(0.95),
            selectedItemColor: const Color(0xFF2563EB),
            unselectedItemColor: const Color(0xFF64748B),
            selectedLabelStyle: TextStyle(
              fontWeight: FontWeight.w600, 
              fontSize: ResponsiveUtils.fontSize(12)
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: ResponsiveUtils.fontSize(12)
            ),
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home, size: ResponsiveUtils.getIconSize(24)), 
                label: 'Home'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.swap_horiz, size: ResponsiveUtils.getIconSize(24)), 
                label: 'Transfer'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance, size: ResponsiveUtils.getIconSize(24)), 
                label: 'Accounts'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history, size: ResponsiveUtils.getIconSize(24)), 
                label: 'History'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.credit_card, size: ResponsiveUtils.getIconSize(24)), 
                label: 'Cards'
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings, size: ResponsiveUtils.getIconSize(24)), 
                label: 'Settings'
              ),
            ],
          ),
        ),
      ),
    );
  }


}