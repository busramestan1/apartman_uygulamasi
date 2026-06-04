using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ApartmanAPI.Data;
using ApartmanAPI.Models;

namespace ApartmanAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private readonly AppDbContext _context;

        public AuthController(AppDbContext context)
        {
            _context = context;
        }

        // 1. GÜVENLİ GİRİŞ (LOGIN) İŞLEMİ
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginIstegi istek)
        {
            // Önce sadece DaireNo ile kullanıcıyı buluyoruz
            var kullanici = await _context.Kullanicilar
                .FirstOrDefaultAsync(k => k.DaireNo == istek.DaireNo);

            // Kullanıcı yoksa VEYA gönderilen şifrenin hash'i veritabanındaki ile eşleşmiyorsa hata dön
            if (kullanici == null || !BCrypt.Net.BCrypt.Verify(istek.Sifre, kullanici.Sifre))
            {
                return Unauthorized(new { mesaj = "Daire No veya Şifre hatalı!" });
            }

            return Ok(kullanici);
        }

        // 2. YENİ KULLANICI EKLEME (ŞİFREYİ HASHLEYEREK KAYDEDER)
        [HttpPost("kullanici-ekle")]
        public async Task<IActionResult> KullaniciEkle([FromBody] Kullanici yeniKullanici)
        {
            // Aynı daire numarası var mı kontrolü
            var varMi = await _context.Kullanicilar.AnyAsync(k => k.DaireNo == yeniKullanici.DaireNo);
            if (varMi) return BadRequest(new { mesaj = "Bu daire numarası zaten kayıtlı!" });

            // Şifreyi Hashle (Şifreleme işlemi)
            yeniKullanici.Sifre = BCrypt.Net.BCrypt.HashPassword(yeniKullanici.Sifre);

            _context.Kullanicilar.Add(yeniKullanici);
            await _context.SaveChangesAsync();

            return Ok(new { mesaj = "Kullanıcı başarıyla ve güvenli bir şekilde eklendi!" });
        }
    }

    public class LoginIstegi
    {
        public string DaireNo { get; set; } = string.Empty;
        public string Sifre { get; set; } = string.Empty;
    }
}

//dotnet run yazarak başlat