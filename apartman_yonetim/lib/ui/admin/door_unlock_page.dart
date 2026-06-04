import 'package:flutter/material.dart';

class DoorUnlockPage extends StatelessWidget {
  const DoorUnlockPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Otomatik Kapı Sistemi"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Havalı bir kapı/kilit ikonu
            const Icon(Icons.sensor_door, size: 120, color: Colors.blueGrey),
            const SizedBox(height: 30),
            
            const Text(
              "Bina Ana Giriş Kapısı",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 10),
            
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Kapıyı açmak için aşağıdaki butona dokunun.\n(API entegrasyonu bekleniyor)",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
            const SizedBox(height: 60),

            // KOCAMAN, ŞIK BİR KAPI AÇMA BUTONU
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green, // Güven veren yeşil renk
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(40), // Butonu devasa ve yuvarlak yapar
                shape: const CircleBorder(),
                elevation: 10, // Gölgelik efekti
              ),
              onPressed: () {
                // İLERİDE BURAYA API.GET VEYA API.POST KODUMUZ GELECEK
                
                // Şimdilik ekranda başarılı simülasyon mesajı gösteriyoruz
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 10),
                        Text("Kapı açma komutu gönderildi! (Simülasyon)"),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Icon(Icons.lock_open, size: 60),
            ),
          ],
        ),
      ),
    );
  }
}