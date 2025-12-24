import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/contact.dart';
import '../services/db_service.dart';

class EditContactPage extends StatefulWidget {
  final Contact contact;
  const EditContactPage({super.key, required this.contact});

  @override
  State<EditContactPage> createState() => _EditContactPageState();
}

class _EditContactPageState extends State<EditContactPage> {
  late TextEditingController _name, _phone, _email;
  String? _imagePath;
  Uint8List? _imageBytes;
  String? _imageFileName;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.contact.name);
    _phone = TextEditingController(text: widget.contact.phone.replaceFirst('216', ''));
    _email = TextEditingController(text: widget.contact.email ?? '');
    _imagePath = widget.contact.imagePath;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null && mounted) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageFileName = picked.name;
        _imagePath = picked.path;
      });
    }
  }

  String _formatPhone(String p) {
    String cleaned = p.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length == 8) cleaned = '216$cleaned';
    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le contact')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: CircleAvatar(
              radius: 60,
              backgroundImage: _imagePath != null && _imagePath!.startsWith('http')
                  ? NetworkImage(_imagePath!) as ImageProvider<Object>?
                  : _imageBytes != null
                      ? MemoryImage(_imageBytes!) as ImageProvider<Object>?
                      : _imagePath != null && !kIsWeb
                          ? FileImage(File(_imagePath!)) as ImageProvider<Object>?
                          : null,
              backgroundColor: Colors.deepPurple.shade200,
              child: _imagePath == null
                  ? const Icon(Icons.camera_alt, size: 50)
                  : null,
            ),
          ),
          const SizedBox(height: 30),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nom complet')),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Téléphone (8 chiffres)'),
          ),
          const SizedBox(height: 12),
          TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email (facultatif)')),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () async {
              final phoneClean = _phone.text.replaceAll(RegExp(r'[^\d]'), '');
              if (_name.text.trim().isEmpty || phoneClean.length != 8) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vérifiez les champs')),
                );
                return;
              }

              String? imageUrl = _imagePath;
              
              // Upload image if we have new bytes to upload
              if (_imageBytes != null && _imageFileName != null && !_imagePath!.startsWith('http')) {
                try {
                  imageUrl = await DBService.instance.uploadImage(_imageBytes!, _imageFileName!);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur upload image: $e')),
                    );
                  }
                  return;
                }
              }

              final updated = Contact(
                id: widget.contact.id,
                name: _name.text.trim(),
                phone: _formatPhone(_phone.text),
                email: _email.text.isEmpty ? null : _email.text.trim(),
                imagePath: imageUrl,
              );
              Navigator.pop(context, updated);
            },
            icon: const Icon(Icons.save),           // ← لازم يكون موجود
            label: const Text('Sauvegarder'),       // ← لازم يكون موجود
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              minimumSize: const Size(double.infinity, 55),
            ),
          ),
        ],
      ),
    );
  }
}