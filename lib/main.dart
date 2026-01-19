import 'package:flutter/material.dart';
import 'app.dart';
import 'core/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize custom auth service
  await AuthService.instance.init();

  runApp(const VaraNibenApp());
}
