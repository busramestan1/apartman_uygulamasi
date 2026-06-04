import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CameraViewPage extends StatefulWidget {
  const CameraViewPage({super.key});

  @override
  State<CameraViewPage> createState() => _CameraViewPageState();
}

class _CameraViewPageState extends State<CameraViewPage> {
  List<dynamic> _kameralar = [];
  bool _sayfaYukleniyor = true;

  @override
  void initState() {
    super.initState();
    _kameraListesiniCek();
  }

  Future<void> _kameraListesiniCek() async {
    setState(() => _sayfaYukleniyor = true);
    var liste = await ApiService.kameralariGetir();
    setState(() {
      if (liste != null) _kameralar = liste;
      _sayfaYukleniyor = false;
    });
  }

  void _guvenliCikisYap(BuildContext context) {
    // Güvenlik kilidi: Çıkışta tüm geçmişi silip baştaki login sayfasına atar
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('/', (Route<dynamic> route) => false);
  }

  // 1. KAMERA EKLE/DÜZENLE DİYALOĞU (POP-UP)
  void _kameraIslemDiyalogu({Map<String, dynamic>? mevcutKamera}) {
    final adController = TextEditingController(
      text: mevcutKamera != null ? mevcutKamera['kameraAdi'] : '',
    );
    final linkController = TextEditingController(
      text: mevcutKamera != null ? mevcutKamera['rtspLinki'] : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900], // Karanlık tema uyumlu pop-up
        title: Text(
          mevcutKamera == null ? "Yeni Kamera Ekle" : "Kamerayı Düzenle",
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: adController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Kamera Adı (Örn: Lobi)",
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: linkController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "RTSP Linki (rtsp://...)",
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text("Kaydet"),
            onPressed: () async {
              if (adController.text.isEmpty || linkController.text.isEmpty)
                return;
              Navigator.pop(context); // Pop-up'ı kapat

              bool basarili;
              if (mevcutKamera == null) {
                // YENİ EKLEME
                basarili = await ApiService.kameraEkle({
                  "KameraAdi": adController.text,
                  "RtspLinki": linkController.text,
                  "AktifMi": true,
                });
              } else {
                // GÜNCELLEME
                basarili =
                    await ApiService.kameraGuncelle(mevcutKamera['kameraID'], {
                      "KameraAdi": adController.text,
                      "RtspLinki": linkController.text,
                      "AktifMi": mevcutKamera['aktifMi'],
                    });
              }

              if (basarili) _kameraListesiniCek(); // Listeyi yenile
            },
          ),
        ],
      ),
    );
  }

  // 2. KAMERA SİLME ONAY DİYALOĞU
  void _silmeOnayiGoster(int id, String isim) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          "Kamerayı Sil",
          style: TextStyle(color: Colors.redAccent),
        ),
        content: Text(
          "'$isim' kamerasını silmek istediğinize emin misiniz?",
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text("Evet, Sil"),
            onPressed: () async {
              Navigator.pop(context);
              bool basarili = await ApiService.kameraSil(id);
              if (basarili) _kameraListesiniCek();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        _guvenliCikisYap(context);
      },
      child: Scaffold(
        backgroundColor: Colors.black87,
        appBar: AppBar(
          title: const Text("Canlı Güvenlik Kameraları"),
          backgroundColor: Colors.black,
          foregroundColor: Colors.redAccent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _guvenliCikisYap(context),
          ),
          actions: [
            // SAĞ ÜST KÖŞEDEKİ "YENİ KAMERA EKLE" BUTONU
            IconButton(
              icon: const Icon(
                Icons.add_circle,
                color: Colors.greenAccent,
                size: 28,
              ),
              tooltip: "Yeni Kamera Ekle",
              onPressed: () => _kameraIslemDiyalogu(),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: _sayfaYukleniyor
            ? const Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              )
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: _kameralar.isEmpty
                      ? 4
                      : _kameralar
                            .length, // Veri yoksa 4 varsayılan, varsa gerçek sayı
                  itemBuilder: (context, index) {
                    bool isDummy = _kameralar
                        .isEmpty; // Veritabanı boşsa geçici (dummy) ekran gösteriyoruz
                    String kameraAdi = isDummy
                        ? "KAMERA ${index + 1}"
                        : _kameralar[index]['kameraAdi'];
                    String rtspLink = isDummy
                        ? ""
                        : _kameralar[index]['rtspLinki'];

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.black,
                        border: Border.all(
                          color: Colors.blueGrey.shade800,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.videocam_off,
                                color: Colors.grey,
                                size: 40,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "$kameraAdi\nBağlantı Bekleniyor...",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              if (rtspLink.isNotEmpty)
                                Text(
                                  "Link Hazır",
                                  style: TextStyle(
                                    color: Colors.green.withOpacity(0.5),
                                    fontSize: 10,
                                  ),
                                ),
                            ],
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: Colors.white,
                                    size: 8,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "REC",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // SADECE GERÇEK KAMERALARDA ÇIKAN DÜZENLE/SİL BUTONLARI
                          if (!isDummy)
                            Positioned(
                              bottom: 4,
                              right: 4,
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blueAccent,
                                      size: 20,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => _kameraIslemDiyalogu(
                                      mevcutKamera: _kameralar[index],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => _silmeOnayiGoster(
                                      _kameralar[index]['kameraID'],
                                      kameraAdi,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
