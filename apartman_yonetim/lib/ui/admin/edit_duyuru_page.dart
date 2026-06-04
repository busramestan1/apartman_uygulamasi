import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EditDuyuruPage extends StatefulWidget {
  final Map<String, dynamic> duyuru;
  const EditDuyuruPage({super.key, required this.duyuru});

  @override
  State<EditDuyuruPage> createState() => _EditDuyuruPageState();
}

class _EditDuyuruPageState extends State<EditDuyuruPage> {
  late TextEditingController _baslikController;
  late TextEditingController _icerikController;

  late String _secilenHedefTip;
  final List<String> _hedefTipleri = ['Genel', 'Blok', 'Daire'];

  List<String> _kayitliDaireler = [];
  List<String> _kayitliBloklar = [];
  bool _sayfaYukleniyor = true;

  String? _secilenBlok;
  String _secilenDaire = "";

  @override
  void initState() {
    super.initState();
    _baslikController = TextEditingController(text: widget.duyuru['baslik']);
    _icerikController = TextEditingController(text: widget.duyuru['icerik']);

    _secilenHedefTip = widget.duyuru['hedefTip'] ?? 'Genel';
    if (_secilenHedefTip == 'Blok') {
      _secilenBlok = widget.duyuru['hedefDeger'];
    } else if (_secilenHedefTip == 'Daire') {
      _secilenDaire = widget.duyuru['hedefDeger'] ?? '';
    }

    _verileriCek();
  }

  Future<void> _verileriCek() async {
    var kullanicilar = await ApiService.kullanicilariGetir();
    if (kullanicilar != null) {
      List<String> daireler = kullanicilar
          .map((k) => k['daireNo'].toString())
          .toList();
      Set<String> bloklar = {};
      for (var daire in daireler) {
        if (daire.contains('-')) {
          bloklar.add(daire.split('-')[0].trim().toUpperCase());
        } else {
          String harfler = daire
              .replaceAll(RegExp(r'[^a-zA-Z]'), '')
              .toUpperCase();
          if (harfler.isNotEmpty) bloklar.add(harfler);
        }
      }

      if (_secilenBlok != null && !bloklar.contains(_secilenBlok)) {
        bloklar.add(_secilenBlok!);
      }

      setState(() {
        _kayitliDaireler = daireler;
        _kayitliBloklar = bloklar.toList()..sort();
        _sayfaYukleniyor = false;
      });
    } else {
      setState(() => _sayfaYukleniyor = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Duyuruyu Düzenle"),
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
                  const Icon(Icons.edit_note, size: 70, color: Colors.blueGrey),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    value: _secilenHedefTip,
                    decoration: const InputDecoration(
                      labelText: "Duyuruyu Kimler Görecek?",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.visibility),
                    ),
                    items: _hedefTipleri
                        .map(
                          (String tip) => DropdownMenuItem(
                            value: tip,
                            child: Text(
                              tip == 'Genel'
                                  ? 'Herkes (Genel Duyuru)'
                                  : 'Sadece Belirli $tip',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (String? yeniDeger) {
                      setState(() {
                        _secilenHedefTip = yeniDeger!;
                        _secilenBlok = null;
                        _secilenDaire = "";
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  if (_secilenHedefTip == 'Blok') ...[
                    DropdownButtonFormField<String>(
                      value: _secilenBlok,
                      decoration: const InputDecoration(
                        labelText: "Blok Seçin",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.domain),
                      ),
                      items: _kayitliBloklar
                          .map(
                            (String blok) => DropdownMenuItem(
                              value: blok,
                              child: Text("$blok Bloğu"),
                            ),
                          )
                          .toList(),
                      onChanged: (String? yeniDeger) =>
                          setState(() => _secilenBlok = yeniDeger),
                      hint: const Text("Listeden blok seçiniz"),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_secilenHedefTip == 'Daire') ...[
                    Autocomplete<String>(
                      initialValue: TextEditingValue(text: _secilenDaire),
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty)
                          return const Iterable<String>.empty();
                        return _kayitliDaireler.where(
                          (String option) => option.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          ),
                        );
                      },
                      onSelected: (String selection) =>
                          _secilenDaire = selection,
                      fieldViewBuilder:
                          (context, controller, focusNode, onEditingComplete) {
                            controller.addListener(
                              () => _secilenDaire = controller.text,
                            );
                            return TextField(
                              controller: controller,
                              focusNode: focusNode,
                              decoration: const InputDecoration(
                                labelText: "Daire Seçin veya Yazın",
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.home),
                              ),
                            );
                          },
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextField(
                    controller: _baslikController,
                    decoration: const InputDecoration(
                      labelText: "Duyuru Başlığı",
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.title),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _icerikController,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: "Duyuru İçeriği",
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_baslikController.text.isEmpty ||
                            _icerikController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Lütfen başlık ve içerik alanlarını doldurun!",
                              ),
                            ),
                          );
                          return;
                        }

                        String hedefDeger = 'Tümü';
                        if (_secilenHedefTip == 'Blok') {
                          if (_secilenBlok == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Lütfen bir blok seçin!"),
                              ),
                            );
                            return; // Hata düzeltildi
                          }
                          hedefDeger = _secilenBlok!;
                        } else if (_secilenHedefTip == 'Daire') {
                          if (_secilenDaire.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Lütfen bir daire seçin!"),
                              ),
                            );
                            return; // Hata düzeltildi
                          }
                          hedefDeger = _secilenDaire.toUpperCase();
                        }

                        Map<String, dynamic> guncelDuyuru = {
                          "Baslik": _baslikController.text.trim(),
                          "Icerik": _icerikController.text.trim(),
                          "HedefTip": _secilenHedefTip,
                          "HedefDeger": hedefDeger,
                        };

                        bool basarili = await ApiService.duyuruGuncelle(
                          widget.duyuru['duyuruID'],
                          guncelDuyuru,
                        );
                        if (basarili) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Duyuru başarıyla güncellendi!"),
                            ),
                          );
                          Navigator.pop(context, true);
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
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
