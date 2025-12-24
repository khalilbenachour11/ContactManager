class Contact {
  final int? id;
  final int? userId;
  final String name;
  final String phone;
  final String? email;
  final String? imagePath; // can be a local path or remote URL

  Contact({
    this.id,
    this.userId,
    required this.name,
    required this.phone,
    this.email,
    this.imagePath,
  });

  Map<String, dynamic> toApiMap(int? fallbackUserId) => {
        'id': id,
        'userId': userId ?? fallbackUserId,
        'name': name,
        'phone': phone,
        'email': email,
        'imageUrl': imagePath,
      };

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      userId: map['userId'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      imagePath: map['imagePath'] as String?,
    );
  }

  factory Contact.fromApi(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      userId: map['userId'] as int?,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String?,
      imagePath: map['imageUrl'] as String?,
    );
  }
}