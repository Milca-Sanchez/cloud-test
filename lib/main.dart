import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'login_screen.dart';
import 'home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final Future<FirebaseApp> firebaseInitialization = Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp(firebaseInitFuture: firebaseInitialization));
}

class MyApp extends StatelessWidget {
  final Future<FirebaseApp> firebaseInitFuture;

  const MyApp({super.key, required this.firebaseInitFuture});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Validación Firestore / Sign In',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      // 1. Pantalla principal que depende del Future para cargar al incio
      home: FutureBuilder<FirebaseApp>(
        future: firebaseInitFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Scaffold(
              body: Center(
                child: Text('Error fatal al conectar con Firebase.'),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Iniciando servicios...'),
                  ],
                ),
              ),
            );
          }

          // 2. ENRUTADOR DE AUTENTICACION
          // Una vez que Firebase arrancó internamente, preguntamos al SDK de "firebase_auth" 
          // cuál es su estado actual. Este stream manda un nuevo dato (con un usuario o nulo) 
          // automáticamente siempre que se hace un Login o un Logout, lo que hace el ruteo muy fluido.
          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, authSnapshot) {
              if (authSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              
              // Verificación: si `data` existe y no es nulo, significa que el usuario está logueado.
              if (authSnapshot.hasData && authSnapshot.data != null) {
                return const HomeScreen(); // Dar acceso a la base de datos
              }

              // De lo contrario, no hay un usuario vigente, por tanto, enjaúlalo en el Login.
              return const LoginScreen(); 
            },
          );
        },
      ),
    );
  }
}
