import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'user_bina_invoices_page.dart';
import 'user_dues_page.dart';
import 'user_announcements_page.dart';
import 'user_invoices_page.dart';
import 'user_contact_page.dart';

class UserHomePage extends StatefulWidget {
  final Map<String, dynamic> kullanici;

  const UserHomePage({super.key, required this.kullanici});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  late String _guncelAdSoyad;

  @override
  void initState() {
    super.initState();
    _guncelAdSoyad = widget.kullanici['adSoyad'] ?? "Kullanıcı";
  }

  void _showEditProfileDialog(BuildContext context) {
    final TextEditingController _nameController = TextEditingController(
      text: _guncelAdSoyad,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Profil Düzenle"),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: "Ad Soyad",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              bool sonuc = await ApiService.updateProfileName(
                widget.kullanici['kullaniciID'],
                _nameController.text.trim(),
              );
              if (sonuc) {
                setState(() {
                  _guncelAdSoyad = _nameController.text.trim();
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Profil güncellendi.")),
                );
              }
            },
            child: const Text("Güncelle"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Daire: ${widget.kullanici['daireNo']}"),
        backgroundColor: const Color(0xFF0D47A1),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profil')
                _showEditProfileDialog(context);
              else if (value == 'cikis')
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
            },
            icon: const Icon(Icons.account_circle, size: 30),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profil',
                child: ListTile(
                  leading: const Icon(Icons.edit),
                  title: Text(_guncelAdSoyad),
                ),
              ),
              const PopupMenuItem(
                value: 'cikis',
                child: ListTile(
                  leading: Icon(Icons.exit_to_app, color: Colors.red),
                  title: Text("Çıkış Yap"),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hoş Geldiniz, $_guncelAdSoyad",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 25),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  _buildMenuButton(
                    context,
                    icon: Icons.account_balance_wallet,
                    title: "Aidatlarım",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            UserDuesPage(daireNo: widget.kullanici['daireNo']),
                      ),
                    ),
                  ),
                  _buildMenuButton(
                    context,
                    icon: Icons.campaign,
                    title: "Duyurular",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserAnnouncementsPage(
                          blok: widget.kullanici['blok'] ?? "",
                          daireNo: widget.kullanici['daireNo'] ?? "",
                        ),
                      ),
                    ),
                  ),
                  _buildMenuButton(
                    context,
                    icon: Icons.person_search, // Şahsa özel ikon
                    title: "Özel Faturalarım",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserInvoicesPage(
                          daireNo: widget.kullanici['daireNo'],
                        ),
                      ),
                    ),
                  ),
                  _buildMenuButton(
                    context,
                    icon: Icons.apartment, // Bina ikonu
                    title: "Bina Faturaları",
                   onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserBinaInvoicesPage(),
                      ),
                    ),
                  ),
                  _buildMenuButton(
                    context,
                    icon: Icons.support_agent,
                    title: "Yönetici",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserContactPage(),
                      ),
                    ),
                  ),
                
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: const Color(0xFF0D47A1)),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
