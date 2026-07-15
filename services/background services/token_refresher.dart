// lib/services/token_refresher.dart
import 'dart:async';
import 'package:flutter/widgets.dart';

import '../../constants.dart';
import '../api_services.dart';

class TokenRefresher with WidgetsBindingObserver {
  Timer? _timer;
  bool _busy = false;
  bool _paused = false;

  void start({Duration every = const Duration(minutes: 25)}) {
    stop();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(every, (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
    _busy = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _paused = true;
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed && _paused) {
      _paused = false;
      _tick();
    }
  }

  Future<void> _tick() async {
    if (_busy) return;
    _busy = true;
    try {
      token = await getApiAuthKey();
    } catch (_) {
      // ignore; next tick will retry
    } finally {
      _busy = false;
    }
  }
}
