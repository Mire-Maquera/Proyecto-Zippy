import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/main_page.dart';
import 'package:url_launcher/url_launcher.dart';

class VisitaTecnica extends StatelessWidget {
  const VisitaTecnica({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Soporte"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const MainPage()),
              (route) => false,
            );
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          const Text(
            "¿Cómo podemos ayudarte?",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          _buildSupportItem(
            icon: Icons.build,
            title: "Tengo dificultades con el internet",
            onTap: () {
              Navigator.pushNamed(context, 'solucionTecnica');
            },
          ),
          _buildSupportItem(
            icon: Icons.location_on,
            title: "Ver centros de atención",
            onTap: () {
              Navigator.pushNamed(context, 'sedes');
            },
          ),
          _buildSupportItem(
            icon: Icons.article,
            title: "Terminos y condiciones",
            onTap: () {
              Navigator.pushNamed(context, 'conditions');
            },
          ),
          _buildSupportItem(
            icon: Icons.tips_and_updates,
            title: "Aprender tips de uso",
            subtitle: "Sácale provecho a tu servicio",
            onTap: () {
              Navigator.pushNamed(context, 'tips');
            },
          ),
          _buildSupportItem(
            icon: Icons.tips_and_updates,
            title: "Reportes generados",
            onTap: () {
              Navigator.pushNamed(context, 'visitas');
            },
          ),
          _buildSupportItem(
            icon: Icons.settings,
            title: "Realizar reporte",
            onTap: () {
              Navigator.pushNamed(context, 'reportTecnica');
            },
          ),
          const SizedBox(height: 24),
          const Text(
            "¿No encuentras lo que buscas?",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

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
                "Contáctanos en cualquier momento y te ayudaremos con tus consultas.",
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                final phone = '51904141397';
                final message = Uri.encodeComponent(
                  'Hola, necesito soporte técnico.',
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
                    const SnackBar(content: Text('No se pudo abrir WhatsApp')),
                  );
                }
              },
            ),
          ),

          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.phone, color: Colors.blue),
              title: const Text("Llámanos para cualquier consulta"),
              subtitle: const Text(
                "Asistentes disponibles de Lunes a Viernes, 24/7.",
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                final Uri telUri = Uri(scheme: 'tel', path: '+51904141397');
                if (await canLaunchUrl(telUri)) {
                  await launchUrl(telUri, mode: LaunchMode.externalApplication);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo iniciar la llamada'),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
