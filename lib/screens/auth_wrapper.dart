import 'package:flutter/material.dart';
import '../services/auth_memory.dart';
import 'login_page.dart';
import 'home_page.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    return AuthMemory.email == null ? const LoginPage() : const HomePage();
  }
}