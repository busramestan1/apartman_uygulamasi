import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Rakam zırhımız için gerekli kütüphane
import '../../services/api_service.dart';

class AddKullaniciFaturaPage extends StatefulWidget {
  const AddKullaniciFaturaPage({super.key});

  @override
  State<AddKullaniciFaturaPage> createState() => _AddKullaniciFaturaPageState();
}

class _AddKullaniciFaturaPageState extends State<AddKullaniciFaturaPage> {
  final TextEditingController _tutarController = TextEditingController();
  final TextEditingController _digerTurController = TextEditingController();

  String _secilenTur = 'Su (Süzme Sayaç)';
  // Büşra'nın vizyonuna uygun, pozitif komşuluk ilişkilerini destekleyen fatura türleri:
  final List<String> _faturaTurleri = [
    'Su (Süzme Sayaç)', 
    'Doğalgaz (Pay Ölçer)', 
    'Ekstra Hizmet (Kumanda, Çip vb.)', 
    'Özel Tamirat', 
    'Diğer'
  ];

  DateTime _faturaTarihi = DateTime.now();
  DateTime _sonOdemeTarihi = DateTime.now().add(const Duration(days: 10));

  // Akıllı daire arama için gerekli liste
  List<String> _kayitliDaireler = [];
  bool _sayfaYukleniyor = true;
  String _secilenDaire = "";

  @override
  void initState() {
    super.initState();
    _daireleriGetir();
  }

  Future<void> _daireleriGetir() async {
    var kullanicilar = await ApiService.kullanicilariGetir();
    if (kullanicilar != null) {
      setState(() {
        _kayitliDaireler = kullanicilar.map((k) => k['daireNo'].toString()).toList();
        _sayfaYukleniyor = false;
      });
    } else {
      setState(() => _sayfaYukleniyor = false);
    }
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
        title: const Text("Daireye Fatura Kes"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _sayfaYukleniyor 
        ? const Center(child: CircularProgressIndicator(color: Colors.blueGrey))
        : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.person_search, size: 70, color: Colors.blueGrey),
            const SizedBox(height: 20),

            // 1. AKILLI DAİRE SEÇİMİ (Autocomplete)
            Autocomplete<String>(
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
                return _kayitliDaireler.where((String option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
              },
              onSelected: (String selection) => _secilenDaire = selection,
              fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
                controller.addListener(() => _secilenDaire = controller.text);
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: const InputDecoration(labelText: "Daire No (Örn: A-3)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.home)),
                );
              },
            ),
            const SizedBox(height: 16),

            // 2. FATURA TÜRÜ
            DropdownButtonFormField<String>(
              value: _secilenTur,
              decoration: const InputDecoration(labelText: "Fatura Türü", border: OutlineInputBorder(), prefixIcon: Icon(Icons.category)),
              items: _faturaTurleri.map((String tur) => DropdownMenuItem(value: tur, child: Text(tur))).toList(),
              onChanged: (String? yeniDeger) {
                setState(() {
                  _secilenTur = yeniDeger!;
                  if (_secilenTur != 'Diğer') _digerTurController.clear();
                });
              },
            ),
            const SizedBox(height: 16),

            // 2.5 AKILLI "DİĞER" KUTUSU
            if (_secilenTur == 'Diğer') ...[
              TextField(
                controller: _digerTurController,
                decoration: const InputDecoration(labelText: "Fatura Türünü Belirtin (Örn: Cam Tamiratı)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.edit)),
              ),
              const SizedBox(height: 16),
            ],

            // 3. TUTAR (Harf Engelleme Zırhlı)
            TextField(
              controller: _tutarController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: const InputDecoration(labelText: "Tutar (₺)", border: OutlineInputBorder(), prefixIcon: Icon(Icons.money)),
            ),
            const SizedBox(height: 16),

            // 4. FATURA TARİHİ
            Container(
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
              child: ListTile(
                leading: const Icon(Icons.event_note, color: Colors.blueGrey),
                title: const Text("Fatura Kesim Tarihi"),
                subtitle: Text("${_faturaTarihi.day}/${_faturaTarihi.month}/${_faturaTarihi.year}", style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: ElevatedButton(onPressed: () => _tarihSec(context, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white), child: const Text("Seç")),
              ),
            ),
            const SizedBox(height: 12),

            // 5. SON ÖDEME TARİHİ
            Container(
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
              child: ListTile(
                leading: const Icon(Icons.event_busy, color: Colors.redAccent),
                title: const Text("Son Ödeme Tarihi"),
                subtitle: Text("${_sonOdemeTarihi.day}/${_sonOdemeTarihi.month}/${_sonOdemeTarihi.year}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                trailing: ElevatedButton(onPressed: () => _tarihSec(context, false), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), child: const Text("Seç")),
              ),
            ),
            const SizedBox(height: 24),

            // KAYDET BUTONU
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  if (_secilenDaire.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen bir daire seçin!")));
                    return;
                  }
                  if (_tutarController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen tutar girin!")));
                    return;
                  }
                  if (_secilenTur == 'Diğer' && _digerTurController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lütfen 'Diğer' için fatura türünü belirtin!")));
                    return;
                  }

                  String nihaiTur = _secilenTur == 'Diğer' ? _digerTurController.text.trim() : _secilenTur;

                  Map<String, dynamic> yeniFatura = {
                    "DaireNo": _secilenDaire.toUpperCase(),
                    "Tur": nihaiTur,
                    "Tutar": double.tryParse(_tutarController.text.trim()) ?? 0.0,
                    "FaturaTarihi": _faturaTarihi.toIso8601String(),
                    "SonOdemeTarihi": _sonOdemeTarihi.toIso8601String(),
                  };

                  bool basarili = await ApiService.kullaniciFaturaEkle(yeniFatura);

                  if (basarili) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Daireye özel fatura başarıyla kesildi!")));
                    Navigator.pop(context); 
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fatura kesilirken hata oluştu!")));
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: const Text("Faturayı Kes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}