import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:io';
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

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future<void> loadContacts() async {
    try {
      final list = await DBService.instance.getContacts();
      if (mounted) setState(() => contacts = list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur chargement contacts: $e')),
        );
      }
    }
  }

  void _openWhatsApp(String phone) async {
    String cleaned = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.startsWith('00216'))
      cleaned = cleaned.substring(5);
    else if (cleaned.startsWith('216')) cleaned = cleaned.substring(3);
    if (cleaned.length == 8) cleaned = '216$cleaned';
    final url = Uri.parse("whatsapp://send?phone=$cleaned");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      await launchUrl(Uri.parse("https://wa.me/$cleaned"));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Mes contacts'),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final newContact = await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddContactPage()));
          if (newContact is Contact) {
            try {
              setState(() {
                // Show loading indicator
              });
              await DBService.instance.insertContact(newContact);
              await loadContacts();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Contact ajouté avec succès !'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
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
      body: contacts.isEmpty
          ? const Center(
              child: Text('Aucun contact\nAppuyez sur + pour ajouter',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
              itemCount: contacts.length,
              padding: const EdgeInsets.all(8),
              itemBuilder: (context, i) {
                final c = contacts[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: c.imagePath != null &&
                              c.imagePath!.startsWith('http')
                          ? NetworkImage(c.imagePath!) as ImageProvider<Object>?
                          : c.imagePath != null
                              ? FileImage(File(c.imagePath!))
                                  as ImageProvider<Object>?
                              : null,
                      child: c.imagePath == null
                          ? Text(c.name[0].toUpperCase(),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold))
                          : null,
                    ),
                    title: Text(c.name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(c.phone),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(FontAwesomeIcons.whatsapp,
                                color: Colors.green, size: 30),
                            onPressed: () => _openWhatsApp(c.phone)),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () async {
                            final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        EditContactPage(contact: c)));
                            if (updated is Contact) {
                              try {
                                await DBService.instance.updateContact(updated);
                                loadContacts();
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Erreur mise à jour: $e')),
                                  );
                                }
                              }
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Supprimer ?'),
                                content: Text('Supprimer ${c.name} ?'),
                                actions: [
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text('Annuler')),
                                  TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text('Supprimer',
                                          style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              try {
                                await DBService.instance.deleteContact(c.id!);
                                loadContacts();
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Erreur suppression: $e')),
                                  );
                                }
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
