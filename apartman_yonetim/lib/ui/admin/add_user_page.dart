import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final TextEditingController _adSoyadController = TextEditingController();
  final TextEditingController _daireNoController = TextEditingController();
  final TextEditingController _blokController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();

  bool _isKiraci = false; // false = Ev Sahibi, true = Kiracı
  String _secilenRol = 'User';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yeni Komşu Ekle"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.person_add, size: 60, color: Colors.blueGrey),
            const SizedBox(height: 20),

            TextField(
              controller: _adSoyadController,
              decoration: const InputDecoration(
                labelText: "Ad Soyad",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _daireNoController,
              decoration: const InputDecoration(
                labelText: "Daire No (Örn: A-3)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.home),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _blokController,
              decoration: const InputDecoration(
                labelText: "Blok (Örn: A)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.domain),
              ),
            ),
            const SizedBox(height: 12),

            // Şifre Alanı Güncellendi
            TextField(
              controller: _sifreController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Şifre",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 16),

            // Radio Button ile Ev Sahibi / Kiracı Seçimi
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 12.0, top: 8.0),
                    child: Text(
                      "Kişinin Durumu",
                      style: TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text(
                            "Ev Sahibi",
                            style: TextStyle(fontSize: 14),
                          ),
                          value: false,
                          groupValue: _isKiraci,
                          contentPadding: EdgeInsets.zero,
                          activeColor: Colors.blueGrey,
                          onChanged: (bool? value) {
                            setState(() {
                              _isKiraci = value!;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text(
                            "Kiracı",
                            style: TextStyle(fontSize: 14),
                          ),
                          value: true,
                          groupValue: _isKiraci,
                          contentPadding: EdgeInsets.zero,
                          activeColor: Colors.blueGrey,
                          onChanged: (bool? value) {
                            setState(() {
                              _isKiraci = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Rol Seçimi
            DropdownButtonFormField<String>(
              value: _secilenRol,
              decoration: const InputDecoration(
                labelText: "Sistem Rolü",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.admin_panel_settings),
              ),
              items: ['User', 'Admin'].map((String rol) {
                return DropdownMenuItem<String>(
                  value: rol,
                  child: Text(
                    rol == 'User'
                        ? 'Normal Kullanıcı (Sakin)'
                        : 'Yönetici (Admin)',
                  ),
                );
              }).toList(),
              onChanged: (String? yeniDeger) {
                setState(() {
                  _secilenRol = yeniDeger!;
                });
              },
            ),
            const SizedBox(height: 24),

            // Kaydet Butonu
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  Map<String, dynamic> yeniKullanici = {
                    "DaireNo": _daireNoController.text.trim().toUpperCase(),
                    "Sifre": _sifreController.text.trim(),
                    "AdSoyad": _adSoyadController.text.trim(),
                    "Blok": _blokController.text.trim().toUpperCase(),
                    "KiraciMi": _isKiraci,
                    "Rol": _secilenRol,
                  };

                  if (yeniKullanici["DaireNo"].isEmpty ||
                      yeniKullanici["Sifre"].isEmpty ||
                      yeniKullanici["AdSoyad"].isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Lütfen zorunlu alanları doldurun!"),
                      ),
                    );
                    return;
                  }

                  bool basarili = await ApiService.kullaniciEkle(yeniKullanici);

                  if (basarili) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Komşu başarıyla eklendi!")),
                    );
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Hata! Daire numarası zaten kayıtlı olabilir.",
                        ),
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
                child: const Text("Kaydet", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
