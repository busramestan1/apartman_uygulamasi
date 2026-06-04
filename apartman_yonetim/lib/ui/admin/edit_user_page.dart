import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditUserPage extends StatefulWidget {
  final Map<String, dynamic> kullanici; 

  const EditUserPage({super.key, required this.kullanici});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  late TextEditingController _adSoyadController;
  late TextEditingController _daireNoController; // YENİ: Daire no kutucuğu için kontrolcü
  late TextEditingController _blokController;
  late TextEditingController _sifreController;

  late bool _isKiraci;
  late String _secilenRol;
  late String _eskiDaireNo; // YENİ: API'ye kimi güncelleyeceğimizi söylemek için eski numarayı saklıyoruz

  @override
  void initState() {
    super.initState();
    _adSoyadController = TextEditingController(text: widget.kullanici['adSoyad']);
    _daireNoController = TextEditingController(text: widget.kullanici['daireNo']); // Kutuyu eski numarayla doldur
    _blokController = TextEditingController(text: widget.kullanici['blok']);
    _sifreController = TextEditingController(); 
    
    _isKiraci = widget.kullanici['kiraciMi'] ?? false;
    _secilenRol = widget.kullanici['rol'] ?? 'User';
    _eskiDaireNo = widget.kullanici['daireNo']; // Eski numarayı hafızaya al
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Düzenle: $_eskiDaireNo"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.manage_accounts, size: 60, color: Colors.blueGrey),
            const SizedBox(height: 20),

            TextField(
              controller: _adSoyadController,
              decoration: const InputDecoration(labelText: "Ad Soyad", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 12),

            // YENİ EKLENEN DAİRE NO KUTUCUĞU
            TextField(
              controller: _daireNoController,
              decoration: const InputDecoration(labelText: "Daire No (Örn: A-3)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.home)),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _blokController,
              decoration: const InputDecoration(labelText: "Blok (Örn: A)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.domain)),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _sifreController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Yeni Şifre (Değişmeyecekse boş bırakın)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock)),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 12.0, top: 8.0),
                    child: Text("Kişinin Durumu", style: TextStyle(color: Colors.blueGrey, fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text("Ev Sahibi", style: TextStyle(fontSize: 14)),
                          value: false,
                          groupValue: _isKiraci,
                          activeColor: Colors.blueGrey,
                          onChanged: (bool? value) => setState(() => _isKiraci = value!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text("Kiracı", style: TextStyle(fontSize: 14)),
                          value: true,
                          groupValue: _isKiraci,
                          activeColor: Colors.blueGrey,
                          onChanged: (bool? value) => setState(() => _isKiraci = value!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _secilenRol,
              decoration: const InputDecoration(labelText: "Sistem Rolü", border: OutlineInputBorder(), prefixIcon: Icon(Icons.admin_panel_settings)),
              items: ['User', 'Admin'].map((String rol) {
                return DropdownMenuItem<String>(
                  value: rol,
                  child: Text(rol == 'User' ? 'Normal Kullanıcı (Sakin)' : 'Yönetici (Admin)'),
                );
              }).toList(),
              onChanged: (String? yeniDeger) => setState(() => _secilenRol = yeniDeger!),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  // Verileri toparlıyoruz, yeni Daire No'yu da ekliyoruz
                  Map<String, dynamic> guncelVeri = {
                    "DaireNo": _daireNoController.text.trim().toUpperCase(), // YENİ
                    "AdSoyad": _adSoyadController.text.trim(),
                    "Blok": _blokController.text.trim().toUpperCase(),
                    "KiraciMi": _isKiraci,
                    "Rol": _secilenRol,
                    "Sifre": _sifreController.text.trim()
                  };

                  if (guncelVeri["AdSoyad"].isEmpty || guncelVeri["DaireNo"].isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ad Soyad ve Daire No boş bırakılamaz!")));
                    return;
                  }

                  // Kuryeye güncelleme emrini veriyoruz (_eskiDaireNo ile API'deki adresi bulacak, guncelVeri'deki yeni no ile değiştirecek)
                  bool basarili = await ApiService.kullaniciGuncelle(_eskiDaireNo, guncelVeri);

                  if (basarili) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kullanıcı başarıyla güncellendi!")));
                    Navigator.pop(context, true); 
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Güncelleme başarısız! Daire numarası zaten kayıtlı olabilir.")));
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey, 
                  foregroundColor: Colors.white, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text("Güncelle", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}