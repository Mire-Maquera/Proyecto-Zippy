import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  final _telefono1Controller = TextEditingController();
  final _telefono2Controller = TextEditingController();
  final _correoReciboController = TextEditingController();
  final _direccionController = TextEditingController();
  final _passActualController = TextEditingController();
  final _passNuevaController = TextEditingController();
  final _passConfirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final user = auth.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('people')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        _telefono1Controller.text = data['number_one'].toString();
        _telefono2Controller.text = data['number_second'].toString();
        _correoReciboController.text = data['email_receipt'] ?? '';
        _direccionController.text = data['address'] ?? '';
      } else {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No se encontraron datos para editar.")),
        );
      }
    }
  }

  Future<void> guardarCambios() async {
    if (!_formKey.currentState!.validate()) return;

    final user = auth.currentUser!;
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: _passActualController.text.trim(),
    );

    try {
      await user.reauthenticateWithCredential(cred);

      if (_passNuevaController.text.isNotEmpty &&
          _passNuevaController.text == _passConfirmController.text) {
        await user.updatePassword(_passNuevaController.text);
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('people')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final docId = snapshot.docs.first.id;

        await FirebaseFirestore.instance
            .collection('people')
            .doc(docId)
            .update({
              'number_one': int.tryParse(_telefono1Controller.text.trim()) ?? 0,
              'number_second':
                  int.tryParse(_telefono2Controller.text.trim()) ?? 0,
              'email_receipt': _correoReciboController.text.trim(),
              'address': _direccionController.text.trim(),
            });

        if (!mounted) return;
        Navigator.pop(context);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No se encontró el documento para actualizar."),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) {
        final mensaje = traducirErrorFirebase(e.code);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(mensaje)));
      }
    }
  }

  @override
  void dispose() {
    _telefono1Controller.dispose();
    _telefono2Controller.dispose();
    _correoReciboController.dispose();
    _direccionController.dispose();
    _passActualController.dispose();
    _passNuevaController.dispose();
    _passConfirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Perfil')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 20),
                  Center(child: Image.asset('assets/logo.png', height: 100)),

                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _telefono1Controller,
                    label: 'Teléfono contacto 1',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _telefono2Controller,
                    label: 'Teléfono contacto 2',
                    icon: Icons.phone_android,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _correoReciboController,
                    label: 'Correo para recibos',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _direccionController,
                    label: 'Dirección',
                    icon: Icons.home_outlined,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _passActualController,
                    label: 'Contraseña actual',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingrese su contraseña actual';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _passNuevaController,
                    label: 'Nueva contraseña',
                    icon: Icons.lock_open_outlined,
                    obscureText: true,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: _passConfirmController,
                    label: 'Confirmar nueva contraseña',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (value) {
                      if (_passNuevaController.text.isNotEmpty &&
                          value != _passNuevaController.text) {
                        return 'Las contraseñas no coinciden';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: _buildButton(
                      label: 'Guardar Cambios',
                      icon: Icons.save_outlined,
                      onPressed: guardarCambios,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: _buildButton(
                      label: 'Cancelar',
                      icon: Icons.cancel_outlined,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    Color? backgroundColor,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  String traducirErrorFirebase(String code) {
    switch (code) {
      case 'wrong-password':
        return 'La contraseña actual es incorrecta.';
      case 'weak-password':
        return 'La nueva contraseña debe tener al menos 6 caracteres.';
      case 'user-mismatch':
        return 'Error de autenticación. Intente nuevamente.';
      case 'user-not-found':
        return 'Usuario no encontrado.';
      case 'requires-recent-login':
        return 'Debe iniciar sesión nuevamente para realizar este cambio.';
      default:
        return 'Ocurrió un error. Intente más tarde.';
    }
  }
}
