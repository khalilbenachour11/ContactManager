class Contact {
  String id;
  String name;
  String phone;
  String email;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
  });

  factory Contact.fromMap(Map<String, dynamic> m) => Contact(
    id: m['id'] as String,
    name: m['name'] as String,
    phone: m['phone'] as String,
    email: (m['email'] ?? '') as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
  };
}
