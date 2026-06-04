import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://localhost:5258/api/Auth";

  // 1. GİRİŞ YAPMA (LOGIN) FONKSİYONU
  static Future<Map<String, dynamic>?> login(
    String daireNo,
    String sifre,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"DaireNo": daireNo, "Sifre": sifre}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return null;
      }
    } catch (e) {
      print("Bağlantı hatası: $e");
      return null;
    }
  }

  // 2. YENİ KULLANICI EKLEME FONKSİYONU (YENİ EKLEDİĞİMİZ KISIM)
  static Future<bool> kullaniciEkle(Map<String, dynamic> yeniKullanici) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/kullanici-ekle'),
        headers: {
          "Content-Type": "application/json; charset=utf-8",
        }, // Türkçe karakter desteği için
        body: jsonEncode(yeniKullanici),
      );

      // Eğer API 200 (Başarılı) dönerse true, dönmezse false veriyoruz
      return response.statusCode == 200;
    } catch (e) {
      print("Bağlantı hatası: $e");
      return false;
    }
  }

  // 3. TÜM KULLANICILARI (KOMŞULARI) LİSTELEME FONKSİYONU
  static Future<List<dynamic>?> kullanicilariGetir() async {
    try {
      // Dikkat: Bu sefer Auth değil, Admin uç noktasına gidiyoruz
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/kullanicilar'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Liste olarak geri döndürüyoruz
      } else {
        return null;
      }
    } catch (e) {
      print("Bağlantı hatası: $e");
      return null;
    }
  }

  // 4. KULLANICI SİLME FONKSİYONU
  static Future<bool> kullaniciSil(String daireNo) async {
    try {
      // Daire numarasındaki olası boşluk/özel karakterleri internet adresine uygun hale getiriyoruz
      String guvenliDaireNo = Uri.encodeComponent(daireNo);

      final response = await http.delete(
        Uri.parse(
          'http://localhost:5258/api/Admin/kullanici-sil/$guvenliDaireNo',
        ),
      );

      // Hata anında konsolda ne olduğunu görmek için bir dedektif notu bırakıyoruz:
      print("SİLME CEVABI: ${response.statusCode} - ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("Silme hatası: $e");
      return false;
    }
  }

  // 5. KULLANICI GÜNCELLEME FONKSİYONU
  static Future<bool> kullaniciGuncelle(
    String daireNo,
    Map<String, dynamic> guncelVeri,
  ) async {
    try {
      final response = await http.put(
        Uri.parse(
          'http://localhost:5258/api/Admin/kullanici-guncelle/$daireNo',
        ),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(guncelVeri),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Güncelleme hatası: $e");
      return false;
    }
  }

  // 6. YENİ AİDAT EKLEME FONKSİYONU
  static Future<bool> aidatEkle(Map<String, dynamic> yeniAidat) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:5258/api/Admin/aidat-ekle'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniAidat),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Aidat ekleme hatası: $e");
      return false;
    }
  }

  // 7. AİDATLARI LİSTELEME FONKSİYONU
  static Future<List<dynamic>?> aidatlariGetir() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/aidatlar'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Aidat getirme hatası: $e");
      return null;
    }
  }

  // 8. AİDAT SİLME FONKSİYONU
  static Future<bool> aidatSil(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://localhost:5258/api/Admin/aidat-sil/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Aidat silme hatası: $e");
      return false;
    }
  }

  // 9. AİDAT GÜNCELLEME FONKSİYONU
  static Future<bool> aidatGuncelle(
    int id,
    Map<String, dynamic> guncelAidat,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:5258/api/Admin/aidat-guncelle/$id'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(guncelAidat),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Aidat güncelleme hatası: $e");
      return false;
    }
  }

  // 10. YENİ DUYURU EKLEME FONKSİYONU
  static Future<bool> duyuruEkle(Map<String, dynamic> yeniDuyuru) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:5258/api/Admin/duyuru-ekle'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniDuyuru),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Duyuru ekleme hatası: $e");
      return false;
    }
  }

  // 11. DUYURULARI LİSTELEME FONKSİYONU
  static Future<List<dynamic>?> duyurulariGetir() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/duyurular'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Duyuru getirme hatası: $e");
      return null;
    }
  }

  // 12. DUYURU SİLME FONKSİYONU
  static Future<bool> duyuruSil(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://localhost:5258/api/Admin/duyuru-sil/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Duyuru silme hatası: $e");
      return false;
    }
  }

  // 13. DUYURU GÜNCELLEME FONKSİYONU
  static Future<bool> duyuruGuncelle(
    int id,
    Map<String, dynamic> guncelDuyuru,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:5258/api/Admin/duyuru-guncelle/$id'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(guncelDuyuru),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Duyuru güncelleme hatası: $e");
      return false;
    }
  }

  // ==========================================
  //         BİNA FATURALARI (KURYELER)
  // ==========================================

  // 14. BİNA FATURASI EKLEME
  static Future<bool> binaFaturaEkle(Map<String, dynamic> yeniFatura) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:5258/api/Admin/bina-fatura-ekle'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniFatura),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Bina faturası ekleme hatası: $e");
      return false;
    }
  }

  // 15. BİNA FATURALARINI GETİRME
  static Future<List<dynamic>?> binaFaturalariGetir() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/bina-faturalari'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Bina faturaları getirme hatası: $e");
      return null;
    }
  }

  // 16. BİNA FATURASI SİLME
  static Future<bool> binaFaturaSil(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://localhost:5258/api/Admin/bina-fatura-sil/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Bina faturası silme hatası: $e");
      return false;
    }
  }

  // 17. BİNA FATURASI GÜNCELLEME
  static Future<bool> binaFaturaGuncelle(
    int id,
    Map<String, dynamic> guncelFatura,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:5258/api/Admin/bina-fatura-guncelle/$id'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(guncelFatura),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Bina faturası güncelleme hatası: $e");
      return false;
    }
  }

  // ==========================================
  //      KULLANICI (DAİRE) FATURALARI
  // ==========================================

  // 18. DAİRE FATURASI EKLEME
  static Future<bool> kullaniciFaturaEkle(
    Map<String, dynamic> yeniFatura,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:5258/api/Admin/kullanici-fatura-ekle'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniFatura),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Daire faturası ekleme hatası: $e");
      return false;
    }
  }

  // 19. DAİRE FATURALARINI GETİRME
  static Future<List<dynamic>?> kullaniciFaturalariGetir() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/kullanici-faturalari'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Daire faturaları getirme hatası: $e");
      return null;
    }
  }

  // 20. DAİRE FATURASI SİLME
  static Future<bool> kullaniciFaturaSil(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://localhost:5258/api/Admin/kullanici-fatura-sil/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Daire faturası silme hatası: $e");
      return false;
    }
  }

  // 21. DAİRE FATURASI GÜNCELLEME
  static Future<bool> kullaniciFaturaGuncelle(
    int id,
    Map<String, dynamic> guncelFatura,
  ) async {
    try {
      final response = await http.put(
        Uri.parse(
          'http://localhost:5258/api/Admin/kullanici-fatura-guncelle/$id',
        ),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(guncelFatura),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Daire faturası güncelleme hatası: $e");
      return false;
    }
  }

  // ==========================================
  //         GÜVENLİK KAMERALARI
  // ==========================================

  static Future<List<dynamic>?> kameralariGetir() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/kameralar'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Kameraları getirme hatası: $e");
      return null;
    }
  }

  // 24. YENİ KAMERA EKLEME
  static Future<bool> kameraEkle(Map<String, dynamic> yeniKamera) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:5258/api/Admin/kamera-ekle'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniKamera),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Kamera ekleme hatası: $e");
      return false;
    }
  }

  // 25. KAMERA SİLME
  static Future<bool> kameraSil(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://localhost:5258/api/Admin/kamera-sil/$id'),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Kamera silme hatası: $e");
      return false;
    }
  }

  // 26. KAMERA GÜNCELLEME
  static Future<bool> kameraGuncelle(
    int id,
    Map<String, dynamic> guncelKamera,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:5258/api/Admin/kamera-guncelle/$id'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(guncelKamera),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Kamera güncelleme hatası: $e");
      return false;
    }
  }

  // ==========================================
  //            KULLANICI PANELİ İŞLEMLERİ
  // ==========================================

  // KULLANICI AD SOYAD GÜNCELLEME
  static Future<bool> updateProfileName(int id, String yeniAdSoyad) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:5258/api/UserPanel/UpdateProfileName/$id'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniAdSoyad),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Profil güncelleme hatası: $e");
      return false;
    }
  }

  // KULLANICIYA ÖZEL AİDATLARI GETİRME
  static Future<List<dynamic>> getUserDues(String daireNo) async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/UserPanel/GetMyDues/$daireNo'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
      return []; // Hata durumunda boş liste dön ki uygulama çökmesin
    } catch (e) {
      print("Aidat getirme hatası: $e");
      return [];
    }
  }

  // KULLANICIYA ÖZEL DUYURULARI GETİRME
  static Future<List<dynamic>> getUserAnnouncements(
    String blok,
    String daireNo,
  ) async {
    try {
      // Boşlukları ve özel karakterleri URL için güvenli hale getiriyoruz
      String encodedBlok = Uri.encodeComponent(blok);
      String encodedDaire = Uri.encodeComponent(daireNo);

      final response = await http.get(
        Uri.parse(
          'http://localhost:5258/api/UserPanel/GetMyAnnouncements/$encodedBlok/$encodedDaire',
        ),
      );

      print("Duyuru API Durumu: ${response.statusCode}"); // Debug için
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
      return [];
    } catch (e) {
      print("Duyuru getirme hatası: $e");
      return [];
    }
  }

  // KULLANICIYA ÖZEL FATURALARI GETİRME
  static Future<List<dynamic>> getUserInvoices(String daireNo) async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/UserPanel/GetMyInvoices/$daireNo'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
      return [];
    } catch (e) {
      print("Fatura getirme hatası: $e");
      return [];
    }
  }

  // YÖNETİCİ VE BANKA BİLGİLERİNİ GETİRME
  static Future<Map<String, dynamic>?> getManagementContact() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/UserPanel/GetManagementContact'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Yönetici bilgisi getirme hatası: $e");
      return null;
    }
  }

  // 27. YÖNETİCİNİN SAKİN BİLGİSİNİ GETİR (ARAYÜZ GEÇİŞİ İÇİN)
  static Future<Map<String, dynamic>?> yoneticiSakinBilgisiGetir() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/yonetici-sakin-bilgisi'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print("Yönetici sakin bilgisi çekme hatası: $e");
      return null;
    }
  }

  // 29. YÖNETİCİ VE BANKA BİLGİLERİNİ GÜNCELLE
  static Future<bool> yoneticiBilgisiGuncelle(
    Map<String, dynamic> yeniBilgiler,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('http://localhost:5258/api/Admin/yonetici-bilgisi-guncelle'),
        headers: {"Content-Type": "application/json; charset=utf-8"},
        body: jsonEncode(yeniBilgiler),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Yönetici bilgisi güncelleme hatası: $e");
      return false;
    }
  }

  // BİNA GENEL FATURALARINI GETİRME (ORTAK GİDERLER)
  static Future<List<dynamic>> getBinaFaturalari() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:5258/api/Admin/bina-faturalari'),
      );
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
      return [];
    } catch (e) {
      print("Bina faturaları getirme hatası: $e");
      return [];
    }
  }
  
}
