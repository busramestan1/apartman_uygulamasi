import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class UserDuesPage extends StatefulWidget {
  final String daireNo;
  const UserDuesPage({super.key, required this.daireNo});

  @override
  State<UserDuesPage> createState() => _UserDuesPageState();
}

class _UserDuesPageState extends State<UserDuesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aidat Borçlarım"),
        backgroundColor: const Color(0xFF0D47A1), // Temanla uyumlu mavi
      ),
      body: FutureBuilder<List<dynamic>>(
        future: ApiService.getUserDues(widget.daireNo),
        builder: (context, snapshot) {
          // 1. Veri yüklenirken dönen çember
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          // 2. Veri yoksa veya boşsa
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Henüz bir aidat kaydınız bulunmamaktadır."),
            );
          }

          // 3. Veri geldiyse listele
          var aidatlar = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: aidatlar.length,
            itemBuilder: (context, index) {
              var aidat = aidatlar[index];
              // API'den gelen field isimlerinin doğruluğundan emin ol (odendiMi, ay, yil, tutar)
              bool odendi = aidat['odendiMi'] ?? false;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: odendi ? Colors.green[100] : Colors.red[100],
                    child: Icon(
                      odendi ? Icons.check : Icons.priority_high,
                      color: odendi ? Colors.green : Colors.red,
                    ),
                  ),
                  title: Text("${aidat['ay']} / ${aidat['yil']}"),
                  subtitle: Text("Tutar: ${aidat['tutar']} TL"),
                  trailing: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: odendi ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      odendi ? "ÖDENDİ" : "BORÇ",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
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