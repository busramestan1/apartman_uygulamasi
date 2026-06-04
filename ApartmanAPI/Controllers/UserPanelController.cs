using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ApartmanAPI.Data;
using ApartmanAPI.Models;

namespace ApartmanAPI.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UserPanelController : ControllerBase
    {
        private readonly AppDbContext _context;

        public UserPanelController(AppDbContext context)
        {
            _context = context;
        }

        // 1. Profil Bilgilerini Getir (AdSoyad, Blok, DaireNo)
        [HttpGet("GetProfile/{id}")]
        public async Task<IActionResult> GetProfile(int id)
        {
            var user = await _context.Kullanicilar
                .Where(u => u.KullaniciID == id)
                .Select(u => new { u.AdSoyad, u.Blok, u.DaireNo })
                .FirstOrDefaultAsync();

            if (user == null) return NotFound("Kullanıcı bulunamadı.");
            return Ok(user);
        }

        // 2. Profil Ad-Soyad Güncelleme
        [HttpPut("UpdateProfileName/{id}")]
        public async Task<IActionResult> UpdateProfileName(int id, [FromBody] string yeniAdSoyad)
        {
            var user = await _context.Kullanicilar.FindAsync(id);
            if (user == null) return NotFound();

            user.AdSoyad = yeniAdSoyad;
            await _context.SaveChangesAsync();
            return Ok(new { message = "İsim güncellendi." });
        }

        // 3. Kullanıcının Kendi Aidatlarını Getir
        [HttpGet("GetMyDues/{daireNo}")]
        public async Task<IActionResult> GetMyDues(string daireNo)
        {
            var dues = await _context.Aidatlar
                .Where(a => a.DaireNo == daireNo)
                .OrderByDescending(a => a.Yil).ThenByDescending(a => a.Ay)
                .ToListAsync();
            return Ok(dues);
        }

        // 4. Kullanıcının Kendi Özel Faturalarını Getir
        [HttpGet("GetMyInvoices/{daireNo}")]
        public async Task<IActionResult> GetMyInvoices(string daireNo)
        {
            var invoices = await _context.KullaniciFaturalari
                .Where(f => f.DaireNo == daireNo)
                .OrderByDescending(f => f.FaturaTarihi)
                .ToListAsync();
            return Ok(invoices);
        }

        // 5. Kullanıcıya Uygun Duyuruları Getir (Genel, Blok veya Daireye Özel)
        [HttpGet("GetMyAnnouncements/{blok}/{daireNo}")]
        public async Task<IActionResult> GetMyAnnouncements(string blok, string daireNo)
        {
            // Veritabanında "Tüm Bina" yerine "Genel" veya farklı bir yazım varsa burayı ona göre güncellemelisin
            var announcements = await _context.Duyurular
                .Where(d => d.HedefTip == "Genel"
                         || (d.HedefTip == "Blok" && d.HedefDeger == blok)
                         || (d.HedefTip == "Daire" && d.HedefDeger == daireNo))
                .OrderByDescending(d => d.OlusturmaTarihi)
                .ToListAsync();

            return Ok(announcements);
        }

        // 6. Yönetici ve Banka Bilgilerini Getir (Ödeme ekranı için)
        [HttpGet("GetManagementContact")]
        public async Task<IActionResult> GetManagementContact()
        {
            var contact = await _context.YoneticiBilgileri.FirstOrDefaultAsync();
            return Ok(contact);
        }
    }
}