import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class Visites extends StatefulWidget {
  const Visites({super.key});

  @override
  State<Visites> createState() => _VisitesState();
}

class _VisitesState extends State<Visites> {
  String? userDni;

  @override
  void initState() {
    super.initState();
    fetchUserDni();
  }

  Future<void> fetchUserDni() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('people')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final dni = querySnapshot.docs.first.data()['dni'];
        if (dni != null) {
          setState(() {
            userDni = dni.toString();
          });
        }
      }
    }
  }

  String formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes Generados'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: userDni == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('reports')
                  .where('dni', isEqualTo: int.parse(userDni!))
                  .where(
                    'date-error',
                    isGreaterThan: Timestamp.fromMillisecondsSinceEpoch(0),
                  )
                  .orderBy('date-error', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Error Firestore: ${snapshot.error}');
                  return Center(
                    child: Text(
                      'Error al cargar los reportes:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Text('No hay reportes generados.'),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data =
                              docs[index].data()! as Map<String, dynamic>;

                          final reportCode =
                              data['report-code'] ?? 'Sin código';
                          final reason = data['reason'] ?? 'Sin motivo';
                          final dateError = data['date-error'] as Timestamp?;
                          final contactNumber =
                              data['contact_number']?.toString() ??
                              'Sin número';
                          final imageUrl = data['image'] ?? '';

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: ExpansionTile(
                              leading: const Icon(Icons.report),
                              title: Text(
                                'Código: $reportCode',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text('Razón: $reason'),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Desde: ${dateError != null ? formatDate(dateError) : 'Fecha no disponible'}',
                                  ),
                                  const SizedBox(height: 2),
                                  Text('Contacto: $contactNumber'),
                                ],
                              ),
                              children: [
                                if (imageUrl.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            imageUrl,
                                            height: 200,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                                  return const Text(
                                                    'Error al cargar la imagen',
                                                  );
                                                },
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                if (imageUrl.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text('No se adjuntó imagen.'),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.arrow_back),
                      label: const Text("Regresar"),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
    );
  }
}
