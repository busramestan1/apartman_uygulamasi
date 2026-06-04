import 'package:flutter/material.dart';
//Sayfalar
import '../../services/api_service.dart';
import 'add_user_page.dart';
import 'user_list_page.dart';
import 'add_aidat_page.dart';
import 'aidat_list_page.dart';
import 'add_duyuru_page.dart';
import 'duyuru_list_page.dart';
import 'add_bina_fatura_page.dart';
import 'bina_fatura_list_page.dart';
import 'add_kullanici_fatura_page.dart';
import 'kullanici_fatura_list_page.dart';
import 'camera_view_page.dart';
import 'door_unlock_page.dart';
import 'yonetici_bilgi_page.dart';
import '../user/user_home_page.dart';

class AdminHomePage extends StatelessWidget {
  final Map<String, dynamic> kullanici;

  const AdminHomePage({super.key, required this.kullanici});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Yönetici Paneli"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        // YENİ: SAĞ ÜST KÖŞEYE KAMERA BUTONU EKLİYORUZ
        actions: [
          // YENİ EKLENEN: SAKİN ARAYÜZÜNE GEÇİŞ BUTONU
          IconButton(
            icon: const Icon(
              Icons.smartphone,
              color: Colors.lightBlueAccent,
              size: 28,
            ),
            tooltip: "Sakin Arayüzüne Geç",
            onPressed: () async {
              // 1. Kurye (Flutter) yöneticinin gerçek bilgilerini veritabanından çekmeye gider
              var gercekYoneticiBilgisi =
                  await ApiService.yoneticiSakinBilgisiGetir();

              if (gercekYoneticiBilgisi != null) {
                // 2. Bilgiler geldiyse, gerçek "Yaka Kartı" (Map) ile Kullanıcı arayüzüne giriş yapılır!
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        UserHomePage(kullanici: gercekYoneticiBilgisi),
                  ),
                );
              } else {
                // 3. Veritabanında bir sorun olursa uygulamayı çökertmek yerine uyarı verir
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      "Yönetici bilgileri çekilemedi! (Kullanıcılar tablosunu kontrol et)",
                    ),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.camera_outdoor,
              color: Colors.redAccent,
              size: 35,
            ),
            tooltip: "Güvenlik Kameraları",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CameraViewPage()),
              );
            },
          ),
          const SizedBox(width: 8), // Kenardan biraz boşluk
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Karşılama Mesajı
            Text(
              "Hoşgeldin, ${kullanici['adSoyad']}",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 20),

            // Menü Butonları (Grid Sistemi)
            Expanded(
              child: GridView.count(
                crossAxisCount: 2, // Yan yana 2 kutu olacak
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  // 1. Yeni Komşu Ekle Butonu
                  _buildMenuButton(
                    context,
                    icon: Icons.person_add,
                    title: "Komşu Ekle",
                    onTap: () {
                      // Tıklanınca AddUserPage sayfasına git
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddUserPage(),
                        ),
                      );
                    },
                  ),

                  // 2. YENİ EKLEDİĞİMİZ KOMŞU LİSTESİ BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons.people_alt,
                    title: "Komşu Listesi",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserListPage(),
                        ),
                      );
                    },
                  ),

                  // 3. YENİ AİDAT EKLEME BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons.attach_money,
                    title: "Aidat Ekle",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddAidatPage(),
                        ),
                      );
                    },
                  ),

                  // 4. AİDAT LİSTESİ BUTONU (YENİ EKLENEN)
                  _buildMenuButton(
                    context,
                    icon: Icons.receipt_long,
                    title: "Aidat Listesi",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AidatListPage(),
                        ),
                      );
                    },
                  ),

                  // 5. YENİ DUYURU YAYINLA BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons.campaign,
                    title: "Duyuru Yayınla",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddDuyuruPage(),
                        ),
                      );
                    },
                  ),

                  // 4. DUYURU LİSTESİ BUTONU (YENİ EKLENEN)
                  _buildMenuButton(
                    context,
                    icon: Icons.notifications,
                    title: "Duyuru Listesi",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DuyuruListPage(),
                        ),
                      );
                    },
                  ),

                  // 6. BİNA FATURASI EKLE BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons.receipt_long,
                    title: "Fatura Ekle",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddBinaFaturaPage(),
                        ),
                      );
                    },
                  ),

                  // 7. BİNA FATURALARI LİSTESİ BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons.list_alt,
                    title: "Fatura Listesi",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BinaFaturaListPage(),
                        ),
                      );
                    },
                  ),
                  // 8. DAİREYE ÖZEL FATURA KES BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons
                        .request_quote, // Fatura/Talep ikonu çok şık duracaktır
                    title: "Özel Fatura Kes",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddKullaniciFaturaPage(),
                        ),
                      );
                    },
                  ),
                  // 9. DAİRE FATURALARI LİSTESİ BUTONU
                  _buildMenuButton(
                    context,
                    icon: Icons.assignment, // Liste/rapor ikonu
                    title: "Özel Faturalar",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const KullaniciFaturaListPage(),
                        ),
                      );
                    },
                  ),
                  // 10 api ile kapı açma olayı
                  _buildMenuButton(
                    context,
                    icon: Icons.lock_open,
                    title: "Kapıyı Aç",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DoorUnlockPage(),
                        ),
                      );
                    },
                  ),
                  // 11  Sakinlerin göreceği IBAN ve iletişim bilgileri
                  _buildMenuButton(
                    context,
                    icon: Icons.contact_mail,
                    title: "Yönetici Bilgileri",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const YoneticiBilgiPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Şık butonlarımızı çizen yardımcı tasarım fonksiyonumuz
  Widget _buildMenuButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.blueGrey),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
