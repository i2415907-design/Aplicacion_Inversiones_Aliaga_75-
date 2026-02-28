import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <--- IMPORTANTE
import 'package:rutasinversionesaliaga/screens/Inicio_sesion.dart';
import 'package:rutasinversionesaliaga/screens/mis_pedidos_cliente.dart';
import 'package:rutasinversionesaliaga/screens/my_homepage.dart';
import 'package:rutasinversionesaliaga/screens/notificaciones_cliente.dart';
import 'package:rutasinversionesaliaga/screens/perfil_cliente.dart';
import 'package:rutasinversionesaliaga/screens/recibidos_cliente.dart';
import 'package:rutasinversionesaliaga/screens/registro_sesion.dart';
import 'package:rutasinversionesaliaga/screens/seguimiento_cliente.dart';
import 'package:rutasinversionesaliaga/screens/seguimiento_cliente_map.dart';
import 'package:rutasinversionesaliaga/screens/pedidos_pendientes_admin.dart';
import 'package:rutasinversionesaliaga/screens/pedidos_camino_admin.dart';
import 'package:rutasinversionesaliaga/screens/pedidos_finalizados_admin.dart';
import 'package:rutasinversionesaliaga/screens/perfil_admin.dart';
import 'package:rutasinversionesaliaga/screens/notificaciones_admin.dart';
void main() {
  runApp(const MyApp());
}

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  // Cargamos el rol guardado para decidir qué menú mostrar
  Future<void> _checkRole() async {
    final prefs = await SharedPreferences.getInstance();
final String? storedRole = prefs.getString('user_role');
    
    if (mounted) {
      setState(() {
        _userRole = storedRole;
      });
    }
    
  }

  @override
  Widget build(BuildContext context) {
    bool isAdmin = (_userRole == 'admin' || _userRole == 'admin_general');

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white.withOpacity(0.05), height: 1.0),
        ),

        // ICONO MENÚ DINÁMICO (Izquierda)
        leading: PopupMenuButton<String>(
          icon: Icon(Icons.menu_rounded, color: Colors.white.withOpacity(0.8), size: 28),
          offset: const Offset(0, 55),
          color: const Color(0xFF252545),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.white.withOpacity(0.1)),
          ),
          onSelected: (route) => context.go(route),
          itemBuilder: (context) => isAdmin 
            ? [ // OPCIONES PARA ADMIN
                _buildPopupItem('/Admin_Pendientes', Icons.pending_actions, 'Pendientes'),
                _buildPopupItem('/Admin_Camino', Icons.local_shipping_outlined, 'En Camino'),
                _buildPopupItem('/Admin_Finalizados', Icons.check_circle_outline, 'Finalizados'),
              ]
            : [ // OPCIONES PARA CLIENTE
                _buildPopupItem('/Pedidos', Icons.inventory_2_outlined, 'Mis Pedidos'),
                _buildPopupItem('/Pedido_cliente', Icons.near_me_outlined, 'Seguimiento'),
                _buildPopupItem('/Recibidos', Icons.archive_outlined, 'Recibidos'),
              ],
        ),

        title: GestureDetector(
          onTap: () => context.go(isAdmin ? '/Admin_Pendientes' : '/Pedidos'),
          child: Image.asset('assets/images/solologo.png', height: 35),
        ),

        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.account_circle_outlined, color: Colors.white.withOpacity(0.8), size: 28),
            offset: const Offset(0, 55),
            color: const Color(0xFF252545),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            onSelected: (route) async {
              if (route == '/salir') {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear(); // Limpiar datos al salir
                if (mounted) context.go('/Homepage');
              } else {
                context.go(route);
              }
            },
            itemBuilder: (context) => [
              _buildPopupItem(isAdmin ? '/Admin_Perfil' : '/Perfil', Icons.person_outline, 'Mi Perfil'),
              _buildPopupItem(isAdmin ? '/Admin_Notificaciones' : '/Notificaciones', Icons.notifications_none_outlined, 'Notificaciones'),
              const PopupMenuDivider(height: 1),
              _buildPopupItem('/salir', Icons.logout_rounded, 'Cerrar Sesión', isDestructive: true),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: widget.child,
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value, IconData icon, String text, {bool isDestructive = false}) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: isDestructive ? Colors.redAccent : Colors.white70),
          const SizedBox(width: 15),
          Text(text, style: TextStyle(color: isDestructive ? Colors.redAccent : Colors.white, fontSize: 14)),
        ],
      ),
    );
  }
}

// ROUTER
final GoRouter _router = GoRouter(
  initialLocation: '/Homepage',
  routes: [
    GoRoute(path: '/Homepage', builder: (context, state) => const MyHomePage(title: "Inversiones Aliaga")),
    GoRoute(path: '/Inicio_sesion', builder: (context, state) => const InicioSesionPage()),
    GoRoute(path: '/Registrarse', builder: (context, state) => const RegistroSesionPage()),

    ShellRoute(
      builder: (context, state, child) => MainLayout(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const MyHomePage(title: "Inversiones Aliaga")),
        GoRoute(path: '/Pedidos', builder: (context, state) => const Pedidos_clientePage()),
        GoRoute(path: '/Pedido_cliente', builder: (context, state) => const SeguimientoPedidoPage(pedido_id: 7)),
        GoRoute(path: '/Recibidos', builder: (context, state) => const RecibidosPedidoPage()),
        GoRoute(path: '/Perfil', builder: (context, state) => const PerfilClientePage()),
        GoRoute(path: '/Notificaciones', builder: (context, state) => const NotificacionesClientePage()),
        GoRoute(path: '/Seguimiento_mapa', builder: (context, state) => const SeguimientoPedidoMapaPage()),
        
        // RUTAS ADMIN
        GoRoute(path: '/Admin_Pendientes', builder: (context, state) => const AdminPendientesPage()),
        GoRoute(path: '/Admin_Camino', builder: (context, state) => const AdminEnCaminoPage()),
        GoRoute(path: '/Admin_Finalizados', builder: (context, state) => const AdminFinalizadosPage()),
        GoRoute(path: '/Admin_Perfil', builder: (context, state) => const PerfilAdminPage()),
        GoRoute(path: '/Admin_Notificaciones', builder: (context, state) => const NotificacionesAdminPage()),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
    );
  }
}