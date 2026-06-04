import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_duyuru_page.dart';

class DuyuruListPage extends StatefulWidget {
  const DuyuruListPage({super.key});

  @override
  State<DuyuruListPage> createState() => _DuyuruListPageState();
}

class _DuyuruListPageState extends State<DuyuruListPage> {
  late Future<List<dynamic>?> _duyurularFuture;

  @override
  void initState() {
    super.initState();
    _listeyiYenile();
  }

  void _listeyiYenile() {
    setState(() {
      _duyurularFuture = ApiService.duyurulariGetir();
    });
  }

  // DUYURU SİLME ONAY POP-UP'I
  void _silmeOnayiGoster(int duyuruID, String baslik) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Duyuruyu Sil", style: TextStyle(color: Colors.red)),
          content: Text("'$baslik' başlıklı duyuruyu silmek istediğinize emin misiniz?"),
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
                bool basarili = await ApiService.duyuruSil(duyuruID);
                if (basarili) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Duyuru panodan kaldırıldı!")));
                  _listeyiYenile();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Silme işlemi başarısız!")));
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
        title: const Text("Yayınlanan Duyurular"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>?>(
        future: _duyurularFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.blueGrey));
          } else if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text("Veriler yüklenirken bir hata oluştu."));
          } else if (snapshot.data!.isEmpty) {
            return const Center(child: Text("Henüz yayınlanmış bir duyuru yok.", style: TextStyle(fontSize: 16)));
          }

          var duyurular = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: duyurular.length,
            itemBuilder: (context, index) {
              var duyuru = duyurular[index];
              
              // Tarihi şık formata çevirme (Sadece Yıl-Ay-Gün kısmı)
              String tarihStr = duyuru['olusturmaTarihi'] != null 
                  ? duyuru['olusturmaTarihi'].toString().substring(0, 10) 
                  : "?";
              
              String hedefTip = duyuru['hedefTip'] ?? 'Genel';
              String hedefDeger = duyuru['hedefDeger'] ?? 'Tümü';
              
              // Hedefe göre rozet rengi belirleme (Genelse yeşil, Bloksa mavi, Daireyse turuncu)
              Color rozetRengi = hedefTip == 'Genel' ? Colors.green : (hedefTip == 'Blok' ? Colors.blue : Colors.orange);

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Üst Kısım: Başlık ve Butonlar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              duyuru['baslik'] ?? "Başlıksız", 
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueGrey)
                            ),
                          ),
                          Row(
                            children: [
                              // DÜZENLE BUTONU
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue, size: 22),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () async {
                                  // Tıklanan duyuru bilgileriyle Düzenleme sayfasına git ve bekle
                                  bool? guncellendiMi = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditDuyuruPage(duyuru: duyuru),
                                    ),
                                  );

                                  // Eğer sayfadan 'true' cevabı geldiyse listeyi yenile
                                  if (guncellendiMi == true) {
                                    _listeyiYenile();
                                  }
                                },
                              ),
                              const SizedBox(width: 12),
                              // SİL BUTONU
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red, size: 22),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _silmeOnayiGoster(duyuru['duyuruID'], duyuru['baslik']),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(),
                      
                      // Orta Kısım: İçerik
                      Text(
                        duyuru['icerik'] ?? "İçerik yok.", 
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 12),
                      
                      // Alt Kısım: Tarih ve Hedef Kitle Rozeti
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("📅 $tarihStr", style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: rozetRengi.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: rozetRengi)
                            ),
                            child: Text(
                              hedefTip == 'Genel' ? "📢 Herkese Açık" : "🎯 $hedefTip: $hedefDeger",
                              style: TextStyle(color: rozetRengi, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}