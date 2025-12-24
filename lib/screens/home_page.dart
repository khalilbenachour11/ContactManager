import 'package:flutter/material.dart';
import 'add_contact_page.dart';
import '../models/contact.dart';
import '../services/db_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion Contacts'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.1,     // ← الأهم: يزيد المساحة الرأسية
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          children: [
            _buildCard(
              title: 'Mes contacts',
              icon: Icons.contacts,
              color: Colors.green,
              onTap: () => Navigator.pushNamed(context, '/contacts'),
            ),
            _buildCard(
              title: 'Ajouter un contact',
              icon: Icons.person_add,
              color: Colors.blue,
              onTap: () async {
                final newContact = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddContactPage()),
                );
                if (newContact is Contact) {
                  try {
                    await DBService.instance.insertContact(newContact);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Contact ajouté avec succès !'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Erreur création: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
            ),
            _buildCard(
              title: 'Mon Profil',
              icon: Icons.person,
              color: Colors.orange,
              onTap: () => Navigator.pushNamed(context, '/profile'),
            ),
            _buildCard(
              title: 'À propos',
              icon: Icons.info_outline,
              color: Colors.purple,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gestion Contacts v1.0 — Made with  in Tunisia')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
