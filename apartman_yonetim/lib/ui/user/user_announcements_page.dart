import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class UserAnnouncementsPage extends StatelessWidget {
  final String blok;
  final String daireNo;

  const UserAnnouncementsPage({
    super.key,
    required this.blok,
    required this.daireNo,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Duyurular"),
        backgroundColor: const Color(0xFFFB8C00), // Duyuru kutusunun turuncusu
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getUserAnnouncements(blok, daireNo),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Henüz bir duyuru bulunmuyor."));
          }

          var duyurular = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: duyurular.length,
            itemBuilder: (context, index) {
              var duyuru = duyurular[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize
                        .min, // İçeriği kadar yer kaplamasını sağlar
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // BAŞLIK ALANI
                      Row(
                        crossAxisAlignment: CrossAxisAlignment
                            .start, // Uzun başlıklarda ikonu yukarıda tutar
                        children: [
                          const Icon(
                            Icons.campaign,
                            color: Color(0xFFFB8C00),
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              duyuru['baslik'] ?? "Duyuru",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE65100),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Divider(thickness: 0.8),
                      ),
                      // İÇERİK ALANI (Asıl uzayıp kısalan kısım burası)
                      Text(
                        duyuru['icerik'] ?? "",
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                          height:
                              1.4, // Satır arası boşluk okumayı kolaylaştırır
                        ),
                        // textAlign: TextAlign.justify, // İstersen metni iki yana yaslayabilirsin
                      ),
                      const SizedBox(height: 15),
                      // TARİH ALANI
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Text(
                          "Yayın: ${duyuru['olusturmaTarihi'].toString().split('T')[0]}",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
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
