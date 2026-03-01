import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutasinversionesaliaga/service/perfil_service.dart';

class PerfilVendedorPage extends StatefulWidget {
  const PerfilVendedorPage({super.key});

  @override
  State<PerfilVendedorPage> createState() => _PerfilVendedorPageState();
}

class _PerfilVendedorPageState extends State<PerfilVendedorPage> {
  //String _nombre = "Cargando...";
  String _rol = "Trabajador";
  String _email = "...";

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

Future<void> _cargarDatos() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token') ?? ''; 
  
  // Usamos el servicio en lugar de solo leer el disco local
  final perfilService = PerfilService(); 
  final datos = await perfilService.obtenerPerfil(token);

  if (datos != null) {
    setState(() {
      //_nombre = datos['nombre_usuario'] ?? "Usuario";
      _rol = datos['rol']?.toUpperCase() ?? "VENDEDOR";
      _email = datos['email'] ?? "Sin correo";
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 30),
            // Avatar y Nombre
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.person, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 15),
           // Text(_nombre, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
           // const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: Text(_rol, style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
            
            const SizedBox(height: 40),
            
            // Sección de Datos (LECTURA)
            _buildDataCard(Icons.badge_outlined, "Rol en la empresa", _rol),
            _buildDataCard(Icons.email_outlined, "Correo Electrónico", _email),
            _buildDataCard(Icons.security, "Estado de cuenta", "Activo / Verificado"),
            
            const SizedBox(height: 30),
            
            // Nota Informativa
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.white38),
                  SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      "Para modificar tus datos personales, por favor contacta con el Administrador General.",
                      style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCard(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.orangeAccent, size: 20),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white24, fontSize: 10)),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          )
        ],
      ),
    );
  }
}