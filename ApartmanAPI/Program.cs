using ApartmanAPI.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// 1. CORS İzni Ekliyoruz (Flutter Web'in erişebilmesi için)
builder.Services.AddCors(options =>
{
    options.AddPolicy("TumuneIzinVer",
        policy =>
        {
            policy.AllowAnyOrigin()
                  .AllowAnyMethod()
                  .AllowAnyHeader();
        });
});

// Controller (API uçları) desteğini ekliyoruz
builder.Services.AddControllers();

// Veritabanı bağlantımızı (DbContext) sisteme tanıtıyoruz
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

var app = builder.Build();

// 2. CORS'u Aktif Ediyoruz (Sıralama çok önemli, UseAuthorization'dan önce olmalı)
app.UseCors("TumuneIzinVer");

// HTTP isteklerini yönlendirme ayarları
app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();

app.Run();


// dotnet run 