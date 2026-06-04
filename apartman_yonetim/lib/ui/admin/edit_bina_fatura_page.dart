import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'package:flutter/services.dart';

class EditBinaFaturaPage extends StatefulWidget {
  final Map<String, dynamic>
  fatura; // Tıklanan faturanın mevcut verilerini alıyoruz

  const EditBinaFaturaPage({super.key, required this.fatura});

  @override
  State<EditBinaFaturaPage> createState() => _EditBinaFaturaPageState();
}

class _EditBinaFaturaPageState extends State<EditBinaFaturaPage> {
  late TextEditingController _baslikController;
  late TextEditingController _tutarController;
  late TextEditingController _digerTurController;

  late String _secilenTur;
  final List<String> _faturaTurleri = [
    'Elektrik',
    'Su',
    'Doğalgaz',
    'Asansör Bakımı',
    'Temizlik',
    'Ortak Gider',
    'Diğer',
  ];

  late DateTime _faturaTarihi;
  late DateTime _sonOdemeTarihi;

  @override
  void initState() {
    super.initState();
    // Sayfa açıldığında kutucukları tıklanan faturanın mevcut bilgileriyle dolduruyoruz
    _baslikController = TextEditingController(text: widget.fatura['baslik']);
    _tutarController = TextEditingController(
      text: widget.fatura['tutar'].toString(),
    );

    String mevcutTur = widget.fatura['tur'] ?? 'Elektrik';

    // Eğer mevcut tür bizim standart listemizde yoksa (kullanıcı kendi yazdıysa), menüyü "Diğer" yapıp kutuya yazıyı aktarıyoruz
    if (!_faturaTurleri.contains(mevcutTur)) {
      _secilenTur = 'Diğer';
      _digerTurController = TextEditingController(text: mevcutTur);
    } else {
      _secilenTur = mevcutTur;
      _digerTurController = TextEditingController();
    }

    // Tarihleri API'den gelen metinden (String) tekrar saat formatına (DateTime) çeviriyoruz
    _faturaTarihi = widget.fatura['faturaTarihi'] != null
        ? DateTime.parse(widget.fatura['faturaTarihi'])
        : DateTime.now();
    _sonOdemeTarihi = widget.fatura['sonOdemeTarihi'] != null
        ? DateTime.parse(widget.fatura['sonOdemeTarihi'])
        : DateTime.now().add(const Duration(days: 10));
  }

  Future<void> _tarihSec(BuildContext context, bool isFaturaTarihi) async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: isFaturaTarihi ? _faturaTarihi : _sonOdemeTarihi,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (secilen != null) {
      setState(() {
        if (isFaturaTarihi) {
          _faturaTarihi = secilen;
          if (_sonOdemeTarihi.isBefore(_faturaTarihi)) {
            _sonOdemeTarihi = _faturaTarihi.add(const Duration(days: 10));
          }
        } else {
          _sonOdemeTarihi = secilen;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Faturayı Düzenle"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.edit_document, size: 70, color: Colors.blueGrey),
            const SizedBox(height: 20),

            // 1. FATURA TÜRÜ
            DropdownButtonFormField<String>(
              value: _secilenTur,
              decoration: const InputDecoration(
                labelText: "Fatura Türü",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _faturaTurleri.map((String tur) {
                return DropdownMenuItem<String>(value: tur, child: Text(tur));
              }).toList(),
              onChanged: (String? yeniDeger) {
                setState(() {
                  _secilenTur = yeniDeger!;
                  if (_secilenTur != 'Diğer') {
                    _digerTurController.clear();
                  }
                });
              },
            ),
            const SizedBox(height: 16),

            // 1.5 AKILLI "DİĞER" KUTUSU
            if (_secilenTur == 'Diğer') ...[
              TextField(
                controller: _digerTurController,
                decoration: const InputDecoration(
                  labelText: "Lütfen Fatura Türünü Belirtin",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 2. BAŞLIK
            TextField(
              controller: _baslikController,
              decoration: const InputDecoration(
                labelText: "Başlık / Açıklama",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 16),

            // 3. TUTAR
            // TUTAR KUTUSU (Sadece Rakam ve Nokta Kabul Eder)
            TextField(
              controller: _tutarController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              // İŞTE SİHİRLİ ZIRH BURASI:
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9.]'),
                ), // Sadece 0-9 arası rakamlar ve kuruş için noktaya izin verir
              ],
              decoration: const InputDecoration(
                labelText: "Tutar (₺)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.money),
              ),
            ),
            const SizedBox(height: 16),
            // 4. FATURA TARİHİ
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: ListTile(
                leading: const Icon(Icons.event_note, color: Colors.blueGrey),
                title: const Text("Fatura Kesim Tarihi"),
                subtitle: Text(
                  "${_faturaTarihi.day}/${_faturaTarihi.month}/${_faturaTarihi.year}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                trailing: ElevatedButton(
                  onPressed: () => _tarihSec(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Seç"),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 5. SON ÖDEME TARİHİ
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              child: ListTile(
                leading: const Icon(Icons.event_busy, color: Colors.redAccent),
                title: const Text("Son Ödeme Tarihi"),
                subtitle: Text(
                  "${_sonOdemeTarihi.day}/${_sonOdemeTarihi.month}/${_sonOdemeTarihi.year}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                trailing: ElevatedButton(
                  onPressed: () => _tarihSec(context, false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Seç"),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // GÜNCELLE BUTONU
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  if (_baslikController.text.isEmpty ||
                      _tutarController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Lütfen Başlık ve Tutar alanlarını doldurun!",
                        ),
                      ),
                    );
                    return;
                  }

                  if (_secilenTur == 'Diğer' &&
                      _digerTurController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "Lütfen 'Diğer' için fatura türünü belirtin!",
                        ),
                      ),
                    );
                    return;
                  }

                  String nihaiTur = _secilenTur == 'Diğer'
                      ? _digerTurController.text.trim()
                      : _secilenTur;

                  Map<String, dynamic> guncelFatura = {
                    "Baslik": _baslikController.text.trim(),
                    "Tur": nihaiTur,
                    "Tutar":
                        double.tryParse(_tutarController.text.trim()) ?? 0.0,
                    "FaturaTarihi": _faturaTarihi.toIso8601String(),
                    "SonOdemeTarihi": _sonOdemeTarihi.toIso8601String(),
                  };

                  bool basarili = await ApiService.binaFaturaGuncelle(
                    widget.fatura['faturaID'],
                    guncelFatura,
                  );

                  if (basarili) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Fatura başarıyla güncellendi!"),
                      ),
                    );
                    Navigator.pop(
                      context,
                      true,
                    ); // Listeyi yenilemesi için 'true' döndürüyoruz
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Güncelleme başarısız oldu!"),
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
                child: const Text(
                  "Güncelle",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
