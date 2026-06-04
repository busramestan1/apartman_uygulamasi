using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace ApartmanAPI.Models
{

    // 4. KULLANICI ÖZEL FATURALARI TABLOSU
    [Table("KullaniciFaturalari")]
    public class KullaniciFaturasi
    {
        [Key]
        public int FaturaID { get; set; }
        public string DaireNo { get; set; } = string.Empty;
        public string? Tur { get; set; }
        public decimal Tutar { get; set; }
        public DateTime FaturaTarihi { get; set; }
        public DateTime SonOdemeTarihi { get; set; }

        // ŞU YENİ SATIRI EKLE:
        public bool OdendiMi { get; set; }
    }

    // 1. AİDATLAR TABLOSU
    [Table("Aidatlar")]
    public class Aidat
    {
        [Key]
        public int AidatID { get; set; }
        public string DaireNo { get; set; } = string.Empty;
        public string? Ay { get; set; }
        public int Yil { get; set; }
        public decimal Tutar { get; set; }
        public DateTime SonOdemeTarihi { get; set; }
        public bool OdendiMi { get; set; }
        public DateTime? OdemeTarihi { get; set; }
    }

    // 2. DUYURULAR TABLOSU
    [Table("Duyurular")]
    public class Duyuru
    {
        [Key]
        public int DuyuruID { get; set; }
        public string? Baslik { get; set; }
        public string? Icerik { get; set; }
        public string? HedefTip { get; set; }
        public string? HedefDeger { get; set; }
        public DateTime OlusturmaTarihi { get; set; } = DateTime.Now;
    }

    // 3. BİNA FATURALARI TABLOSU
    [Table("BinaFaturalari")]
    public class BinaFaturasi
    {
        [Key]
        public int FaturaID { get; set; }
        public string? Baslik { get; set; }
        public string? Tur { get; set; }
        public decimal Tutar { get; set; }
        public DateTime FaturaTarihi { get; set; }
        public DateTime SonOdemeTarihi { get; set; }
    }


    // 5. YÖNETİCİ BİLGİLERİ TABLOSU
    [Table("YoneticiBilgileri")]
    public class YoneticiBilgisi
    {
        [Key]
        public int YoneticiID { get; set; }
        public string? AdSoyad { get; set; }
        public string? Telefon { get; set; }
        public string? BankaAd { get; set; }
        public string? HesapAd { get; set; }
        public string? HesapNo { get; set; }
        public string? Iban { get; set; }
    }

    [Table("Kameralar")]
    public class Kamera
    {
        [Key]
        public int KameraID { get; set; }
        public string KameraAdi { get; set; } = string.Empty; // Örn: Otopark, Lobi
        public string RtspLinki { get; set; } = string.Empty; // İleride buraya rtsp://... linkini yapıştıracağız
        public bool AktifMi { get; set; } = true;
    }



}