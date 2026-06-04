import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AidatListPage extends StatefulWidget {
  const AidatListPage({super.key});

  @override
  State<AidatListPage> createState() => _AidatListPageState();
}

class _AidatListPageState extends State<AidatListPage> {
  late Future<List<dynamic>?> _aidatlarFuture;

  // FİLTRELEME DEĞİŞKENLERİ
  String _secilenAyFiltre = 'Tümü';
  String _secilenYilFiltre = 'Tümü';

  final List<String> _ayFiltreleri = [
    'Tümü',
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  // Yılları dinamik oluşturuyoruz (Geçen yıl, bu yıl ve Tümü)
  late List<String> _yilFiltreleri;

  @override
  void initState() {
    super.initState();
    int buYil = DateTime.now().year;
    _yilFiltreleri = [
      'Tümü',
      (buYil - 1).toString(),
      buYil.toString(),
      (buYil + 1).toString(),
    ];
    _listeyiYenile();
  }

  void _listeyiYenile() {
    setState(() {
      _aidatlarFuture = ApiService.aidatlariGetir();
    });
  }

  // AİDAT SİLME VE GÜNCELLEME FONKSİYONLARI (Aynı kaldı)
  void _silmeOnayiGoster(int aidatID, String daireNo, String ay, int yil) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Aidatı Sil", style: TextStyle(color: Colors.red)),
          content: Text(
            "$daireNo dairesinin $ay $yil aidat kaydını silmek istediğinize emin misiniz?",
          ),
          actions: [
            TextButton(
              child: const Text("İptal", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text("Evet, Sil"),
              onPressed: () async {
                Navigator.of(context).pop();
                bool basarili = await ApiService.aidatSil(aidatID);
                if (basarili) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Aidat kaydı silindi!")),
                  );
                  _listeyiYenile();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _odemeDurumuDegistir(Map<String, dynamic> aidat) async {
    // Ödendi durumunu tersine çeviriyoruz (Tıklandığında değişmesi için)
    bool yeniDurum = !(aidat['odendiMi'] ?? false);

    Map<String, dynamic> guncelAidat = {
      "DaireNo": aidat['daireNo'],
      "Ay": aidat['ay'],
      "Yil": aidat['yil'],
      "Tutar": aidat['tutar'],
      "SonOdemeTarihi": aidat['sonOdemeTarihi'],
      "OdendiMi": yeniDurum,
    };

    // ApiService içinde aidatGuncelle fonksiyonunu daha önce yazmıştık
    bool basarili = await ApiService.aidatGuncelle(
      aidat['aidatID'],
      guncelAidat,
    );
    if (basarili) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            yeniDurum
                ? "Aidat 'ÖDENDİ' olarak işaretlendi!"
                : "Aidat 'BEKLİYOR' olarak değiştirildi!",
          ),
        ),
      );
      _listeyiYenile();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Durum güncellenemedi!")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Aidat Listesi"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // ÜST KISIM: FİLTRELEME ÇUBUĞU
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.filter_list, color: Colors.blueGrey),
                const SizedBox(width: 12),

                // AY FİLTRESİ
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _secilenAyFiltre,
                    decoration: const InputDecoration(
                      labelText: "Ay",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                    items: _ayFiltreleri
                        .map(
                          (String ay) =>
                              DropdownMenuItem(value: ay, child: Text(ay)),
                        )
                        .toList(),
                    onChanged: (yeniAy) =>
                        setState(() => _secilenAyFiltre = yeniAy!),
                  ),
                ),
                const SizedBox(width: 12),

                // YIL FİLTRESİ
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _secilenYilFiltre,
                    decoration: const InputDecoration(
                      labelText: "Yıl",
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                    items: _yilFiltreleri
                        .map(
                          (String yil) =>
                              DropdownMenuItem(value: yil, child: Text(yil)),
                        )
                        .toList(),
                    onChanged: (yeniYil) =>
                        setState(() => _secilenYilFiltre = yeniYil!),
                  ),
                ),
              ],
            ),
          ),

          // ALT KISIM: AİDAT LİSTESİ
          Expanded(
            child: FutureBuilder<List<dynamic>?>(
              future: _aidatlarFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.blueGrey),
                  );
                } else if (snapshot.hasError || snapshot.data == null) {
                  return const Center(
                    child: Text("Veriler yüklenirken bir hata oluştu."),
                  );
                } else if (snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("Sistemde hiç aidat kaydı bulunmuyor."),
                  );
                }

                var tumAidatlar = snapshot.data!;

                // SİHİRLİ KISIM: LİSTEYİ SEÇİLEN FİLTRELERE GÖRE SÜZÜYORUZ
                var filtrelenmisListe = tumAidatlar.where((aidat) {
                  bool ayUyuyor =
                      (_secilenAyFiltre == 'Tümü') ||
                      (aidat['ay'] == _secilenAyFiltre);
                  bool yilUyuyor =
                      (_secilenYilFiltre == 'Tümü') ||
                      (aidat['yil'].toString() == _secilenYilFiltre);
                  return ayUyuyor && yilUyuyor;
                }).toList();

                if (filtrelenmisListe.isEmpty) {
                  return const Center(
                    child: Text(
                      "Bu filtrelere uygun aidat kaydı bulunamadı.",
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtrelenmisListe.length,
                  itemBuilder: (context, index) {
                    var aidat = filtrelenmisListe[index];
                    bool odendiMi = aidat['odendiMi'] ?? false;
                    String sonOdemeStr = aidat['sonOdemeTarihi'] != null
                        ? aidat['sonOdemeTarihi'].toString().substring(0, 10)
                        : "?";

                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: odendiMi ? Colors.green : Colors.redAccent,
                          width: 2,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: odendiMi
                              ? Colors.green
                              : Colors.redAccent,
                          radius: 25,
                          child: Text(
                            aidat['daireNo'] ?? "?",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        title: Text(
                          "${aidat['ay']} ${aidat['yil']}  •  ${aidat['tutar']} ₺",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          "Son Ödeme: $sonOdemeStr\nDurum: ${odendiMi ? 'ÖDENDİ' : 'BEKLİYOR'}",
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                odendiMi
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: odendiMi ? Colors.green : Colors.grey,
                                size: 30,
                              ),
                              tooltip: odendiMi
                                  ? "Bekliyor'a Çevir"
                                  : "Ödendi İşaretle",
                              onPressed: () => _odemeDurumuDegistir(aidat),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: "Aidatı Sil",
                              onPressed: () => _silmeOnayiGoster(
                                aidat['aidatID'],
                                aidat['daireNo'],
                                aidat['ay'],
                                aidat['yil'],
                              ),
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
