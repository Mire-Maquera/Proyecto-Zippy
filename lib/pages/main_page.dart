import 'package:flutter_application_1/pages/main/home_page.dart';
import 'package:flutter_application_1/pages/main/visita_tecnica.dart';
import 'package:flutter_application_1/pages/main/plan.dart';
import 'package:flutter_application_1/pages/main/perfil.dart';
import 'package:flutter/material.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int paginaActual = 0;

  void cambiarPagina(int nuevaPagina) {
    setState(() {
      paginaActual = nuevaPagina;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [
        HomePage(onChangePage: cambiarPagina),
        VisitaTecnica(),
        Plan(),
        PerfilScreen(),
      ][paginaActual],
      key: ValueKey(paginaActual),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() {
            paginaActual = index;
          });
        },
        selectedIndex: paginaActual,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.router), label: 'Soporte'),
          NavigationDestination(icon: Icon(Icons.speed), label: 'Mi plan'),
          NavigationDestination(
            icon: Icon(Icons.account_circle),
            label: 'Mi perfil',
          ),
        ],
      ),
    );
  }
}
