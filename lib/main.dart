import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/home_page.dart';
import 'screens/contacts_list_page.dart';
import 'screens/add_contact_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestion des Contacts',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        // نستقبل الإيميل من Login عبر arguments
        '/home': (ctx) {
          final String user =
              (ModalRoute.of(ctx)?.settings.arguments as String?) ?? 'Utilisateur';
          return HomePage(user: user);
        },
        '/contacts': (_) => const ContactsListPage(),
        '/add_contact': (_) => const AddContactPage(),
      },
    );
  }
}
