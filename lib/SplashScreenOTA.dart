import 'package:material_ui/material_ui.dart';
import 'package:aidbinder/main.dart'; // Reads `isDirect`
import 'package:aidbinder/Backened/services.dart';
import 'package:ota_update/ota_update.dart';

import 'homeScreen.dart';

class _OtaSplashState {
  bool navigated = false;
  bool waitingForAndroid = false;
  AppLifecycleListener? listener;
}

class SplashScreenOTA extends StatelessWidget {
  SplashScreenOTA({super.key});

  final _OtaSplashState _state = _OtaSplashState();

  late final Stream<OtaEvent> _updateStream = OTa()
      .updateService()
      .asBroadcastStream();

  void _goHome(BuildContext context, {int seconds = 1}) {
    if (_state.navigated) return;
    _state.navigated = true;
    _state.listener?.dispose();

    Future.delayed(Duration(seconds: seconds), () {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Homescreen()),
        );
      }
    });
  }

  (String text, double? progress) _handleOtaEvent(
    BuildContext context,
    OtaEvent event,
  ) {
    if (event.status == OtaStatus.DOWNLOADING) {
      final pct = double.tryParse(event.value ?? '');
      return ("Downloading... ${event.value}%", pct != null ? pct / 100 : null);
    }

    if (event.status == OtaStatus.INSTALLING) {
      _state.waitingForAndroid = true;
      return ("Installing update...", null);
    }

    if (event.status == OtaStatus.PERMISSION_NOT_GRANTED_ERROR) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _goHome(context);
      });
      return ("Permission denied", null);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _goHome(context);
    });
    return (event.value ?? "Ready", null);
  }

  @override
  Widget build(BuildContext context) {
    if (!isDirect) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _goHome(context, seconds: 1);
      });
    } else {
      _state.listener ??= AppLifecycleListener(
        onResume: () {
          if (_state.waitingForAndroid && context.mounted) {
            _state.waitingForAndroid = false;
            _goHome(context, seconds: 1);
          }
        },
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(flex: 3),
              SizedBox(
                width: 150,
                height: 150,
                child: Image.asset(
                  "assets/images/Icon.png",
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "AidBinder",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Free • Open Source",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(flex: 3),
              if (isDirect)
                StreamBuilder<OtaEvent>(
                  stream: _updateStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _goHome(context);
                      });
                      return _statusCard("Ready", null);
                    }
                    if (!snapshot.hasData) {
                      return _statusCard("Checking for updates...", null);
                    }

                    final (text, progress) = _handleOtaEvent(
                      context,
                      snapshot.data!,
                    );
                    return _statusCard(text, progress);
                  },
                )
              else
                _statusCard("Starting...", null),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusCard(String text, double? progress) {
    return SafeArea(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    value: progress,
                    color: const Color(0xFF059669),
                    backgroundColor: const Color(0xFFE2E8F0),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF334155),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (progress != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: const Color(0xFF059669),
                  backgroundColor: const Color(0xFFE2E8F0),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
