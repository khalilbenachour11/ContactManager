import 'package:flutter/material.dart';
import 'screens/auth_wrapper.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';
import 'screens/home_page.dart';
import 'screens/contacts_list_page.dart';
import 'screens/add_contact_page.dart';
import 'screens/edit_contact_page.dart';
import 'screens/profile_page.dart';
import 'models/contact.dart';
import 'services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DBService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestion Contacts',
      theme: ThemeData(primarySwatch: Colors.deepPurple, useMaterial3: true),
      initialRoute: '/',
      routes: {
        '/': (_) => const AuthWrapper(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/home': (_) => const HomePage(),
        '/contacts': (_) => const ContactsListPage(),
        '/add_contact': (_) => const AddContactPage(),
        '/profile': (_) => const ProfilePage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/edit_contact') {
          final contact = settings.arguments as Contact;
          return MaterialPageRoute(
            builder: (_) => EditContactPage(contact: contact),
          );
        }
        return null;
      },
    );
  }
}