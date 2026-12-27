import 'package:material_ui/material_ui.dart';
import 'package:aidbinder/main.dart'; // Reads `isDirect`
import 'package:aidbinder/Core/Backened/services.dart';
import 'package:ota_update/ota_update.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});

  bool _navigated = false;
  bool _waitingForAndroid = false;
  AppLifecycleListener? _listener;

  late final Stream<OtaEvent> _updateStream = OTa()
      .updateService()
      .asBroadcastStream();

  // 1. Single helper to navigate to Home safely once
  void _goHome(BuildContext context, {int seconds = 2}) {
    if (_navigated) return;
    _navigated = true;
    _listener?.dispose();

    Future.delayed(Duration(seconds: seconds), () {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => homeScreen()),
        );
      }
    });
  }

  // 2. Clean helper that decides what text to show & whether to wait or go Home
  (String text, double? progress) _handleOtaEvent(
    BuildContext context,
    OtaEvent event,
  ) {
    if (event.status == OtaStatus.DOWNLOADING) {
      final pct = double.tryParse(event.value ?? '');
      return ("Downloading... ${event.value}%", pct != null ? pct / 100 : null);
    }

    // Freeze splash screen while Android's permission screen or installer is open
    if (event.status == OtaStatus.INSTALLING ||
        event.status == OtaStatus.PERMISSION_NOT_GRANTED_ERROR) {
      _waitingForAndroid = true;
      return ("Installing update...", null);
    }

    // Everything else (Up to date, Offline, Canceled, Error) -> Go to Home
    _goHome(context);
    return (event.value ?? "Ready", null);
  }

  @override
  Widget build(BuildContext context) {
    // If NOT a direct APK (e.g., F-Droid / Play Store), skip OTA completely
    if (!isDirect) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _goHome(context, seconds: 1);
      });
    } else {
      // Resume & go Home only if user cancels/returns from Android permission/installer
      _listener ??= AppLifecycleListener(
        onResume: () {
          if (_waitingForAndroid && context.mounted) {
            _waitingForAndroid = false;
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
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFA7F3D0),
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFF059669),
                  size: 38,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Welcome Khianna",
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
                "Fast • Lightweight • Open Source",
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
                      _goHome(context);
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
    return Container(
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
    );
  }
}
