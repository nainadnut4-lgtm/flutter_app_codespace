import 'package:flutter/material.dart';
import 'emp_login.dart';
//flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter QR Login',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginScanPage(), // 👈 ใช้หน้า Login ใหม่
    );
  }
}
