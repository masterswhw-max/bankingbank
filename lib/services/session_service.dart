import 'dart:async';
import 'package:flutter/material.dart';
import 'database_service.dart';

class SessionService {
  static Timer? _sessionTimer;
  static const int _sessionTimeoutMinutes = 5; // NFR 13: Auto logout after 5 minutes
  static VoidCallback? _onSessionExpired;
  
  static void startSession({required VoidCallback onSessionExpired}) {
    _onSessionExpired = onSessionExpired;
    _resetSessionTimer();
  }
  
  static void _resetSessionTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer(
      const Duration(minutes: _sessionTimeoutMinutes),
      _handleSessionTimeout,
    );
  }
  
  static void _handleSessionTimeout() async {
    await DatabaseService.logout();
    _onSessionExpired?.call();
  }
  
  static void updateActivity() {
    if (_sessionTimer != null && _sessionTimer!.isActive) {
      _resetSessionTimer();
    }
  }
  
  static void endSession() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
    _onSessionExpired = null;
  }
  
  static bool get isSessionActive => _sessionTimer != null && _sessionTimer!.isActive;
}

class SessionWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onSessionExpired;
  
  const SessionWrapper({
    super.key,
    required this.child,
    required this.onSessionExpired,
  });
  
  @override
  State<SessionWrapper> createState() => _SessionWrapperState();
}

class _SessionWrapperState extends State<SessionWrapper> {
  @override
  void initState() {
    super.initState();
    SessionService.startSession(onSessionExpired: widget.onSessionExpired);
  }
  
  @override
  void dispose() {
    SessionService.endSession();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: SessionService.updateActivity,
      onPanDown: (_) => SessionService.updateActivity(),
      onScaleStart: (_) => SessionService.updateActivity(),
      child: widget.child,
    );
  }
}