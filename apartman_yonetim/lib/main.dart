import 'package:flutter/material.dart';
import 'ui/auth/login_page.dart'; // Birazdan bu dosyayı oluşturacağız

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Apartman Yönetimi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const LoginPage(), // Uygulama ilk açıldığında Login sayfasına gidecek
    );
  }
}