import './pages/login_page.dart';
import 'package:flutter/material.dart';
import 'pages/contact_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // 👈 tắt dòng chữ "DEBUG"
      title: 'Danh bạ App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
     routes: {
        '/': (context) => const LoginPage(),
        '/contacts': (context) => ContactsPage(),
      },
      
    );
  }
}
