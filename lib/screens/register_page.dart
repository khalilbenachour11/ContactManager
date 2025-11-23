import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/auth_memory.dart';   // ← لازم تضيفه عشان AuthMemory.userId

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('S\'inscrire'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nom complet',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () async {
                setState(() => _isLoading = true);

                final name = _name.text.trim();
                final email = _email.text.trim();
                final password = _password.text;

                // التحقق من الحقول
                if (name.isEmpty || email.isEmpty || password.length < 4) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vérifiez les champs (mot de passe ≥ 4 caractères)')),
                  );
                  setState(() => _isLoading = false);
                  return;
                }

                // التحقق من وجود الإيميل
                final exists = await DBService.instance.userExists(email);
                if (exists) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cet email est déjà utilisé')),
                  );
                  setState(() => _isLoading = false);
                  return;
                }

                // تسجيل المستخدم
                await DBService.instance.insertUser(name, email, password);

                // ← السطر الأسطوري: نحفظ الـ userId بعد التسجيل
                final userId = await DBService.instance.getUser(email, password);
                if (userId != null) {
                  AuthMemory.userId = userId;   // ← هذا هو السر اللي يخلّي الجهات تظهر!!

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Inscription réussie ! Bienvenue')),
                  );

                  Navigator.pushReplacementNamed(context, '/home');
                }

                setState(() => _isLoading = false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('S\'inscrire', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
              child: const Text('Déjà un compte ? Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}