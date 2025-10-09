import 'package:flutter/material.dart';

class ConditionsPage extends StatelessWidget {
  const ConditionsPage({super.key});

  final String terms = '''
TÉRMINOS Y CONDICIONES DE DEIVTEL ISP

1. Información de la Empresa:
DEIVTEL SOCIEDAD ANÓNIMA CERRADA (RUC: 20608704532) es una empresa dedicada a la prestación de servicios de internet y telecomunicaciones, con domicilio fiscal en JR. CARLOS DE VIANA MZA. L LOTE. 17 ASC. ASOC. AYACUCHO LIMA - LIMA - SAN JUAN DE LURIGANCHO.

2. Aceptación de términos:
Al utilizar los servicios de DEIVTEL, el cliente acepta cumplir con los términos y condiciones establecidos en este documento.

3. Servicios:
DEIVTEL se compromete a proporcionar servicios de Internet y telecomunicaciones de calidad, sin embargo, no garantiza la continuidad absoluta del servicio debido a factores externos o técnicos.

4. Uso Responsable:
El cliente debe utilizar el servicio de manera lícita y responsable, sin realizar actividades que puedan perjudicar la red o terceros.

5. Facturación y Pagos:
La empresa emite comprobantes electrónicos conforme a la normativa vigente. El incumplimiento en el pago puede suspender el servicio.

6. Privacidad:
DEIVTEL se compromete a proteger la información personal de sus clientes conforme a las leyes de protección de datos.

7. Modificaciones:
Los términos y condiciones pueden ser modificados en cualquier momento, notificando previamente a los clientes.

8. Jurisdicción:
Cualquier controversia será sometida a los tribunales competentes de Lima, Perú.

---

Para consultas o aclaraciones, contáctenos a través de nuestros canales oficiales.
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Términos y Condiciones'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Text(
                      terms,
                      style: const TextStyle(fontSize: 16, height: 1.5),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver'),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
