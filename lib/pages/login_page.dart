import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _passwordVisible = false;

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim().toLowerCase();

      final query = await FirebaseFirestore.instance
          .collection('people')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('El correo no está registrado.')),
        );
        return;
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, 'main');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;
      switch (e.code) {
        case 'invalid-email':
          message = 'El correo ingresado no es válido.';
          break;
        case 'user-disabled':
          message =
              'Esta cuenta ha sido deshabilitada. Comunicarse al 945386826';
          break;
        case 'user-not-found':
          message = 'No existe una cuenta con este correo.';
          break;
        case 'wrong-password':
          message = 'Contraseña incorrecta.';
          break;
        case 'invalid-credential':
          message = 'La contraseña y/o el correo es incorrecto o ha expirado.';
          break;
        default:
          message = 'Error: ${e.message}';
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showResetPasswordDialog(BuildContext context) {
    final TextEditingController emailResetController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Recuperar contraseña"),
          content: TextField(
            controller: emailResetController,
            decoration: const InputDecoration(labelText: "Ingrese su correo"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () async {
                final email = emailResetController.text.trim().toLowerCase();
                if (email.isEmpty) return;

                final scaffoldContext = context;

                try {
                  final query = await FirebaseFirestore.instance
                      .collection('people')
                      .where('email', isEqualTo: email)
                      .limit(1)
                      .get();

                  if (query.docs.isEmpty) {
                    Navigator.of(dialogContext).pop();
                    Future.microtask(() {
                      if (!mounted) return;
                      ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                        const SnackBar(
                          content: Text('Este correo no está registrado.'),
                        ),
                      );
                    });
                    return;
                  }

                  await FirebaseAuth.instance.sendPasswordResetEmail(
                    email: email,
                  );

                  Navigator.of(dialogContext).pop();

                  Future.microtask(() {
                    if (!mounted) return;
                    ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                      const SnackBar(
                        content: Text('Correo de recuperación enviado'),
                      ),
                    );
                  });
                } catch (e) {
                  Navigator.of(dialogContext).pop();

                  Future.microtask(() {
                    if (!mounted) return;
                    ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                      const SnackBar(
                        content: Text('Error al enviar el correo'),
                      ),
                    );
                  });
                }
              },
              child: const Text("Enviar"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  Image.asset('assets/logo.png', height: 200),
                  const SizedBox(height: 20),
                  const Text(
                    "Iniciar Sesión",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "Correo",
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingrese su correo';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      labelText: "Contraseña",
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _passwordVisible = !_passwordVisible;
                          });
                        },
                      ),
                    ),
                    obscureText: !_passwordVisible,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingrese su contraseña';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : FilledButton(
                            onPressed: _signIn,
                            child: const Text("Ingresar"),
                          ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => _showResetPasswordDialog(context),
                    child: const Text("¿Olvidaste tu contraseña?"),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: Image.asset(
                        'assets/whatsapp.png',
                        width: 30,
                        height: 30,
                      ),
                      title: const Text("Ir al soporte por WhatsApp"),
                      subtitle: const Text(
                        "Contáctanos en cualquier momento si tienes problemas para ingresar.",
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () async {
                        final phone = '51904141397';
                        final message = Uri.encodeComponent(
                          'Hola, tengo problemas para iniciar sesión.',
                        );
                        final Uri whatsappUri = Uri.parse(
                          'https://api.whatsapp.com/send?phone=$phone&text=$message',
                        );
                        if (await canLaunchUrl(whatsappUri)) {
                          await launchUrl(
                            whatsappUri,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se pudo abrir WhatsApp'),
                            ),
                          );
                        }
                      },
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
}
