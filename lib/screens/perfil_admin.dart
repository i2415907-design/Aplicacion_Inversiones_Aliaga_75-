import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutasinversionesaliaga/service/perfil_service.dart';

class PerfilAdminPage extends StatefulWidget {
  const PerfilAdminPage({super.key});

  @override
  State<PerfilAdminPage> createState() => _PerfilAdminPageState();
}

class _PerfilAdminPageState extends State<PerfilAdminPage> {
  final PerfilService _perfilService = PerfilService();
  final TextEditingController _actualController = TextEditingController();
  final TextEditingController _nuevaController = TextEditingController();
  
  String _emailUser = "Cargando...";
  String _rolUser = "Administrador";
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final prefs = await SharedPreferences.getInstance();
    // CAMBIO AQUÍ: Usamos 'auth_token' igual que en tu PerfilCliente
    final token = prefs.getString('auth_token') ?? ''; 
    
    final datos = await _perfilService.obtenerPerfil(token);
    if (datos != null) {
      setState(() {
        _emailUser = datos['email'] ?? 'Sin correo';
        _rolUser = datos['rol']?.toUpperCase() ?? 'ADMIN';
      });
    }
  }

  Future<void> _actualizar() async {
    if (_actualController.text.isEmpty || _nuevaController.text.isEmpty) {
      _showMsg("Completa los campos de seguridad", Colors.orange);
      return;
    }

    setState(() => _isUpdating = true);
    final prefs = await SharedPreferences.getInstance();
    // CAMBIO AQUÍ TAMBIÉN: 'auth_token'
    final token = prefs.getString('auth_token') ?? '';

    final res = await _perfilService.cambiarPassword(
      token, _actualController.text, _nuevaController.text
    );

    _showMsg(res['mensaje'], res['success'] ? Colors.green : Colors.redAccent);
    
    if (res['success']) {
      _actualController.clear();
      _nuevaController.clear();
    }
    setState(() => _isUpdating = false);
  }

  void _showMsg(String text, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token'); // Eliminamos el token específico
    if (mounted) context.go("/");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.admin_panel_settings, color: Colors.white24, size: 80),
              const SizedBox(height: 10),
              Text(
                "PERFIL $_rolUser",
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 3),
              ),
              const SizedBox(height: 40),

              _inputField("CORREO DE ACCESO", _emailUser, isReadOnly: true),
              const SizedBox(height: 20),
              _inputField("CONTRASEÑA ACTUAL", "********", controller: _actualController, isPass: true),
              const SizedBox(height: 20),
              _inputField("NUEVA CONTRASEÑA", "Mínimo 6 caracteres", controller: _nuevaController, isPass: true),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isUpdating ? null : _actualizar, // Nombre corregido
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3498DB),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: _isUpdating 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("ACTUALIZAR CREDENCIALES", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              
              TextButton(
                onPressed: _logout,
                child: const Text("CERRAR SESIÓN ADMINISTRATIVA", style: TextStyle(color: Colors.redAccent, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField(String label, String hint, {bool isReadOnly = false, bool isPass = false, TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: isReadOnly,
          obscureText: isPass,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white12),
            filled: true,
            fillColor: Colors.black26,
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.blueAccent, width: 1)),
          ),
        ),
      ],
    );
  }
}