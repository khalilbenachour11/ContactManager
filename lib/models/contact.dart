class Contact {
  String id;
  String name;
  String phone;

  Contact({required this.id, required this.name, required this.phone});

  factory Contact.fromJson(Map<String, dynamic> j) =>
      Contact(id: j['id'], name: j['name'], phone: j['phone']);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
}
