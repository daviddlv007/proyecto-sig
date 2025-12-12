
import 'package:flutter/material.dart';
import 'package:trufi_core/base/widgets/drawer/trufi_drawer.dart';

class HelpPage extends StatelessWidget {
  static const String route = "/Help";

  final Widget Function(BuildContext) drawerBuilder;

  const HelpPage({Key? key, required this.drawerBuilder}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ayuda"),
      ),
      drawer: drawerBuilder(context),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildItem(context, Icons.search, "Buscar Rutas", 
            "Ingresa tu origen y destino en la barra de búsqueda. Puedes usar tu ubicación actual."),
          _buildItem(context, Icons.map, "Mapa", 
            "Navega por el mapa para ver paradas y rutas cercanas."),
          _buildItem(context, Icons.directions_bus, "Ver Líneas", 
            "Usa el menú 'Lista de transporte' para ver el recorrido completo de cualquier micro."),
          _buildItem(context, Icons.star, "Favoritos", 
            "Guarda tus lugares frecuentes (Casa, Trabajo) para planificar más rápido."),
          const SizedBox(height: 20),
          _buildItem(context, Icons.info_outline, "Sobre la App", 
            "Esta aplicación facilita el transporte público en Santa Cruz de la Sierra."),
        ],
      ),
    );
  }

  Widget _buildItem(BuildContext context, IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 30, color: Theme.of(context).primaryColor),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(desc, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
