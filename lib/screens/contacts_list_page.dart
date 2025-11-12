import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../services/storage_service.dart';
import 'add_contact_page.dart';
import 'edit_contact_page.dart';

class ContactsListPage extends StatefulWidget {
  const ContactsListPage({super.key});

  @override
  State<ContactsListPage> createState() => _ContactsListPageState();
}

class _ContactsListPageState extends State<ContactsListPage> {
  final List<Contact> contacts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load(); // قراءة JSON
  }

  Future<void> _load() async {
    final items = await StorageService.readAll();
    setState(() {
      contacts
        ..clear()
        ..addAll(items);
      _loading = false;
    });
  }

  Future<void> _persist() async {
    await StorageService.writeAll(contacts);
  }

  Future<void> _addContact(Contact c) async {
    setState(() => contacts.add(c));
    await _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact ajouté.')),
    );
  }

  Future<void> _deleteContact(String id) async {
    setState(() => contacts.removeWhere((c) => c.id == id));
    await _persist();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact supprimé.')),
    );
  }

  Future<void> _editContact(Contact updated) async {
    final idx = contacts.indexWhere((c) => c.id == updated.id);
    if (idx != -1) {
      setState(() => contacts[idx] = updated);
      await _persist();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact modifié.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes Contacts')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : contacts.isEmpty
          ? const Center(child: Text('Aucun contact. Ajoutez-en avec +'))
          : ListView.separated(
        itemCount: contacts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final c = contacts[i];
          return ListTile(
            leading: CircleAvatar(
              child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?'),
            ),
            title: Text(c.name),
            subtitle: Text(c.phone),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Modifier',
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () async {
                    final updated = await Navigator.push<Contact?>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditContactPage(contact: c),
                      ),
                    );
                    if (updated != null) await _editContact(updated);
                  },
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Supprimer'),
                        content: Text('Supprimer ${c.name} ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await _deleteContact(c.id);
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Ajouter un contact',
        child: const Icon(Icons.add),
        onPressed: () async {
          final newContact = await Navigator.push<Contact?>(
            context,
            MaterialPageRoute(builder: (_) => const AddContactPage()),
          );
          if (newContact != null) await _addContact(newContact);
        },
      ),
    );
  }
}
