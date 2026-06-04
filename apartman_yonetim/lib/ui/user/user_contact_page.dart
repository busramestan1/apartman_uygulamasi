import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Kopyalama özelliği için
import '../../services/api_service.dart';

class UserContactPage extends StatelessWidget {
  const UserContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Yönetici Bilgileri"),
        backgroundColor: const Color(0xFFE53935), // Dashboard'daki kırmızı ile uyumlu
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: ApiService.getManagementContact(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Yönetici bilgileri henüz eklenmemiş."));
          }

          var info = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Yönetici Kartı
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(info['adSoyad'] ?? "Yönetici Adı"),
                    subtitle: Text(info['telefon'] ?? "Telefon Yok"),
                    trailing: IconButton(
                      icon: const Icon(Icons.phone, color: Colors.green),
                      onPressed: () {
                        // Telefon arama özelliği buraya eklenebilir
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text("Ödeme Bilgileri", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(),
                // Banka Bilgileri Kartı
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildInfoRow("Banka:", info['bankaAd']),
                        _buildInfoRow("Hesap Sahibi:", info['hesapAd']),
                        _buildInfoRow("Hesap No:", info['hesapNo']),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("IBAN:", style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                info['iban'] ?? "-",
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 20),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: info['iban'] ?? ""));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("IBAN kopyalandı!")),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value ?? "-"),
        ],
      ),
    );
  }
}