import '../services/auth_memory.dart';

class Contact {
  final int? id;
  final String name;
  final String phone;
  final String? email;
  final String? imagePath;

  Contact({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    final currentUserId = AuthMemory.userId ?? 1;  // الحل النهائي

    return {
      'id': id,
      'userId': currentUserId,
      'name': name,
      'phone': phone,
      'email': email,
      'imagePath': imagePath,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      imagePath: map['imagePath'] as String?,
    );
  }
}