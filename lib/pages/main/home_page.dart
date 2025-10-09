import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomePage extends StatelessWidget {
  final void Function(int)? onChangePage;
  const HomePage({super.key, this.onChangePage});

  Future<Map<String, dynamic>> _fetchData() async {
    final userEmail = FirebaseAuth.instance.currentUser?.email;

    final peopleQuery = await FirebaseFirestore.instance
        .collection('people')
        .where('email', isEqualTo: userEmail)
        .limit(1)
        .get();

    if (peopleQuery.docs.isEmpty) {
      throw Exception("Usuario no encontrado");
    }

    final personData = peopleQuery.docs.first.data();
    final dni = personData['dni'];

    final planQuery = await FirebaseFirestore.instance
        .collection('plan')
        .where('dni', isEqualTo: dni)
        .limit(1)
        .get();

    final planData = planQuery.docs.isNotEmpty
        ? planQuery.docs.first.data()
        : null;

    final reportQuery = await FirebaseFirestore.instance
        .collection('reports')
        .where('dni', isEqualTo: dni)
        .get();

    final reportCount = reportQuery.docs.length;

    String? reportCode;
    if (reportQuery.docs.isNotEmpty) {
      reportCode = reportQuery.docs.first.data()['report-code'];
    }

    return {
      'person': personData,
      'plan': planData,
      'reportCount': reportCount,
      'reportCode': reportCode,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Inicio")),
      body: SafeArea(
        child: FutureBuilder(
          future: _fetchData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final data = snapshot.data as Map<String, dynamic>;
            final person = data['person'];
            final plan = data['plan'];
            final reportCount = data['reportCount'];
            final reportCode = data['reportCode'];
            final isActive = plan != null && plan['status'] == true;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStyledCard(
                    theme: theme,
                    icon: Icons.person,
                    title: "Hola, ${person['name']} 👋",
                    children: [
                      const SizedBox(height: 2),
                      const Text(
                        "Bienvenido a ZIPPY",
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildImageCard('assets/welcome_image.png'),
                  const SizedBox(height: 12),
                  if (plan != null)
                    _buildStyledCard(
                      theme: theme,
                      icon: Icons.assignment,
                      title: "Tu Plan",
                      children: [
                        _buildInfoText("Código de plan", plan['code_pay']),
                        _buildInfoText("Nombre del plan", plan['name_plan']),
                      ],
                    ),
                  const SizedBox(height: 12),
                  _buildSplitCard(
                    theme: theme,
                    title: "Detalles de mi plan",
                    imagePath: 'assets/plan_image.png',
                    onTap: () {
                      if (onChangePage != null) {
                        onChangePage!(2);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  _buildImageCard('assets/promo_banner.png'),
                  const SizedBox(height: 12),
                  _buildStyledCard(
                    theme: theme,
                    icon: Icons.report,
                    title: "Reportes",
                    children: [
                      _buildInfoText(
                        "Has realizado",
                        "$reportCount reporte(s)",
                      ),
                      if (reportCode != null)
                        _buildInfoText("Código último reporte", reportCode),
                      const SizedBox(height: 8),
                      Text(
                        isActive
                            ? "✅ Tu plan está ACTIVO"
                            : "❌ Tu plan NO está ACTIVO.\n📞 Comunícate al 945386826",
                        style: TextStyle(
                          color: isActive ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStyledCard({
    required ThemeData theme,
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withAlpha((0.12 * 255).toInt()),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                ...children,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.black54)),
          ),
        ],
      ),
    );
  }

  Widget _buildImageCard(String imagePath) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(imagePath, fit: BoxFit.cover, height: 150),
      ),
    );
  }

  Widget _buildSplitCard({
    required ThemeData theme,
    required String title,
    required String imagePath,
    void Function()? onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withAlpha((0.12 * 255).toInt()),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: Image.asset(imagePath, fit: BoxFit.cover, height: 80),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
