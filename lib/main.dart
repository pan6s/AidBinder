import 'package:aidbinder/Core/Backened/database.dart';
import 'package:aidbinder/Core/UI/Test.dart';
import 'package:material_ui/material_ui.dart';

const bool isDirect = bool.fromEnvironment(
  'ENABLE_SELF_UPDATE',
  defaultValue: false,
);
Object? bootError;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Vault.openVault();
  } catch (error) {
    bootError = error;
  }
  runApp(MaterialApp(home: splashScreen()));
}
