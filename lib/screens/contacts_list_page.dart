import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/db_service.dart';
import 'add_contact_page.dart';
import 'edit_contact_page.dart';

class ContactsListPage extends StatefulWidget {
  const ContactsListPage({super.key});

  @override
  State<ContactsListPage> createState() => _ContactsListPageState();
}

class _ContactsListPageState extends State<ContactsListPage> {
  List<Contact> contacts = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DbService.instance.getAllContacts();
    setState(() {
      contacts = data;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes contacts')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : contacts.isEmpty
          ? const Center(
        child: Text('Aucun contact. Ajoutez-en avec le bouton +'),
      )
          : ListView.separated(
        itemCount: contacts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final c = contacts[i];
          return ListTile(
            leading: CircleAvatar(
              child: Text(
                c.name.isNotEmpty
                    ? c.name[0].toUpperCase()
                    : '?',
              ),
            ),
            title: Text(c.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.phone),
                if (c.email.isNotEmpty)
                  Text(
                    c.email,
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () async {
                    final updated =
                    await Navigator.push<Contact?>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditContactPage(contact: c),
                      ),
                    );
                    if (updated != null) {
                      await DbService.instance
                          .updateContact(updated);
                      _load();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Supprimer'),
                        content:
                        Text('Supprimer ${c.name} ?'),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          ElevatedButton(
                            onPressed: () =>
                                Navigator.pop(context, true),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await DbService.instance
                          .deleteContact(c.id);
                      _load();
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final newContact = await Navigator.push<Contact?>(
            context,
            MaterialPageRoute(
              builder: (_) => const AddContactPage(),
            ),
          );
          if (newContact != null) {
            await DbService.instance.insertContact(newContact);
            _load();
          }
        },
      ),
    );
  }
}
