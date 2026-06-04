import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'package:flutter/services.dart';

class AddAidatPage extends StatefulWidget {
  const AddAidatPage({super.key});

  @override
  State<AddAidatPage> createState() => _AddAidatPageState();
}

class _AddAidatPageState extends State<AddAidatPage> {
  String _secilenDaire = "";
  final TextEditingController _tutarController = TextEditingController();

  String _secilenAy = 'Ocak';
  int _secilenYil = DateTime.now().year;
  final List<int> _yillar = [DateTime.now().year - 1, DateTime.now().year];

  // Başlangıçta bugünün tarihini alıyoruz
  late DateTime _sonOdemeTarihi;

  final List<String> _aylar = [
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

  List<String> _kayitliDaireler = [];
  bool _sayfaYukleniyor = true;

  @override
  void initState() {
    super.initState();
    _daireleriCek();
    // Sayfa ilk açıldığında içinde bulunduğumuz ay/yıl neyse onu seçili hale getirelim
    _secilenAy = _aylar[DateTime.now().month - 1];
    _sonOdemeTarihi = DateTime(
      _secilenYil,
      DateTime.now().month,
      15,
    ); // Varsayılan: Bu ayın 15'i
  }

  Future<void> _daireleriCek() async {
    var kullanicilar = await ApiService.kullanicilariGetir();
    if (kullanicilar != null) {
      setState(() {
        _kayitliDaireler = kullanicilar
            .map((k) => k['daireNo'].toString())
            .toList();
        _sayfaYukleniyor = false;
      });
    } else {
      setState(() {
        _sayfaYukleniyor = false;
      });
    }
  }

  // Ay veya Yıl değiştiğinde Son Ödeme Tarihini otomatik ayarlayan fonksiyon
  void _tarihiOtomatikGuncelle() {
    int aySirasi =
        _aylar.indexOf(_secilenAy) +
        1; // Seçilen ayın numarasını bul (Örn: Mart -> 3)
    setState(() {
      // Seçilen Yıl ve Ay'ın 15'inci gününü otomatik olarak takvime ata
      _sonOdemeTarihi = DateTime(_secilenYil, aySirasi, 15);
    });
  }

  Future<void> _tarihSec(BuildContext context) async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: _sonOdemeTarihi,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(2030),
    );
    if (secilen != null && secilen != _sonOdemeTarihi) {
      setState(() {
        _sonOdemeTarihi = secilen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yeni Aidat Ekle"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _sayfaYukleniyor
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueGrey),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Icon(
                    Icons.attach_money,
                    size: 60,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(height: 20),

                  // 1. DAİRE SEÇİMİ
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text == '')
                        return const Iterable<String>.empty();
                      return _kayitliDaireler.where(
                        (String option) => option.toLowerCase().contains(
                          textEditingValue.text.toLowerCase(),
                        ),
                      );
                    },
                    onSelected: (String selection) {
                      _secilenDaire = selection;
                    },
                    fieldViewBuilder:
                        (context, controller, focusNode, onEditingComplete) {
                          controller.addListener(
                            () => _secilenDaire = controller.text,
                          );
                          return TextField(
                            controller: controller,
                            focusNode: focusNode,
                            decoration: const InputDecoration(
                              labelText:
                                  "Daire No (Örn: A yazın, liste çıksın)",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.home),
                            ),
                          );
                        },
                  ),
                  const SizedBox(height: 12),

                  // 2. AY SEÇİMİ (Değişince takvim de değişir)
                  DropdownButtonFormField<String>(
                    value: _secilenAy,
                    decoration: const InputDecoration(
                      labelText: "Aidat Ayı",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_month),
                    ),
                    items: _aylar.map((String ay) {
                      return DropdownMenuItem<String>(
                        value: ay,
                        child: Text(ay),
                      );
                    }).toList(),
                    onChanged: (String? yeniDeger) {
                      _secilenAy = yeniDeger!;
                      _tarihiOtomatikGuncelle(); // Tarihi otomatik güncelle
                    },
                  ),
                  const SizedBox(height: 12),

                  // 3. YIL SEÇİMİ (Değişince takvim de değişir)
                  DropdownButtonFormField<int>(
                    value: _secilenYil,
                    decoration: const InputDecoration(
                      labelText: "Aidat Yılı",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    items: _yillar.map((int yil) {
                      return DropdownMenuItem<int>(
                        value: yil,
                        child: Text(yil.toString()),
                      );
                    }).toList(),
                    onChanged: (int? yeniDeger) {
                      _secilenYil = yeniDeger!;
                      _tarihiOtomatikGuncelle(); // Tarihi otomatik güncelle
                    },
                  ),
                  const SizedBox(height: 12),

                  // 4. TUTAR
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
                  const SizedBox(height: 12),
                  // 5. SON ÖDEME TARİHİ (Otomatik senkronize olan kısım)
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.date_range,
                        color: Colors.blueGrey,
                      ),
                      title: const Text("Son Ödeme Tarihi"),
                      // Tarihi güncel olarak ekrana yazdırıyoruz
                      subtitle: Text(
                        "${_sonOdemeTarihi.day}/${_sonOdemeTarihi.month}/${_sonOdemeTarihi.year}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                          fontSize: 16,
                        ),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _tarihSec(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Değiştir"),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // KAYDET BUTONU
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_secilenDaire.isEmpty ||
                            _tutarController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Lütfen Daire No ve Tutar alanlarını doldurun!",
                              ),
                            ),
                          );
                          return;
                        }

                        Map<String, dynamic> yeniAidat = {
                          "DaireNo": _secilenDaire.trim().toUpperCase(),
                          "Ay": _secilenAy,
                          "Yil": _secilenYil,
                          "Tutar":
                              double.tryParse(_tutarController.text.trim()) ??
                              0.0,
                          "SonOdemeTarihi": _sonOdemeTarihi.toIso8601String(),
                          "OdendiMi": false,
                        };

                        bool basarili = await ApiService.aidatEkle(yeniAidat);

                        if (basarili) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Aidat başarıyla eklendi!"),
                            ),
                          );
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Aidat eklenirken hata oluştu!"),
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
                        "Aidatı Kaydet",
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
