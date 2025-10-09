import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SedesPage extends StatelessWidget {
  const SedesPage({super.key});

  final String direccion =
      "JR. CARLOS DE VIANA MZA. L LOTE. 17 ASC. ASOC. AYACUCHO LIMA - LIMA - SAN JUAN DE LURIGANCHO";
  final String telefono = "945386826";
  final String googleMapsLink = "https://maps.app.goo.gl/tLy6C6XAt57cmpLL9";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sedes"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          const Text(
            "Centros de atención",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            child: ListTile(
              leading: const Icon(Icons.location_city, size: 36),
              title: const Text(
                "SEDE SJL",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              subtitle: Text(
                "Dirección: $direccion\nTeléfono: $telefono",
                style: const TextStyle(height: 1.4), 
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.arrow_forward_ios, size: 18),
              onTap: () async {
                final uri = Uri.parse(googleMapsLink);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            icon: const Icon(Icons.map),
            label: const Text("Ver en Google Maps"),
            onPressed: () async {
              final uri = Uri.parse(googleMapsLink);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: const Text("Regresar"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
