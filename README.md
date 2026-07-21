<img width="253" height="571" alt="Ekran görüntüsü 2026-03-26 110120" src="https://github.com/user-attachments/assets/b9839e66-9da1-4337-8e34-dd476744957d" />
<img width="254" height="563" alt="Ekran görüntüsü 2026-03-26 110002" src="https://github.com/user-attachments/assets/c47a958e-cfff-42e5-a08d-639ed3191ae6" />
<img width="259" height="570" alt="Ekran görüntüsü 2026-03-26 105934" src="https://github.com/user-attachments/assets/79768705-9340-4b2e-b558-1c96a3909c14" />
<img width="262" height="575" alt="Ekran görüntüsü 2026-03-26 105800" src="https://github.com/user-attachments/assets/05ba41c7-b2b7-4207-85b3-cd1650a18ef3" />
<img width="259" height="575" alt="Ekran görüntüsü 2026-03-26 105631" src="https://github.com/user-attachments/assets/af1671ea-5971-4ffe-902a-c18999c355be" />

# 🏢 Apartman & Site Yönetim Sistemi

Bu proje, apartman ve site yönetimini dijitalleştirmek, yöneticiler ile daire sakinleri arasındaki iletişimi güçlendirmek ve finansal takibi kolaylaştırmak amacıyla geliştirilmiş tam kapsamlı bir mobil uygulama ve API sistemidir.

Başlangıçta .NET (C#) ile geliştirilen arka plan servisi, yüksek performans ve modern mimari hedeflenerek tamamen **Python (FastAPI)** altyapısına taşınmış, mobil arayüz ise **Flutter** ile tasarlanmıştır.

## ✨ Öne Çıkan Özellikler

Uygulama temel olarak iki farklı kullanıcı rolüne (Yönetici ve Sakin) hizmet etmektedir:

### 👑 Yönetici (Admin) Paneli
* **Kullanıcı Yönetimi:** Daire sakinleri ekleme, silme, güncelleme ve rol atama (Admin/Sakin).
* **Finansal İşlemler:** Dairelere özel aidat ve fatura atama, bina ortak gider faturalarını (Kurye, Elektrik vb.) kayıt altına alma.
* **Duyuru Sistemi:** Tüm siteye, belirli bir bloğa veya spesifik bir daireye özel duyuru yayınlama.
* **Güvenlik Kameraları:** Site kameralarının RTSP linklerini sisteme ekleyip yönetebilme.
* **Yönetici Bilgileri:** Daire sakinlerinin görebileceği IBAN, Banka ve İletişim bilgilerini güncelleme.

### 🏠 Daire Sakini (User) Paneli
* **Kişisel Finans:** Kendi dairesine ait aidat ve faturaları, geçmişe dönük ödeme durumlarını görüntüleme.
* **Duyuru Takibi:** Yönetim tarafından paylaşılan genel veya dairesine özel duyuruları okuma.
* **İletişim:** Yönetici iletişim bilgilerine ve IBAN numarasına kolayca erişme.
* **Profil Yönetimi:** Şifre güvenliği ve kişisel bilgilerini düzenleme.

---

## 🛠️ Kullanılan Teknolojiler

**Mobil Uygulama (Frontend):**
* [Flutter](https://flutter.dev/) - Çapraz platform UI kütüphanesi
* [Dart](https://dart.dev/) - Programlama dili
* `http` - API haberleşmesi

**Arka Plan (Backend):**
* [Python 3.11+](https://www.python.org/)
* [FastAPI](https://fastapi.tiangolo.com/) - Hızlı ve modern web framework
* [SQLAlchemy](https://www.sqlalchemy.org/) - ORM veritabanı yönetimi
* [Uvicorn](https://www.uvicorn.org/) - ASGI sunucu
* `bcrypt` - Güvenli şifre hashleme

**Veritabanı:**
* Microsoft SQL Server (MSSQL)

---

## 🚀 Kurulum ve Çalıştırma

Projeyi kendi bilgisayarınızda çalıştırmak için aşağıdaki adımları izleyebilirsiniz.

### 1. Veritabanı (MSSQL) Kurulumu
1. SQL Server Management Studio'yu (SSMS) açın ve yeni bir veritabanı oluşturun (Örn: `ApartmanDB`).
2. API projesindeki `database.py` dosyasını açıp MSSQL bağlantı cümlenizi (`DATABASE_URL`) kendi sunucunuza göre güncelleyin.
*(SQLAlchemy ve FastAPI, uygulama ilk çalıştığında tüm tabloları otomatik olarak oluşturacaktır).*

### 2. Backend (FastAPI) Kurulumu
Projeyi klonladıktan sonra API klasörüne gidin ve gerekli Python kütüphanelerini yükleyin:

```bash
cd apartman_api_python
pip install fastapi uvicorn sqlalchemy pyodbc pydantic bcrypt
Sunucuyu başlatmak için:

Bash
uvicorn main:app --reload
(Sunucu varsayılan olarak http://127.0.0.1:8000 adresinde çalışacaktır. API dökümantasyonunu görmek için tarayıcıda http://127.0.0.1:8000/docs adresine gidebilirsiniz).

3. Frontend (Flutter) Kurulumu
Flutter klasörüne gidin ve bağımlılıkları indirin:

Bash
cd flutter_apartman_app
flutter pub get
Projeyi emülatörde veya tarayıcıda başlatın:

Bash
flutter run
Not: Eğer Android emülatör kullanıyorsanız, api_service.dart içindeki API URL'sini 10.0.2.2:8000 olarak, Web kullanıyorsanız 127.0.0.1:8000 olarak ayarladığınızdan emin olun.

🔒 Güvenlik Notları
Kullanıcı şifreleri veritabanında düz metin olarak (plain-text) tutulmamaktadır. Tüm şifreler bcrypt algoritması ile şifrelenerek saklanmaktadır.

Web tarayıcısı (Chrome) testleri için FastAPI tarafında CORSMiddleware yapılandırılmıştır.


