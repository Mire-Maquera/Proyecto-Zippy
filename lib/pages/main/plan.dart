import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/pages/main_page.dart';

class Plan extends StatefulWidget {
  const Plan({super.key});

  @override
  State<Plan> createState() => _PlanState();
}

class _PlanState extends State<Plan> {
  final user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic>? personData;
  Map<String, dynamic>? planData;
  Map<String, dynamic>? billingData;
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    if (user == null || user!.email == null) {
      setState(() {
        loading = false;
        errorMessage = 'Usuario no autenticado.';
      });
      return;
    }

    try {
      final dniSnapshot = await FirebaseFirestore.instance
          .collection('people')
          .where('email', isEqualTo: user!.email)
          .limit(1)
          .get();

      if (dniSnapshot.docs.isEmpty) {
        setState(() {
          loading = false;
          errorMessage = 'No se encontró el perfil del usuario.';
        });
        return;
      }

      final dni = dniSnapshot.docs.first['dni'];
      personData = dniSnapshot.docs.first.data();

      final planSnapshot = await FirebaseFirestore.instance
          .collection('plan')
          .where('dni', isEqualTo: dni)
          .limit(1)
          .get();

      final billingSnapshot = await FirebaseFirestore.instance
          .collection('billing-cycle')
          .where('dni', isEqualTo: dni)
          .limit(1)
          .get();

      setState(() {
        planData = planSnapshot.docs.isNotEmpty
            ? planSnapshot.docs.first.data()
            : null;
        billingData = billingSnapshot.docs.isNotEmpty
            ? billingSnapshot.docs.first.data()
            : null;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        errorMessage = 'Ocurrió un error al cargar los datos.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mi plan'),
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
        body: Center(child: Text(errorMessage!)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi plan'),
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (planData != null) _buildPlanCard(theme),
              const SizedBox(height: 16),
              if (billingData != null) _buildBillingCard(theme),
              const SizedBox(height: 16),
              _buildEmailCard(theme),
              const SizedBox(height: 16),
              _buildImageOnlyCard(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  String formatDate(DateTime date) {
    return DateFormat("d 'de' MMMM 'de' yyyy", 'es_ES').format(date);
  }

  Widget _buildPlanCard(ThemeData theme) {
    return _buildStyledCard(
      theme: theme,
      icon: Icons.home,
      title: planData!['name_plan'] ?? 'Plan sin nombre',
      children: [
        _buildInfoText('Código de pago', planData!['code_pay'] ?? '---'),
        _buildInfoText(
          'Velocidad',
          '${planData!['velocity_ethernet'] ?? '0'} Mbps',
        ),
        _buildInfoText('Precio', 'S/ ${planData!['cost'] ?? '0.00'}'),
      ],
    );
  }

  Widget _buildBillingCard(ThemeData theme) {
    final dateIssue = billingData!['date_issue']?.toDate();
    final dateExp = billingData!['date_expiration']?.toDate();

    return _buildStyledCard(
      theme: theme,
      icon: Icons.receipt_long,
      title: 'Ciclo de Facturación',
      children: [
        _buildInfoText('Código', billingData!['code_receipt'] ?? '---'),
        _buildInfoText(
          'Ciclo',
          billingData!['cycle_number']?.toString() ?? '---',
        ),
        _buildInfoText(
          'Fecha emisión',
          dateIssue != null ? formatDate(dateIssue) : '---',
        ),
        _buildInfoText(
          'Vencimiento',
          dateExp != null ? formatDate(dateExp) : '---',
        ),
      ],
    );
  }

  Widget _buildEmailCard(ThemeData theme) {
    return _buildStyledCard(
      theme: theme,
      icon: Icons.email,
      title: 'Recibo Digital',
      children: [
        ElevatedButton.icon(
          icon: Icon(Icons.edit, color: theme.colorScheme.onPrimary),
          label: Text(
            'Correo: ${personData?['email_receipt'] ?? 'No definido'}',
            style: TextStyle(color: theme.colorScheme.onPrimary),
          ),
          onPressed: editarCorreo,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            backgroundColor: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  void editarCorreo() async {
    final controller = TextEditingController(
      text: personData?['email_receipt'] ?? user?.email ?? '',
    );

    final nuevoCorreo = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Editar correo para recibos'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Nuevo correo electrónico',
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final input = controller.text.trim();
                if (!isValidEmail(input)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Correo inválido')),
                  );
                  return;
                }
                Navigator.pop(context, input);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (nuevoCorreo != null && nuevoCorreo != personData?['email_receipt']) {
      try {
        final dni = personData!['dni'];
        final snapshot = await FirebaseFirestore.instance
            .collection('people')
            .where('dni', isEqualTo: dni)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          await snapshot.docs.first.reference.update({
            'email_receipt': nuevoCorreo,
          });
          setState(() {
            personData!['email_receipt'] = nuevoCorreo;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Correo actualizado correctamente. Los recibos se enviarán a "$nuevoCorreo"',
              ),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al actualizar: $e')));
      }
    }
  }

  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  Widget _buildImageOnlyCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset(
        'assets/promo_banner.png',
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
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
}
