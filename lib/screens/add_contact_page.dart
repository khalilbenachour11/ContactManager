import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../models/contact.dart';
import '../services/db_service.dart';

class AddContactPage extends StatefulWidget {
  const AddContactPage({super.key});

  @override
  State<AddContactPage> createState() => _AddContactPageState();
}

class _AddContactPageState extends State<AddContactPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String? _imagePath; // URL or path for display
  Uint8List? _imageBytes; // Bytes for upload
  String? _imageFileName; // Filename for upload

  // اختيار الصورة من المعرض
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null && mounted) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageFileName = picked.name;
        _imagePath =
            picked.path; // Path for display (works on both web and native)
      });
    }
  }

  // تنسيق الرقم التونسي (يحول أي شكل إلى 216XXXXXXXX)
  String _formatPhone(String input) {
    String cleaned = input.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.startsWith('00216')) cleaned = cleaned.substring(5);
    if (cleaned.startsWith('216')) cleaned = cleaned.substring(3);
    if (cleaned.length == 8) cleaned = '216$cleaned';
    return cleaned;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau contact'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // الصورة
          GestureDetector(
            onTap: _pickImage,
            child: CircleAvatar(
              radius: 70,
              backgroundColor: Colors.deepPurple.shade100,
              backgroundImage:
                  _imagePath != null && _imagePath!.startsWith('http')
                      ? NetworkImage(_imagePath!) as ImageProvider<Object>?
                      : _imageBytes != null
                          ? MemoryImage(_imageBytes!) as ImageProvider<Object>?
                          : null,
              child: _imagePath == null
                  ? const Icon(Icons.add_a_photo, size: 60, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(height: 40),

          // الاسم
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nom complet',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // الهاتف
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Téléphone (8 chiffres)',
              prefixIcon: Icon(Icons.phone),
              border: OutlineInputBorder(),
              hintText: 'ex: 99 123 456',
            ),
          ),
          const SizedBox(height: 16),

          // الإيميل (اختياري)
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email (facultatif)',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 40),

          // زر الحفظ
          ElevatedButton.icon(
            onPressed: () async {
              final phoneClean = _phone.text.replaceAll(RegExp(r'[^\d]'), '');

              if (_name.text.trim().isEmpty || phoneClean.length != 8) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Vérifiez le nom et le numéro (8 chiffres)')),
                );
                return;
              }

              String? imageUrl = _imagePath;

              // Upload image if we have bytes to upload
              if (_imageBytes != null &&
                  _imageFileName != null &&
                  !_imagePath!.startsWith('http')) {
                try {
                  imageUrl = await DBService.instance
                      .uploadImage(_imageBytes!, _imageFileName!);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur upload image: $e')),
                    );
                  }
                  return;
                }
              }

              final newContact = Contact(
                name: _name.text.trim(),
                phone: _formatPhone(_phone.text),
                email: _email.text.isEmpty ? null : _email.text.trim(),
                imagePath: imageUrl,
              );

              Navigator.pop(context, newContact);
            },
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer', style: TextStyle(fontSize: 18)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }
}
