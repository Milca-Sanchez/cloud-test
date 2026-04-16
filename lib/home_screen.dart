import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _cerrarSesion() async {
    // 1. Nos desconectamos del cliente de Google para que al querer iniciar
    // sesión nuevamente, la app sí nos pregunte qué correo usar y no lo
    // elija de manera forzada/automática.
    await GoogleSignIn().signOut();
    // 2. Borramos la sesión instanciada en Firebase Auth. 
    // Esto disparará una notificación al `authStateChanges` en main.dart 
    // y nos mandará instantáneamente al LoginScreen.
    await FirebaseAuth.instance.signOut();
  }

  void _mostrarDialogoNuevoUsuario(BuildContext context) {
    final TextEditingController nombreController = TextEditingController();
    final TextEditingController apellidoController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar Nuevo Usuario'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: apellidoController,
              decoration: const InputDecoration(labelText: 'Apellido'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nombreController.text.trim().isNotEmpty && apellidoController.text.trim().isNotEmpty) {
                await FirebaseFirestore.instance.collection('usuarios').add({
                  'nombre': nombreController.text.trim(),
                  'apellido': apellidoController.text.trim(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos al usuario que acaba de iniciar sesión.
    final User? user = FirebaseAuth.instance.currentUser;
    // Utilizamos su propiedad displayName para extraer el nombre con el que se registró en Google.
    final String displayName = user?.displayName ?? 'Usuario';
    final String? photoURL = user?.photoURL;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // Mostramos dinamicamente su fotografía de GMail
            if (photoURL != null) ...[
              CircleAvatar(
                backgroundImage: NetworkImage(photoURL),
                radius: 16,
              ),
              const SizedBox(width: 10),
            ],
            Text('Hola, $displayName', style: const TextStyle(fontSize: 18)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.logout, size: 20),
              label: const Text('Cerrar Sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade100,
                foregroundColor: Colors.red.shade900,
                elevation: 0,
              ),
              onPressed: _cerrarSesion,
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
        builder: (context, firestoreSnapshot) {
          if (firestoreSnapshot.hasError) {
            return Center(
              child: Text(
                'Error al cargar usuarios:\n${firestoreSnapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          if (firestoreSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = firestoreSnapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No hay usuarios en la colección.'));
          }

          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Usuarios en Firestore:',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final nombre = data['nombre'] ?? 'Sin nombre';
                    final apellido = data['apellido'] ?? 'Sin apellido';

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 4,
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.indigo,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text('$nombre $apellido', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('ID doc: ${docs[index].id}'),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarDialogoNuevoUsuario(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Registro'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
    );
  }
}
