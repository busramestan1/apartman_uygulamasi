import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_bina_fatura_page.dart';

class BinaFaturaListPage extends StatefulWidget {
  const BinaFaturaListPage({super.key});

  @override
  State<BinaFaturaListPage> createState() => _BinaFaturaListPageState();
}

class _BinaFaturaListPageState extends State<BinaFaturaListPage> {
  List<dynamic> _tumFaturalar = [];
  bool _sayfaYukleniyor = true;

  // Filtreleme Değişkenleri
  String _secilenTurFiltre = 'Tümü';
  List<String> _filtreTurleri = ['Tümü']; // Menü seçenekleri otomatik dolacak

  @override
  void initState() {
    super.initState();
    _listeyiYenile();
  }

  Future<void> _listeyiYenile() async {
    setState(() => _sayfaYukleniyor = true);

    var faturalar = await ApiService.binaFaturalariGetir();

    if (faturalar != null) {
      // Gelen faturaların içinden benzersiz (tekrar etmeyen) türleri ayıklayıp filtre menüsünü oluşturuyoruz
      Set<String> turler = {'Tümü'};
      for (var f in faturalar) {
        if (f['tur'] != null) turler.add(f['tur'].toString());
      }

      setState(() {
        _tumFaturalar = faturalar;
        _filtreTurleri = turler.toList()..sort(); // Alfabetik sıraya diz

        // Eğer önceden seçili olan filtre artık veritabanında yoksa (silindiyse), 'Tümü'ne geri dön
        if (!_filtreTurleri.contains(_secilenTurFiltre)) {
          _secilenTurFiltre = 'Tümü';
        }
        _sayfaYukleniyor = false;
      });
    } else {
      setState(() => _sayfaYukleniyor = false);
    }
  }

  // SİLME ONAY POP-UP'I
  void _silmeOnayiGoster(int faturaID, String baslik) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "Faturayı Sil",
            style: TextStyle(color: Colors.red),
          ),
          content: Text(
            "'$baslik' faturasını sistemden silmek istediğinize emin misiniz?",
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
                bool basarili = await ApiService.binaFaturaSil(faturaID);
                if (basarili) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Fatura sistemden silindi!")),
                  );
                  _listeyiYenile();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Silme işlemi başarısız!")),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Fatura türüne göre ekrana şık ikonlar getiren yardımcı fonksiyon
  IconData _turIkonuBelirle(String tur) {
    String t = tur.toLowerCase();
    if (t.contains('elektrik')) return Icons.flash_on;
    if (t.contains('su')) return Icons.water_drop;
    if (t.contains('doğalgaz') || t.contains('gaz'))
      return Icons.local_fire_department;
    if (t.contains('asansör')) return Icons.elevator;
    if (t.contains('temizlik')) return Icons.cleaning_services;
    if (t.contains('internet')) return Icons.wifi;
    return Icons.receipt;
  }

  @override
  Widget build(BuildContext context) {
    // SİHİRLİ KISIM: Tüm listeyi seçilen filtreye göre süzüyoruz
    var filtrelenmisListe = _tumFaturalar.where((fatura) {
      if (_secilenTurFiltre == 'Tümü') return true;
      return fatura['tur'] == _secilenTurFiltre;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Bina Faturaları"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _sayfaYukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueGrey),
            )
          : Column(
              children: [
                // ÜST KISIM: AKILLI FİLTRELEME ÇUBUĞU
                if (_tumFaturalar.isNotEmpty)
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.filter_alt, color: Colors.blueGrey),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _secilenTurFiltre,
                            decoration: const InputDecoration(
                              labelText: "Fatura Türüne Göre Filtrele",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 0,
                              ),
                            ),
                            items: _filtreTurleri
                                .map(
                                  (String tur) => DropdownMenuItem(
                                    value: tur,
                                    child: Text(tur),
                                  ),
                                )
                                .toList(),
                            onChanged: (yeniFiltre) =>
                                setState(() => _secilenTurFiltre = yeniFiltre!),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ALT KISIM: FATURA LİSTESİ
                Expanded(
                  child: filtrelenmisListe.isEmpty
                      ? Center(
                          child: Text(
                            _tumFaturalar.isEmpty
                                ? "Henüz kayıtlı fatura yok."
                                : "Bu filtreye uygun fatura bulunamadı.",
                            style: const TextStyle(fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: filtrelenmisListe.length,
                          itemBuilder: (context, index) {
                            var fatura = filtrelenmisListe[index];

                            // Tarihleri Gün/Ay/Yıl formatına çevirme
                            String kesimTarihi = fatura['faturaTarihi'] != null
                                ? fatura['faturaTarihi'].toString().substring(
                                    0,
                                    10,
                                  )
                                : "?";
                            String sonOdemeTarihi =
                                fatura['sonOdemeTarihi'] != null
                                ? fatura['sonOdemeTarihi'].toString().substring(
                                    0,
                                    10,
                                  )
                                : "?";
                            String tur = fatura['tur'] ?? 'Bilinmiyor';

                            return Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    // Sol İkon (Türe göre renkli ikon)
                                    CircleAvatar(
                                      backgroundColor: Colors.blueGrey
                                          .withOpacity(0.1),
                                      radius: 28,
                                      child: Icon(
                                        _turIkonuBelirle(tur),
                                        color: Colors.blueGrey,
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    // Orta Bilgiler (Başlık, Tür, Tarihler)
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            fatura['baslik'] ?? "Başlıksız",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Kategori: $tur",
                                            style: const TextStyle(
                                              color: Colors.blueGrey,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Kesim: $kesimTarihi\nSon Ödeme: $sonOdemeTarihi",
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Sağ Taraf (Tutar ve Butonlar)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          "${fatura['tutar']} ₺",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.green,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            // DÜZENLE BUTONU
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                                size: 20,
                                              ),
                                              constraints:
                                                  const BoxConstraints(),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              onPressed: () async {
                                                bool? guncellendiMi =
                                                    await Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            EditBinaFaturaPage(
                                                              fatura: fatura,
                                                            ),
                                                      ),
                                                    );

                                                if (guncellendiMi == true) {
                                                  _listeyiYenile();
                                                }
                                              },
                                            ),

                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                                size: 20,
                                              ),
                                              constraints:
                                                  const BoxConstraints(),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              onPressed: () =>
                                                  _silmeOnayiGoster(
                                                    fatura['faturaID'],
                                                    fatura['baslik'],
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
