import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_user_page.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late Future<List<dynamic>?> _kullanicilarFuture;
  
  // YENİ: Arama çubuğuna yazılan metni tutacağımız değişken
  String _aramaKelimesi = ""; 

  @override
  void initState() {
    super.initState();
    _listeyiYenile();
  }

  void _listeyiYenile() {
    setState(() {
      _kullanicilarFuture = ApiService.kullanicilariGetir();
    });
  }

  void _silmeOnayiGoster(String daireNo, String adSoyad) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Kullanıcıyı Sil", style: TextStyle(color: Colors.red)),
          content: Text("$adSoyad ($daireNo) isimli komşuyu silmek istediğinize emin misiniz?\n\nBu işlem geri alınamaz!"),
          actions: [
            TextButton(
              child: const Text("İptal", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text("Evet, Sil"),
              onPressed: () async {
                Navigator.of(context).pop();
                bool basarili = await ApiService.kullaniciSil(daireNo);
                if (basarili) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kullanıcı başarıyla silindi!")));
                  _listeyiYenile();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Silme işlemi başarısız oldu.")));
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Komşu Listesi"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: Column( // Sayfayı alt alta dizebilmek için Column ekledik
        children: [
          // YENİ: ARAMA ÇUBUĞU (SEARCH BAR)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "İsim, Soyisim veya Daire No ile ara...",
                prefixIcon: const Icon(Icons.search, color: Colors.blueGrey),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (deger) {
                // Yazı değiştikçe arama kelimesini güncelle ve ekranı yenile
                setState(() {
                  _aramaKelimesi = deger.toLowerCase();
                });
              },
            ),
          ),

          // LİSTE KISMI
          Expanded( // Kalan tüm boşluğu liste kaplasın diye Expanded kullandık
            child: FutureBuilder<List<dynamic>?>(
              future: _kullanicilarFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.blueGrey));
                } else if (snapshot.hasError || snapshot.data == null) {
                  return const Center(child: Text("Veriler yüklenirken bir hata oluştu."));
                } else if (snapshot.data!.isEmpty) {
                  return const Center(child: Text("Henüz kayıtlı komşu bulunmuyor.", style: TextStyle(fontSize: 16)));
                }

                var kullanicilar = snapshot.data!;

                // YENİ: Gelen listeyi arama kelimesine göre filtreleme işlemi
                var filtrelenmisListe = kullanicilar.where((kisi) {
                  var adSoyad = (kisi['adSoyad'] ?? "").toString().toLowerCase();
                  var daireNo = (kisi['daireNo'] ?? "").toString().toLowerCase();
                  
                  // Eğer isimde veya daire numarasında aradığımız kelime geçiyorsa listeye dahil et
                  return adSoyad.contains(_aramaKelimesi) || daireNo.contains(_aramaKelimesi);
                }).toList();

                // Eğer arama sonucu boş dönerse uyarı ver
                if (filtrelenmisListe.isEmpty) {
                  return const Center(child: Text("Aradığınız kritere uygun komşu bulunamadı.", style: TextStyle(fontSize: 16, color: Colors.grey)));
                }

                // Ekrana filtrelenmiş listeyi basıyoruz
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtrelenmisListe.length,
                  itemBuilder: (context, index) {
                    var kisi = filtrelenmisListe[index];
                    bool kiraciMi = kisi['kiraciMi'] ?? false;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueGrey,
                          radius: 25,
                          child: Text(
                            kisi['daireNo'] ?? "?", 
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                          ),
                        ),
                        title: Text(kisi['adSoyad'] ?? "İsimsiz", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Text("Blok: ${kisi['blok']}  •  ${kiraciMi ? 'Kiracı' : 'Ev Sahibi'}\nRol: ${kisi['rol'] == 'Admin' ? 'Yönetici' : 'Sakin'}"),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () async {
                                bool? guncellendiMi = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditUserPage(kullanici: kisi),
                                  ),
                                );
                                if (guncellendiMi == true) {
                                  _listeyiYenile();
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                _silmeOnayiGoster(kisi['daireNo'], kisi['adSoyad']);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}