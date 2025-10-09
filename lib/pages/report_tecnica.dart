import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Para kIsWeb
import 'package:http/http.dart' as http;
import 'dart:convert';

class ReportTecnica extends StatefulWidget {
  const ReportTecnica({super.key});

  @override
  State<ReportTecnica> createState() => _ReportTecnicaState();
}

class _ReportTecnicaState extends State<ReportTecnica> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _numeroContactoController =
      TextEditingController();
  final TextEditingController _otroMotivoController = TextEditingController();

  String? _address;
  String? _errorFecha;
  int? _dni;
  String? _motivo;
  DateTime? _fechaProblema;
  XFile? _imagenFile;
  Uint8List? _webImageBytes;
  bool _esOtro = false;

  final List<String> _motivos = [
    "Sin acceso a internet",
    "Internet muy lento",
    "Cortes frecuentes",
    "Cableado dañado o conexiones sueltas en la instalación interna",
    "Problemas con el router",
    "Otro",
  ];

  @override
  void initState() {
    super.initState();
    obtenerDatosUsuario();
  }

  Future<void> obtenerDatosUsuario() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final querySnapshot = await FirebaseFirestore.instance
        .collection('people')
        .where('email', isEqualTo: user.email)
        .limit(1)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      final data = querySnapshot.docs.first.data();
      setState(() {
        _dni = data['dni'];
        _address = data['address'];
      });
    }
  }

  Future<void> _seleccionarFecha() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _fechaProblema = picked;
      });
    }
  }

  Future<void> _seleccionarImagen() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imagenFile = picked;
      });

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
        });
      }
    }
  }

  Future<String?> _subirImagenACloudinary() async {
    if (_imagenFile == null) return null;

    const cloudName = 'db2i5nsov';
    const uploadPreset = 'zippy-project';

    final url = Uri.parse(
      "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
    );

    http.MultipartRequest request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset;

    if (kIsWeb) {
      final bytes = _webImageBytes;
      if (bytes == null) return null;

      final multipartFile = http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: 'upload.jpg',
      );
      request.files.add(multipartFile);
    } else {
      final file = File(_imagenFile!.path);
      request.files.add(await http.MultipartFile.fromPath('file', file.path));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['secure_url'];
    } else {
      return null;
    }
  }

  Future<void> _enviarReporte() async {
    setState(() {
      _errorFecha = _fechaProblema == null
          ? 'Debe seleccionar una fecha'
          : null;
    });

    if (!_formKey.currentState!.validate() ||
        _dni == null ||
        _fechaProblema == null) {
      return;
    }

    String? urlImagen;
    if (_imagenFile != null) {
      urlImagen = await _subirImagenACloudinary();
    }

    String generarCodigoReporte(int longitud) {
      const caracteres =
          'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
      final rand = DateTime.now().millisecondsSinceEpoch;
      final random = rand.toString().split('').reversed.toList()..shuffle();
      return List.generate(
        longitud,
        (index) =>
            caracteres[random[index % random.length].codeUnitAt(0) %
                caracteres.length],
      ).join();
    }

    final codigo = generarCodigoReporte(6);
    final docRef = FirebaseFirestore.instance.collection('reports').doc();

    await docRef.set({
      'dni': _dni,
      'reason': _esOtro ? _otroMotivoController.text : _motivo,
      'date-error': _fechaProblema,
      'contact_number': int.parse(_numeroContactoController.text),
      'image': urlImagen ?? '',
      'report-code': codigo,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reporte enviado con éxito\nCódigo: $codigo')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reporte técnico")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _dni == null || _address == null
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildCardInfo("Dirección", _address!),
                    _buildCardInfo("DNI", _dni.toString()),

                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: "Seleccione su motivo",
                      ),
                      items: _motivos
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _motivo = value;
                          _esOtro = value == "Otro";
                        });
                      },
                      validator: (value) =>
                          value == null ? "Campo obligatorio" : null,
                    ),

                    if (_esOtro)
                      TextFormField(
                        controller: _otroMotivoController,
                        maxLength: 200,
                        decoration: const InputDecoration(
                          labelText: "Describa su motivo",
                        ),
                        validator: (value) {
                          if (_esOtro && (value == null || value.isEmpty)) {
                            return "Describa el motivo";
                          }
                          return null;
                        },
                      ),

                    const SizedBox(height: 16),
                    _buildCardFecha(),

                    const SizedBox(height: 16),
                    _buildCardCampo(
                      label: "Número de contacto",
                      icon: Icons.phone,
                      controller: _numeroContactoController,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return "Campo obligatorio";
                        } else if (v.length != 9 ||
                            !RegExp(r'^\d{9}$').hasMatch(v)) {
                          return "Debe tener 9 dígitos numéricos";
                        }
                        return null;
                      },
                      inputType: TextInputType.phone,
                    ),

                    const SizedBox(height: 16),
                    _buildCardAdjuntar(),

                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _enviarReporte,
                      child: const Text("Enviar reporte"),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Regresar"),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCardInfo(String title, String content) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        subtitle: Text(content),
        leading: const Icon(Icons.info),
      ),
    );
  }

  Widget _buildCardCampo({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType inputType = TextInputType.text,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
          ),
          keyboardType: inputType,
          validator: validator,
        ),
      ),
    );
  }

  Widget _buildCardFecha() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_today),
            title: Text(
              _fechaProblema == null
                  ? "Seleccione la fecha del problema"
                  : "Desde: ${_fechaProblema!.day}/${_fechaProblema!.month}/${_fechaProblema!.year}",
            ),
            onTap: _seleccionarFecha,
          ),
        ),
        if (_errorFecha != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              _errorFecha!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
      ],
    );
  }

  Widget _buildCardAdjuntar() {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.image),
            title: const Text("Adjuntar imagen"),
            subtitle: Text(
              _imagenFile != null
                  ? "Imagen seleccionada"
                  : "Ninguna imagen seleccionada",
            ),
            onTap: _seleccionarImagen,
          ),
          if (_imagenFile != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: kIsWeb
                  ? Image.memory(_webImageBytes!, height: 150)
                  : Image.file(File(_imagenFile!.path), height: 150),
            ),
        ],
      ),
    );
  }
}
