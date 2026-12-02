// lib/services/connectivity_service.dart
// ✅ ترقية كشف الإنترنت الحقيقي (internet_connection_checker_plus) + AppLifecycleListener لتوفير البطارية
import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

class ConnectivityService with ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  bool _isOnline = true;
  bool _monitoring = false;
  InternetConnection? _checker;
  StreamSubscription<InternetStatus>? _statusSub;
  AppLifecycleListener? _lifecycleListener;

  bool get isOnline => _isOnline;

  void startMonitoring() {
    if (_monitoring) return;
    _monitoring = true;

    _checker ??= InternetConnection.createInstance(
      checkInterval: const Duration(seconds: 15),
    );

    _attachListener();

    _lifecycleListener ??= AppLifecycleListener(
      onResume: () {
        if (_monitoring) {
          _attachListener();
          checkNow();
        }
      },
      onPause: _detachListener,
      onHide: _detachListener,
    );

    checkNow();
  }

  void _attachListener() {
    _statusSub?.cancel();
    final checker = _checker;
    if (checker == null) return;
    _statusSub = checker.onStatusChange.listen(
      (InternetStatus status) {
        final online = status == InternetStatus.connected;
        if (online != _isOnline) {
          _isOnline = online;
          notifyListeners();
        }
      },
      onError: (_) {},
    );
  }

  void _detachListener() {
    _statusSub?.cancel();
    _statusSub = null;
  }

  Future<bool> checkNow() async {
    try {
      final checker = _checker ?? InternetConnection.createInstance();
      final online = await checker.hasInternetAccess
          .timeout(const Duration(seconds: 5), onTimeout: () => _isOnline);
      if (online != _isOnline) {
        _isOnline = online;
        notifyListeners();
      }
      return online;
    } catch (_) {
      return _isOnline;
    }
  }

  void stopMonitoring() {
    _monitoring = false;
    _detachListener();
  }

  @override
  void dispose() {
    stopMonitoring();
    _lifecycleListener?.dispose();
    _lifecycleListener = null;
    super.dispose();
  }
}
