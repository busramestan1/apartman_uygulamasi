import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../admin/admin_home_page.dart';
import '../user/user_home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Kullanıcının yazdığı verileri tutacak kontrolcüler
  final TextEditingController _daireNoController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Üstteki ikon ve başlık
              const Icon(Icons.apartment, size: 80, color: Colors.blueGrey),
              const SizedBox(height: 20),
              const Text(
                "Apartman Yönetim",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 40),

              // Daire No Alanı
              TextField(
                controller: _daireNoController,
                decoration: InputDecoration(
                  labelText:
                      "Daire No (Örn: A-2)", // Kullanıcının daire numarası ile giriş yapması
                  prefixIcon: const Icon(Icons.home),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Şifre Alanı
              TextField(
                controller: _sifreController,
                obscureText: true, // Şifreyi gizler (Yıldızlar)
                decoration: InputDecoration(
                  labelText: "Şifre", // Kullanıcıya ait giriş şifresi
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Giriş Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    // 1. TRIM ile kazara bırakılan boşlukları siliyoruz
                    // 2. TOUPPERCASE ile harfleri standart olarak büyütüyoruz (örn: a-2 -> A-2)
                    String daire = _daireNoController.text.trim().toUpperCase();
                    String sifre = _sifreController.text.trim();

                    if (daire.isEmpty || sifre.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Lütfen Daire No ve Şifre giriniz!"),
                        ),
                      );
                      return;
                    }

                    // API'ye temizlenmiş verilerle giriş isteği atıyoruz
                    var kullaniciBilgisi = await ApiService.login(daire, sifre);

                    if (kullaniciBilgisi != null) {
                      // Giriş başarılı! Yönlendirme yapıyoruz.
                      String rol = kullaniciBilgisi['rol']; // Admin mi User mı?

                      if (rol == 'Admin') {
                        // Admin sayfasına gönder ve geri dönüşü (back butonu) kapat
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                AdminHomePage(kullanici: kullaniciBilgisi),
                          ),
                        );
                      } else {
                        // Normal kullanıcı sayfasına gönder ve geri dönüşü kapat
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                UserHomePage(kullanici: kullaniciBilgisi),
                          ),
                        );
                      }
                    } else {
                      // Giriş başarısız!
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Daire No veya Şifre hatalı!"),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Giriş Yap",
                    style: TextStyle(fontSize: 18),
                  ), // Sisteme giriş yapmak için kullanılan buton
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
