import 'package:aidbinder/Backened/database.dart';
import 'package:aidbinder/SplashScreenOTA.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const bool isDirect = bool.fromEnvironment(
  'ENABLE_SELF_UPDATE',
  defaultValue: false,
);
Object? bootError;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  try {
    await Vault.openVault();
  } catch (error) {
    bootError = error;
  }
  runApp(
    MaterialApp(
      home: bootError != null
          ? const Scaffold(body: Center(child: Text('Unable to open storage')))
          : SplashScreen(),
    ),
  );
}
