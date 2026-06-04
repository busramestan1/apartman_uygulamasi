import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'edit_kullanici_fatura_page.dart';

class KullaniciFaturaListPage extends StatefulWidget {
  const KullaniciFaturaListPage({super.key});

  @override
  State<KullaniciFaturaListPage> createState() =>
      _KullaniciFaturaListPageState();
}

class _KullaniciFaturaListPageState extends State<KullaniciFaturaListPage> {
  List<dynamic> _tumFaturalar = [];
  bool _sayfaYukleniyor = true;

  String _secilenDaireFiltre = 'Tümü';
  String _secilenTurFiltre = 'Tümü';

  List<String> _daireFiltreleri = ['Tümü'];
  List<String> _turFiltreleri = ['Tümü'];

  @override
  void initState() {
    super.initState();
    _listeyiYenile();
  }

  Future<void> _listeyiYenile() async {
    setState(() => _sayfaYukleniyor = true);

    var faturalar = await ApiService.kullaniciFaturalariGetir();

    if (faturalar != null) {
      Set<String> daireler = {'Tümü'};
      Set<String> turler = {'Tümü'};

      for (var f in faturalar) {
        if (f['daireNo'] != null) daireler.add(f['daireNo'].toString());
        if (f['tur'] != null) turler.add(f['tur'].toString());
      }

      setState(() {
        _tumFaturalar = faturalar;
        _daireFiltreleri = daireler.toList()..sort();
        _turFiltreleri = turler.toList()..sort();

        if (!_daireFiltreleri.contains(_secilenDaireFiltre))
          _secilenDaireFiltre = 'Tümü';
        if (!_turFiltreleri.contains(_secilenTurFiltre))
          _secilenTurFiltre = 'Tümü';

        _sayfaYukleniyor = false;
      });
    } else {
      setState(() => _sayfaYukleniyor = false);
    }
  }

  // YENİ: ÖDEME DURUMUNU DEĞİŞTİRME FONKSİYONU
  void _odemeDurumuDegistir(Map<String, dynamic> fatura) async {
    bool yeniDurum = !(fatura['odendiMi'] ?? false);

    Map<String, dynamic> guncelFatura = {
      "DaireNo": fatura['daireNo'],
      "Tur": fatura['tur'],
      "Tutar": fatura['tutar'],
      "FaturaTarihi": fatura['faturaTarihi'],
      "SonOdemeTarihi": fatura['sonOdemeTarihi'],
      "OdendiMi": yeniDurum, // Sadece bu kısmı tersine çeviriyoruz
    };

    bool basarili = await ApiService.kullaniciFaturaGuncelle(
      fatura['faturaID'],
      guncelFatura,
    );
    if (basarili) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            yeniDurum
                ? "Fatura 'ÖDENDİ' olarak işaretlendi!"
                : "Fatura 'BEKLİYOR' olarak değiştirildi!",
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

  void _silmeOnayiGoster(int faturaID, String daireNo, String tur) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            "Özel Faturayı Sil",
            style: TextStyle(color: Colors.red),
          ),
          content: Text(
            "$daireNo dairesine kesilen '$tur' faturasını silmek istediğinize emin misiniz?",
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
                bool basarili = await ApiService.kullaniciFaturaSil(faturaID);
                if (basarili) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Daire faturası sistemden silindi!"),
                    ),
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

  @override
  Widget build(BuildContext context) {
    var filtrelenmisListe = _tumFaturalar.where((fatura) {
      bool daireUyuyor =
          (_secilenDaireFiltre == 'Tümü') ||
          (fatura['daireNo'] == _secilenDaireFiltre);
      bool turUyuyor =
          (_secilenTurFiltre == 'Tümü') || (fatura['tur'] == _secilenTurFiltre);
      return daireUyuyor && turUyuyor;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Daire Faturaları"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _sayfaYukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueGrey),
            )
          : Column(
              children: [
                if (_tumFaturalar.isNotEmpty)
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.filter_list_alt,
                          color: Colors.blueGrey,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _secilenDaireFiltre,
                            decoration: const InputDecoration(
                              labelText: "Daire",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 0,
                              ),
                            ),
                            items: _daireFiltreleri
                                .map(
                                  (String d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(d),
                                  ),
                                )
                                .toList(),
                            onChanged: (y) =>
                                setState(() => _secilenDaireFiltre = y!),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true, // Overflow hatası engelleyicimiz!
                            value: _secilenTurFiltre,
                            decoration: const InputDecoration(
                              labelText: "Fatura Türü",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 0,
                              ),
                            ),
                            items: _turFiltreleri
                                .map(
                                  (String t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(
                                      t,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (y) =>
                                setState(() => _secilenTurFiltre = y!),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: filtrelenmisListe.isEmpty
                      ? Center(
                          child: Text(
                            _tumFaturalar.isEmpty
                                ? "Hiç daire faturası kesilmemiş."
                                : "Filtreye uygun fatura bulunamadı.",
                            style: const TextStyle(fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: filtrelenmisListe.length,
                          itemBuilder: (context, index) {
                            var fatura = filtrelenmisListe[index];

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
                            String daireNo = fatura['daireNo'] ?? "?";
                            String tur = fatura['tur'] ?? "Bilinmiyor";

                            // Ödendi mi kontrolü
                            bool odendiMi = fatura['odendiMi'] ?? false;

                            return Card(
                              elevation: 3,
                              // Ödendiyse yeşil, ödenmediyse kırmızı çerçeve ile şık bir görünüm:
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: odendiMi
                                      ? Colors.green
                                      : Colors.redAccent.withOpacity(0.5),
                                  width: odendiMi ? 2 : 1,
                                ),
                              ),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: odendiMi
                                          ? Colors.green
                                          : Colors.blueGrey,
                                      radius: 28,
                                      child: Text(
                                        daireNo,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tur,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            "Kesim: $kesimTarihi\nSon: $sonOdemeTarihi",
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          // Durum Metni
                                          Text(
                                            odendiMi
                                                ? "DURUM: ÖDENDİ"
                                                : "DURUM: BEKLİYOR",
                                            style: TextStyle(
                                              color: odendiMi
                                                  ? Colors.green
                                                  : Colors.red,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          "${fatura['tutar']} ₺",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Colors.deepOrange,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            // YENİ: ÖDENDİ/BEKLİYOR BUTONU
                                            IconButton(
                                              icon: Icon(
                                                odendiMi
                                                    ? Icons.check_circle
                                                    : Icons
                                                          .radio_button_unchecked,
                                                color: odendiMi
                                                    ? Colors.green
                                                    : Colors.grey,
                                                size: 26,
                                              ),
                                              tooltip: odendiMi
                                                  ? "Bekliyor'a Çevir"
                                                  : "Ödendi İşaretle",
                                              constraints:
                                                  const BoxConstraints(),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              onPressed: () =>
                                                  _odemeDurumuDegistir(fatura),
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                                size: 22,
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
                                                            EditKullaniciFaturaPage(
                                                              fatura: fatura,
                                                            ),
                                                      ),
                                                    );
                                                if (guncellendiMi == true)
                                                  _listeyiYenile();
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                                size: 22,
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
                                                    daireNo,
                                                    tur,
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
