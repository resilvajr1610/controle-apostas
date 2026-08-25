import 'package:apostas/app/app.dart';
import 'package:apostas/core/database/local_database.dart';
import 'package:flutter/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabase.instance.open();
  runApp(const ApostasApp());
}
