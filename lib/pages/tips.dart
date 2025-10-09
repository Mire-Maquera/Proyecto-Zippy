import 'package:flutter/material.dart';

class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  final List<Map<String, dynamic>> tips = const [
    {
      'titulo': 'Protege tu equipo de virus',
      'descripcion':
          'Instala un buen antivirus y mantenlo actualizado para evitar que software malicioso ralentice tu conexión o la interrumpa.',
      'icono': Icons.security,
    },
    {
      'titulo': 'No compartas la contraseña WiFi indiscriminadamente',
      'descripcion':
          'Limita el acceso a tu red solo a personas de confianza para evitar saturación y posibles riesgos de seguridad.',
      'icono': Icons.lock,
    },
    {
      'titulo': 'Evita tener WiFi abierto',
      'descripcion':
          'Un WiFi sin contraseña es vulnerable a accesos no autorizados que pueden afectar tu velocidad y seguridad.',
      'icono': Icons.wifi_off,
    },
    {
      'titulo': 'Cuida los cables físicamente',
      'descripcion':
          'Verifica que los cables de red y electricidad estén en buen estado, sin cortes ni dobleces fuertes que afecten la señal.',
      'icono': Icons.cable,
    },
    {
      'titulo': 'Coloca el router en un lugar adecuado',
      'descripcion':
          'Un lugar central, elevado y libre de obstáculos ayuda a que la señal WiFi llegue con mejor intensidad a todos los dispositivos.',
      'icono': Icons.router,
    },
    {
      'titulo': 'No sobrecargues la red con muchos dispositivos',
      'descripcion':
          'Limita el número de aparatos conectados al mismo tiempo para evitar lentitud o caídas en la conexión.',
      'icono': Icons.devices,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tips para un buen uso"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...tips.map((tip) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ExpansionTile(
                leading: Icon(tip['icono'], color: Colors.blueGrey),
                title: Text(
                  tip['titulo'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(tip['descripcion']),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.arrow_back),
              title: const Text("Regresar"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
