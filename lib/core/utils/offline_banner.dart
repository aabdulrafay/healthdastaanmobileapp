import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Notifier managing connectivity/offline state.
class OfflineNotifier extends Notifier<bool> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  bool build() {
    _initConnectivity();
    ref.onDispose(() => _subscription?.cancel());
    return false;
  }

  void _initConnectivity() {
    try {
      final connectivity = Connectivity();
      unawaited(
        connectivity.checkConnectivity().then(_applyResults).catchError((_) {}),
      );
      _subscription = connectivity.onConnectivityChanged.listen(
        _applyResults,
        onError: (_) {},
      );
    } on Object {
      // Safe fallback in headless unit/widget test environments without platform channels.
    }
  }

  void _applyResults(List<ConnectivityResult> results) {
    final offline =
        results.isNotEmpty && results.every((r) => r == ConnectivityResult.none);
    if (state != offline) {
      state = offline;
    }
  }

  bool get isOffline => state;
  set isOffline(bool value) {
    state = value;
  }
}

/// Provider indicating whether the app is currently in offline mode.
final isOfflineProvider = NotifierProvider<OfflineNotifier, bool>(OfflineNotifier.new);

/// Placeholder offline banner widget that informs the patient when network connectivity is lost.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOffline = ref.watch(isOfflineProvider);

    return Column(
      children: [
        if (isOffline)
          Material(
            color: const Color(0xFFF9A825),
            child: SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      size: 18,
                      color: Colors.black87,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        context.l10n.offlineBannerMessage,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(child: child),
      ],
    );
  }
}
