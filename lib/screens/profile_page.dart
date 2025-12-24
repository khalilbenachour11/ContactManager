import 'package:flutter/material.dart';
import '../services/auth_memory.dart';
import '../services/db_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int count = 0;

  @override
  void initState() {
    super.initState();
    loadCount();
  }

  Future<void> loadCount() async {
    final list = await DBService.instance.getContacts();
    if (mounted) setState(() => count = list.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil'), backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
      body: RefreshIndicator(
        onRefresh: loadCount,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const CircleAvatar(radius: 80, backgroundColor: Color(0xFFE8DEF8), child: Icon(Icons.person, size: 100, color: Colors.deepPurple)),
          const SizedBox(height: 24),
          Text(AuthMemory.email ?? 'Inconnu', textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Connecté(e)', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          const Divider(height: 60),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.contacts, size: 50, color: Colors.deepPurple),
            const SizedBox(width: 20),
            Text('$count', style: const TextStyle(fontSize: 70, fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            const Column(children: [Text('contacts', style: TextStyle(fontSize: 18)), Text('enregistrés')]),
          ]),
          const SizedBox(height: 100),
          ElevatedButton.icon(
            onPressed: () {
              AuthMemory.clear();
              Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Déconnexion', style: TextStyle(fontSize: 18)),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, minimumSize: const Size(double.infinity, 56)),
          ),
        ]),
      ),
    );
  }
}