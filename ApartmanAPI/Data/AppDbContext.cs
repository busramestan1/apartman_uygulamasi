using Microsoft.EntityFrameworkCore;
using ApartmanAPI.Models;

namespace ApartmanAPI.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
        {
        }

        // 1. Zaten var olan Kullanıcı tablomuz
        public DbSet<Kullanici> Kullanicilar { get; set; }

        // 2. Yeni eklediğimiz tablolar
        public DbSet<Aidat> Aidatlar { get; set; }
        public DbSet<Duyuru> Duyurular { get; set; }
        public DbSet<BinaFaturasi> BinaFaturalari { get; set; }
        public DbSet<KullaniciFaturasi> KullaniciFaturalari { get; set; }
        public DbSet<YoneticiBilgisi> YoneticiBilgileri { get; set; }
        public DbSet<Kamera> Kameralar { get; set; }
    }
}