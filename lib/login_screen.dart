import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  Future<void> _iniciarSesionConGoogle() async {
    setState(() => _isLoading = true);
    try {
      // 1. Inicia el flujo de autenticación de Google nativo o web
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      
      // Si el usuario cancela o cierra la ventana emergente
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }
      
      // 2. Obtiene los detalles de autorización (Tokens) de la solicitud
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // 3. Crea una nueva credencial con Firebase usando los tokens brindados
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      // 4. Inicia sesión en tu base de datos Firebase con la credencial de usuario de Google
      await FirebaseAuth.instance.signInWithCredential(credential);
      
      // No hacemos transiciones/navegación manual aquí: la responsabilidad 
      // del cambio de pantalla la tiene el StreamBuilder `authStateChanges()` en main.dart
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al iniciar sesión: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo interactivo / Ilustración
              const Icon(
                Icons.lock_person_outlined,
                size: 100,
                color: Colors.indigo,
              ),
              const SizedBox(height: 32),
              const Text(
                'Bienvenido a tu App',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Inicia sesión para continuar y ver tus datos',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 48),

              // Botón de Google Interactivo
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      onPressed: _iniciarSesionConGoogle,
                      icon: const Icon(Icons.account_circle, size: 28, color: Colors.indigo),
                      label: const Text(
                        'Iniciar sesión con Google',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
