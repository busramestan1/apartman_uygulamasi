using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ApartmanAPI.Data;
using ApartmanAPI.Models;

namespace ApartmanAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AdminController : ControllerBase
    {
        private readonly AppDbContext _context;

        public AdminController(AppDbContext context)
        {
            _context = context;
        }

        // 1. TÜM KULLANICILARI (DAİRELERİ) LİSTELEME
        [HttpGet("kullanicilar")]
        public async Task<IActionResult> KullanicilariGetir()
        {
            var kullanicilar = await _context.Kullanicilar.ToListAsync();
            return Ok(kullanicilar);
        }

        // 2. YENİ AİDAT EKLEME
        [HttpPost("aidat-ekle")]
        public async Task<IActionResult> AidatEkle([FromBody] Aidat yeniAidat)
        {
            _context.Aidatlar.Add(yeniAidat);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Aidat başarıyla eklendi!" });
        }




        // 5. KULLANICI SİLME (Daire Numarasına Göre)
        [HttpDelete("kullanici-sil/{daireNo}")]
        public async Task<IActionResult> KullaniciSil(string daireNo)
        {
            var kullanici = await _context.Kullanicilar.FirstOrDefaultAsync(k => k.DaireNo == daireNo);
            if (kullanici == null) return NotFound(new { mesaj = "Kullanıcı bulunamadı!" });

            _context.Kullanicilar.Remove(kullanici);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Kullanıcı başarıyla silindi!" });
        }

        // 6. KULLANICI GÜNCELLEME (Eski Daire Numarasına Göre)
        [HttpPut("kullanici-guncelle/{eskiDaireNo}")]
        public async Task<IActionResult> KullaniciGuncelle(string eskiDaireNo, [FromBody] Kullanici guncelKullanici)
        {
            // 1. Önce kişiyi eski daire numarasıyla buluyoruz
            var kullanici = await _context.Kullanicilar.FirstOrDefaultAsync(k => k.DaireNo == eskiDaireNo);
            if (kullanici == null) return NotFound(new { mesaj = "Kullanıcı bulunamadı!" });

            // 2. Eğer yönetici daire numarasını değiştirmek istediyse:
            if (eskiDaireNo != guncelKullanici.DaireNo)
            {
                // Yeni yazılan daire numarası başkası tarafından kullanılıyor mu diye bakıyoruz
                var daireDoluMu = await _context.Kullanicilar.AnyAsync(k => k.DaireNo == guncelKullanici.DaireNo);
                if (daireDoluMu) return BadRequest(new { mesaj = "Hata: Bu daire numarası zaten başka birine ait!" });

                // Boşsa daire numarasını güncelliyoruz
                kullanici.DaireNo = guncelKullanici.DaireNo;
            }

            // 3. Diğer alanları güncelliyoruz
            kullanici.AdSoyad = guncelKullanici.AdSoyad;
            kullanici.Blok = guncelKullanici.Blok;
            kullanici.KiraciMi = guncelKullanici.KiraciMi;
            kullanici.Rol = guncelKullanici.Rol;

            // 4. Şifre boş değilse onu da güncelliyoruz
            if (!string.IsNullOrEmpty(guncelKullanici.Sifre))
            {
                kullanici.Sifre = BCrypt.Net.BCrypt.HashPassword(guncelKullanici.Sifre);
            }

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Kullanıcı başarıyla güncellendi!" });
        }



        // 7. TÜM AİDATLARI LİSTELEME
        [HttpGet("aidatlar")]
        public async Task<IActionResult> AidatlariGetir()
        {
            // Veritabanındaki tüm aidatları liste halinde getirir
            var aidatlar = await _context.Aidatlar.ToListAsync();
            return Ok(aidatlar);
        }

        // 8. AİDAT SİLME (Aidat ID'sine Göre)
        [HttpDelete("aidat-sil/{id}")]
        public async Task<IActionResult> AidatSil(int id)
        {
            var aidat = await _context.Aidatlar.FindAsync(id);
            if (aidat == null) return NotFound(new { mesaj = "Aidat bulunamadı!" });

            _context.Aidatlar.Remove(aidat);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Aidat başarıyla silindi!" });
        }

        // 9. AİDAT GÜNCELLEME (Ödendi İşaretleme veya Düzeltme İçin)
        [HttpPut("aidat-guncelle/{id}")]
        public async Task<IActionResult> AidatGuncelle(int id, [FromBody] Aidat guncelAidat)
        {
            var aidat = await _context.Aidatlar.FindAsync(id);
            if (aidat == null) return NotFound(new { mesaj = "Aidat bulunamadı!" });

            // Aidatın tüm bilgilerini güncelliyoruz
            aidat.DaireNo = guncelAidat.DaireNo;
            aidat.Ay = guncelAidat.Ay;
            aidat.Yil = guncelAidat.Yil;
            aidat.Tutar = guncelAidat.Tutar;
            aidat.SonOdemeTarihi = guncelAidat.SonOdemeTarihi;
            aidat.OdendiMi = guncelAidat.OdendiMi;

            // Eğer "Ödendi" olarak işaretlendiyse, ödeme tarihini şu anki zaman yapalım
            if (guncelAidat.OdendiMi && aidat.OdemeTarihi == null)
            {
                aidat.OdemeTarihi = DateTime.Now;
            }
            else if (!guncelAidat.OdendiMi) // Eğer yanlışlıkla ödendi yapılıp geri alındıysa
            {
                aidat.OdemeTarihi = null;
            }

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Aidat başarıyla güncellendi!" });
        }

        // 10. YENİ DUYURU EKLEME
        [HttpPost("duyuru-ekle")]
        public async Task<IActionResult> DuyuruEkle([FromBody] Duyuru yeniDuyuru)
        {
            yeniDuyuru.OlusturmaTarihi = DateTime.Now; // Eklenme anını sisteme otomatik yazdırıyoruz

            _context.Duyurular.Add(yeniDuyuru);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Duyuru başarıyla yayınlandı!" });
        }

        // 11. DUYURULARI LİSTELEME
        [HttpGet("duyurular")]
        public async Task<IActionResult> DuyurulariGetir()
        {
            // En yeni duyurular en üstte görünsün diye tarihe göre tersten (Descending) sıralıyoruz
            var duyurular = await _context.Duyurular.OrderByDescending(d => d.OlusturmaTarihi).ToListAsync();
            return Ok(duyurular);
        }

        // 12. DUYURU SİLME
        [HttpDelete("duyuru-sil/{id}")]
        public async Task<IActionResult> DuyuruSil(int id)
        {
            var duyuru = await _context.Duyurular.FindAsync(id);
            if (duyuru == null) return NotFound(new { mesaj = "Duyuru bulunamadı!" });

            _context.Duyurular.Remove(duyuru);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Duyuru başarıyla silindi!" });
        }

        // 13. DUYURU GÜNCELLEME
        [HttpPut("duyuru-guncelle/{id}")]
        public async Task<IActionResult> DuyuruGuncelle(int id, [FromBody] Duyuru guncelDuyuru)
        {
            var duyuru = await _context.Duyurular.FindAsync(id);
            if (duyuru == null) return NotFound(new { mesaj = "Duyuru bulunamadı!" });

            // Sadece değişen metinleri ve hedefleri güncelliyoruz (Yayınlanma tarihini orijinal bırakıyoruz)
            duyuru.Baslik = guncelDuyuru.Baslik;
            duyuru.Icerik = guncelDuyuru.Icerik;
            duyuru.HedefTip = guncelDuyuru.HedefTip;
            duyuru.HedefDeger = guncelDuyuru.HedefDeger;

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Duyuru başarıyla güncellendi!" });
        }

        // ==========================================
        //         BİNA FATURALARI YÖNETİMİ
        // ==========================================

        // 14. BİNA FATURASI EKLEME
        [HttpPost("bina-fatura-ekle")]
        public async Task<IActionResult> BinaFaturaEkle([FromBody] BinaFaturasi yeniFatura)
        {
            _context.BinaFaturalari.Add(yeniFatura);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Bina faturası başarıyla eklendi!" });
        }

        // 15. BİNA FATURALARINI LİSTELEME
        [HttpGet("bina-faturalari")]
        public async Task<IActionResult> BinaFaturalariGetir()
        {
            // En yakın son ödeme tarihi olanlar en üstte görünsün diye sıralıyoruz
            var faturalar = await _context.BinaFaturalari.OrderBy(f => f.SonOdemeTarihi).ToListAsync();
            return Ok(faturalar);
        }

        // 16. BİNA FATURASI SİLME
        [HttpDelete("bina-fatura-sil/{id}")]
        public async Task<IActionResult> BinaFaturaSil(int id)
        {
            var fatura = await _context.BinaFaturalari.FindAsync(id);
            if (fatura == null) return NotFound(new { mesaj = "Fatura bulunamadı!" });

            _context.BinaFaturalari.Remove(fatura);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Fatura başarıyla silindi!" });
        }

        // 17. BİNA FATURASI GÜNCELLEME
        [HttpPut("bina-fatura-guncelle/{id}")]
        public async Task<IActionResult> BinaFaturaGuncelle(int id, [FromBody] BinaFaturasi guncelFatura)
        {
            var fatura = await _context.BinaFaturalari.FindAsync(id);
            if (fatura == null) return NotFound(new { mesaj = "Fatura bulunamadı!" });

            fatura.Baslik = guncelFatura.Baslik;
            fatura.Tur = guncelFatura.Tur;
            fatura.Tutar = guncelFatura.Tutar;
            fatura.FaturaTarihi = guncelFatura.FaturaTarihi;
            fatura.SonOdemeTarihi = guncelFatura.SonOdemeTarihi;

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Fatura başarıyla güncellendi!" });
        }

        // ==========================================
        //         KULLANICI (DAİRE ÖZEL) FATURALARI
        // ==========================================

        // 18. DAİREYE ÖZEL FATURA EKLEME
        [HttpPost("kullanici-fatura-ekle")]
        public async Task<IActionResult> KullaniciFaturaEkle([FromBody] KullaniciFaturasi yeniFatura)
        {
            _context.KullaniciFaturalari.Add(yeniFatura);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Daire faturası başarıyla eklendi!" });
        }

        // 19. DAİRE FATURALARINI LİSTELEME
        [HttpGet("kullanici-faturalari")]
        public async Task<IActionResult> KullaniciFaturalariGetir()
        {
            // Yeni kesilen faturalar en üstte görünsün
            var faturalar = await _context.KullaniciFaturalari.OrderByDescending(f => f.FaturaTarihi).ToListAsync();
            return Ok(faturalar);
        }

        // 20. DAİRE FATURASI SİLME
        [HttpDelete("kullanici-fatura-sil/{id}")]
        public async Task<IActionResult> KullaniciFaturaSil(int id)
        {
            var fatura = await _context.KullaniciFaturalari.FindAsync(id);
            if (fatura == null) return NotFound(new { mesaj = "Fatura bulunamadı!" });

            _context.KullaniciFaturalari.Remove(fatura);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Fatura başarıyla silindi!" });
        }

        // 21. DAİRE FATURASI GÜNCELLEME
        [HttpPut("kullanici-fatura-guncelle/{id}")]
        public async Task<IActionResult> KullaniciFaturaGuncelle(int id, [FromBody] KullaniciFaturasi guncelFatura)
        {
            var fatura = await _context.KullaniciFaturalari.FindAsync(id);
            if (fatura == null) return NotFound(new { mesaj = "Fatura bulunamadı!" });

            fatura.DaireNo = guncelFatura.DaireNo;
            fatura.Tur = guncelFatura.Tur;
            fatura.Tutar = guncelFatura.Tutar;
            fatura.FaturaTarihi = guncelFatura.FaturaTarihi;
            fatura.SonOdemeTarihi = guncelFatura.SonOdemeTarihi;

            // İŞTE SİHİRLİ VE EKSİK OLAN SATIR BURASI:
            fatura.OdendiMi = guncelFatura.OdendiMi;

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Fatura başarıyla güncellendi!" });
        }

        // ==========================================
        //         GÜVENLİK KAMERALARI
        // ==========================================

        // 22. KAMERALARI LİSTELE VE FLUTTER'A GÖNDER
        [HttpGet("kameralar")]
        public async Task<IActionResult> KameralariGetir()
        {
            var kameralar = await _context.Kameralar.ToListAsync();
            return Ok(kameralar);
        }

        // 23. (İLERİSİ İÇİN) YENİ KAMERA EKLE
        [HttpPost("kamera-ekle")]
        public async Task<IActionResult> KameraEkle([FromBody] Kamera yeniKamera)
        {
            _context.Kameralar.Add(yeniKamera);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Kamera başarıyla eklendi!" });
        }

        // 24. KAMERA SİLME
        [HttpDelete("kamera-sil/{id}")]
        public async Task<IActionResult> KameraSil(int id)
        {
            var kamera = await _context.Kameralar.FindAsync(id);
            if (kamera == null) return NotFound(new { mesaj = "Kamera bulunamadı!" });

            _context.Kameralar.Remove(kamera);
            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Kamera başarıyla silindi!" });
        }

        // 25. KAMERA GÜNCELLEME
        [HttpPut("kamera-guncelle/{id}")]
        public async Task<IActionResult> KameraGuncelle(int id, [FromBody] Kamera guncelKamera)
        {
            var kamera = await _context.Kameralar.FindAsync(id);
            if (kamera == null) return NotFound(new { mesaj = "Kamera bulunamadı!" });

            kamera.KameraAdi = guncelKamera.KameraAdi;
            kamera.RtspLinki = guncelKamera.RtspLinki;
            kamera.AktifMi = guncelKamera.AktifMi;

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Kamera başarıyla güncellendi!" });
        }
        // 27. YÖNETİCİNİN SAKİN (KULLANICI) BİLGİLERİNİ GETİR
        [HttpGet("yonetici-sakin-bilgisi")]
        public async Task<IActionResult> YoneticiSakinBilgisiGetir()
        {
            // Veritabanında Rolü "Yönetici" veya "Admin" olan ilk kullanıcıyı bulur
            var yoneticiKullanici = await _context.Kullanicilar
                .FirstOrDefaultAsync(k => k.Rol == "Yönetici" || k.Rol == "Admin");

            if (yoneticiKullanici == null)
                return NotFound(new { mesaj = "Yönetici hesabı bulunamadı!" });

            return Ok(yoneticiKullanici);
        }

        // ==========================================
        //         YÖNETİCİ VE BANKA BİLGİLERİ
        // ==========================================

        // 28. MEVCUT BİLGİLERİ GETİR
        [HttpGet("yonetici-bilgisi")]
        public async Task<IActionResult> YoneticiBilgisiGetir()
        {
            // Veritabanındaki ilk ve tek satırı getirir
            var bilgi = await _context.YoneticiBilgileri.FirstOrDefaultAsync();
            return Ok(bilgi);
        }

        // 29. BİLGİLERİ GÜNCELLE VEYA İLK KEZ KAYDET
        [HttpPut("yonetici-bilgisi-guncelle")]
        public async Task<IActionResult> YoneticiBilgisiGuncelle([FromBody] YoneticiBilgisi yeniBilgi)
        {
            var mevcut = await _context.YoneticiBilgileri.FirstOrDefaultAsync();

            if (mevcut == null)
            {
                // Eğer tablo boşsa yeni kayıt oluşturur
                _context.YoneticiBilgileri.Add(yeniBilgi);
            }
            else
            {
                // Mevcut kaydı günceller
                mevcut.AdSoyad = yeniBilgi.AdSoyad;
                mevcut.Telefon = yeniBilgi.Telefon;
                mevcut.BankaAd = yeniBilgi.BankaAd;
                mevcut.HesapAd = yeniBilgi.HesapAd;
                mevcut.HesapNo = yeniBilgi.HesapNo;
                mevcut.Iban = yeniBilgi.Iban;
            }

            await _context.SaveChangesAsync();
            return Ok(new { mesaj = "Yönetici ve banka bilgileri başarıyla güncellendi!" });
        }


    }

}