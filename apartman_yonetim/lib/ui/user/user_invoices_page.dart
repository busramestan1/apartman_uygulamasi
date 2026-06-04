import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class UserInvoicesPage extends StatelessWidget {
  final String daireNo;
  const UserInvoicesPage({super.key, required this.daireNo});

  // Fatura türüne göre ikon belirleme
  IconData _getIcon(String? tur) {
    switch (tur?.toLowerCase()) {
      case 'elektrik':
        return Icons.flash_on;
      case 'su':
        return Icons.water_drop;
      case 'doğalgaz':
        return Icons.local_fire_department;
      case 'internet':
        return Icons.wifi;
      default:
        return Icons.receipt;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Faturalarım"),
        backgroundColor: const Color(
          0xFF1E88E5,
        ), // Dashboard'daki mavi ile uyumlu
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getUserInvoices(daireNo),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Henüz bir fatura kaydınız bulunmuyor."),
            );
          }

          var faturalar = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: faturalar.length,
            itemBuilder: (context, index) {
              var fatura = faturalar[index];
              bool odendi = fatura['odendiMi'] ?? false;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue[50],
                    child: Icon(
                      _getIcon(fatura['tur']),
                      color: Colors.blue[800],
                      size: 20,
                    ),
                  ),
                  // 1. BAŞLIK ALANI (Expanded/Flexible Mantığı)
                  title: Text(
                    "${fatura['tur']} Faturası",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow
                        .ellipsis, // İsim çok uzunsa sonuna ... koyar
                    maxLines: 1,
                  ),
                  // 2. ALT BİLGİ ALANI
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      "Son: ${fatura['sonOdemeTarihi'].toString().split('T')[0]}",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  // 3. SAĞ TARAF (Tutar ve Durum)
                  trailing: Container(
                    constraints: const BoxConstraints(
                      maxWidth: 90,
                    ), // Tutar alanına sınır koyduk
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          // Tutar çok büyükse (örn: 10.000 TL) küçülterek sığdırır
                          fit: BoxFit.scaleDown,
                          child: Text(
                            "${fatura['tutar']} TL",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          odendi ? "ÖDENDİ" : "BEKLİYOR",
                          style: TextStyle(
                            color: odendi ? Colors.green : Colors.orange,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
