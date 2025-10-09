import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SolucionTecnica extends StatelessWidget {
  const SolucionTecnica({super.key});

  @override
  Widget build(BuildContext context) {
    final soluciones = [
      {
        'titulo': 'Reiniciar el router',
        'descripcion': 'Desconéctalo por 30 segundos y vuelve a conectarlo.',
        'videoUrl': 'https://www.youtube.com/watch?v=qeV-Mn_ztqQ',
      },
      {
        'titulo': 'Verifica cables sueltos',
        'descripcion':
            'Asegúrate de que todos los cables estén bien conectados.',
        'videoUrl': 'https://www.youtube.com/watch?v=firpmBXIUWY',
      },
      {
        'titulo': 'Ubicación del router',
        'descripcion': 'Coloca el router en una zona central y elevada.',
        'videoUrl': 'https://www.youtube.com/watch?v=z7b2t8KMYZ8',
      },
      {
        'titulo': 'Evita interferencias',
        'descripcion':
            'Aleja el router de microondas, teléfonos inalámbricos, etc.',
        'videoUrl': 'https://www.youtube.com/watch?v=-pNDbINOQOM',
      },
      {
        'titulo': 'Actualiza el firmware',
        'descripcion':
            'Consulta en la web del fabricante si hay actualizaciones.',
        'videoUrl': 'https://www.youtube.com/watch?v=8pD403FNaHU',
      },
      {
        'titulo': 'Reseteo de fábrica',
        'descripcion': 'Presiona el botón de reset del router por 10 segundos.',
        'videoUrl': 'https://www.youtube.com/watch?v=9QQSueRJhZk',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Soluciones recomendadas"),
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
          ...soluciones.map((solucion) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ExpansionTile(
                title: Text(
                  solucion['titulo']!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8),
                    child: Text(solucion['descripcion']!),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.play_circle_fill),
                    label: const Text("Ver video"),
                    onPressed: () async {
                      final url = solucion['videoUrl']!;
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(
                          Uri.parse(url),
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 24),
          const Center(
            child: Text(
              "¿No se logró solucionar?",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.report_problem, color: Colors.red),
              title: const Text("Realizar reporte"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
               Navigator.pushNamed(context, 'reportTecnica');
              },
            ),
          ),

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
