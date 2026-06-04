import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';

class YoneticiBilgiPage extends StatefulWidget {
  const YoneticiBilgiPage({super.key});

  @override
  State<YoneticiBilgiPage> createState() => _YoneticiBilgiPageState();
}

class _YoneticiBilgiPageState extends State<YoneticiBilgiPage> {
  final TextEditingController _adSoyadController = TextEditingController();
  final TextEditingController _telefonController = TextEditingController();
  final TextEditingController _bankaAdController = TextEditingController();
  final TextEditingController _hesapAdController = TextEditingController();
  final TextEditingController _hesapNoController = TextEditingController();
  final TextEditingController _ibanController = TextEditingController();

  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _bilgileriGetir();
  }

  // 1. VERİTABANINDAN MEVCUT BİLGİLERİ ÇEKME (Senin var olan API metodun)
  Future<void> _bilgileriGetir() async {
    var bilgiler = await ApiService.getManagementContact();
    
    if (bilgiler != null && mounted) {
      setState(() {
        _adSoyadController.text = bilgiler['adSoyad'] ?? '';
        _bankaAdController.text = bilgiler['bankaAd'] ?? '';
        _hesapAdController.text = bilgiler['hesapAd'] ?? '';
        _hesapNoController.text = bilgiler['hesapNo'] ?? '';

        // TELEFON: Başında '0' varsa temizleyelim ki prefix ile çakışmasın
        String tel = bilgiler['telefon'] ?? '';
        if (tel.startsWith('0')) tel = tel.substring(1);
        _telefonController.text = tel;

        // IBAN: Başında 'TR' varsa temizleyelim ki prefix ile çakışmasın
        String iban = bilgiler['iban'] ?? '';
        if (iban.toUpperCase().startsWith('TR')) iban = iban.substring(2);
        _ibanController.text = iban;
      });
    }
    setState(() => _yukleniyor = false);
  }

  // 2. BİLGİLERİ VERİTABANINA KAYDETME / GÜNCELLEME
  Future<void> _bilgileriKaydet() async {
    // Tasarımda prefix olarak TR ve 0 koyduğumuz için kaydederken onları ekleyip yolluyoruz
    Map<String, dynamic> guncelBilgi = {
      "AdSoyad": _adSoyadController.text.trim(),
      "Telefon": "0${_telefonController.text.trim()}",
      "BankaAd": _bankaAdController.text.trim(),
      "HesapAd": _hesapAdController.text.trim(),
      "HesapNo": _hesapNoController.text.trim(),
      "Iban": "TR${_ibanController.text.trim()}"
    };

    bool basarili = await ApiService.yoneticiBilgisiGuncelle(guncelBilgi);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(basarili ? "Bilgiler başarıyla güncellendi! ✅" : "Güncelleme başarısız oldu! ❌"),
          backgroundColor: basarili ? Colors.green : Colors.red,
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yönetici ve IBAN Bilgileri"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _yukleniyor 
        ? const Center(child: CircularProgressIndicator(color: Colors.blueGrey))
        : Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                const Icon(Icons.account_balance, size: 80, color: Colors.blueGrey),
                const SizedBox(height: 10),
                const Text(
                  "Sakinlerin uygulamasında görünecek olan ödeme ve iletişim bilgilerini buradan güncelleyebilirsiniz.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 30),
                
                TextField(controller: _adSoyadController, decoration: const InputDecoration(labelText: "Yönetici Adı Soyadı", prefixIcon: Icon(Icons.person), border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(
                  controller: _telefonController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 10,
                  decoration: const InputDecoration(labelText: "İletişim Numarası", prefixIcon: Icon(Icons.phone), prefixText: "0 ", prefixStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),
                TextField(controller: _bankaAdController, decoration: const InputDecoration(labelText: "Banka Adı (Örn: Ziraat Bankası)", prefixIcon: Icon(Icons.account_balance_wallet), border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(controller: _hesapAdController, decoration: const InputDecoration(labelText: "Hesap Adı (Kimin Adına)", prefixIcon: Icon(Icons.badge), border: OutlineInputBorder())),
                const SizedBox(height: 15),
                TextField(
                  controller: _hesapNoController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: "Hesap Numarası", prefixIcon: Icon(Icons.numbers), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _ibanController,
                  keyboardType: TextInputType.number, 
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly], 
                  maxLength: 24, 
                  decoration: const InputDecoration(labelText: "IBAN Numarası", prefixIcon: Icon(Icons.credit_card), prefixText: "TR", prefixStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87), border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  icon: const Icon(Icons.save),
                  label: const Text("Bilgileri Güncelle / Kaydet"),
                  onPressed: _bilgileriKaydet, // Tıklandığında veritabanına yollar
                ),
              ],
            ),
          ),
    );
  }
}