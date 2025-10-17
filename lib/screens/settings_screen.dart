import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/theme_service.dart';
import '../utils/responsive_utils.dart';

class SettingsScreen extends StatelessWidget {
  final User user;
  final VoidCallback onLogout;
  
  const SettingsScreen({super.key, required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    ResponsiveUtils.init(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(fontSize: ResponsiveUtils.fontSize(20)),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: ResponsiveUtils.getSafePadding(),
        child: Column(
          children: [
            // User Profile Section
            Container(
              padding: EdgeInsets.all(ResponsiveUtils.spacing(16)),
              margin: EdgeInsets.only(bottom: ResponsiveUtils.spacing(16)),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: ResponsiveUtils.spacing(8),
                    offset: Offset(0, ResponsiveUtils.spacing(2)),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: ResponsiveUtils.spacing(30),
                    backgroundColor: Theme.of(context).primaryColor,
                    child: Text(
                      user.name.split(' ').map((n) => n[0]).take(2).join(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: ResponsiveUtils.fontSize(18),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.spacing(16)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontSize: ResponsiveUtils.fontSize(18),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: ResponsiveUtils.spacing(4)),
                        Text(
                          user.email,
                          style: TextStyle(
                            fontSize: ResponsiveUtils.fontSize(14),
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          user.accountType,
                          style: TextStyle(
                            fontSize: ResponsiveUtils.fontSize(12),
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Settings Options
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: ResponsiveUtils.spacing(8),
                    offset: Offset(0, ResponsiveUtils.spacing(2)),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Theme Toggle
                  Consumer<ThemeService>(
                    builder: (context, themeService, child) {
                      return ListTile(
                        leading: Icon(
                          themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          size: ResponsiveUtils.getIconSize(24),
                        ),
                        title: Text(
                          'Dark Mode',
                          style: TextStyle(fontSize: ResponsiveUtils.fontSize(16)),
                        ),
                        trailing: Switch(
                          value: themeService.isDarkMode,
                          onChanged: (value) => themeService.toggleTheme(),
                          activeColor: Theme.of(context).primaryColor,
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  
                  // Security Settings
                  ListTile(
                    leading: Icon(
                      Icons.security,
                      size: ResponsiveUtils.getIconSize(24),
                    ),
                    title: Text(
                      'Security Settings',
                      style: TextStyle(fontSize: ResponsiveUtils.fontSize(16)),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: ResponsiveUtils.getIconSize(16),
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Security settings coming soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  
                  // Notifications
                  ListTile(
                    leading: Icon(
                      Icons.notifications,
                      size: ResponsiveUtils.getIconSize(24),
                    ),
                    title: Text(
                      'Notifications',
                      style: TextStyle(fontSize: ResponsiveUtils.fontSize(16)),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: ResponsiveUtils.getIconSize(16),
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notification settings coming soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  
                  // Help & Support
                  ListTile(
                    leading: Icon(
                      Icons.help,
                      size: ResponsiveUtils.getIconSize(24),
                    ),
                    title: Text(
                      'Help & Support',
                      style: TextStyle(fontSize: ResponsiveUtils.fontSize(16)),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: ResponsiveUtils.getIconSize(16),
                    ),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Help & Support coming soon'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.spacing(24)),
            
            // Logout Button
            Container(
              width: double.infinity,
              height: ResponsiveUtils.getContainerHeight(50),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(12)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.2),
                    blurRadius: ResponsiveUtils.spacing(8),
                    offset: Offset(0, ResponsiveUtils.spacing(2)),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => _showLogoutDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ResponsiveUtils.spacing(12)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout,
                      size: ResponsiveUtils.getIconSize(20),
                    ),
                    SizedBox(width: ResponsiveUtils.spacing(8)),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: ResponsiveUtils.fontSize(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onLogout();
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}