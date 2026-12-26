import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/authentication/presentation/auth_providers.dart';
import 'account_cloud.dart';

/// Tells the database that the signed-in user has the app open: at once, then
/// every four minutes while it is on screen. The dashboard counts someone as
/// online for five minutes after the last report.
class PresenceBeat extends ConsumerStatefulWidget {
  const PresenceBeat({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PresenceBeat> createState() => _PresenceBeatState();
}

class _PresenceBeatState extends ConsumerState<PresenceBeat> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onShow: _start, onHide: _stop);
  }

  void _start() {
    _stop();
    if (_uid == null) return;
    _beat();
    _timer = Timer.periodic(const Duration(minutes: 4), (_) => _beat());
  }

  void _stop() => _timer?.cancel();

  Future<void> _beat() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await ref.read(accountCloudProvider)?.seen(uid);
    } catch (error) {
      // Only a count: never bother the user about it.
      debugPrint('Presence not saved: $error');
    }
  }

  @override
  void dispose() {
    _stop();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider.select((s) => s.value?.id));
    if (uid != _uid) {
      _uid = uid;
      _start();
    }
    return widget.child;
  }
}
