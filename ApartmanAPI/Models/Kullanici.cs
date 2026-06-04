using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace ApartmanAPI.Models
{
    [Table("Kullanicilar")]
    public class Kullanici
    {
        [Key]
        public int KullaniciID { get; set; }
        public string DaireNo { get; set; } = string.Empty;
        public string Sifre { get; set; } = string.Empty;
        public string? AdSoyad { get; set; }
        public string? Blok { get; set; }
        public bool? KiraciMi { get; set; }
        public string? Rol { get; set; }
    }
}