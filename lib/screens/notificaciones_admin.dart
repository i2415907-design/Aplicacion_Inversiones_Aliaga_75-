import 'package:flutter/material.dart';

class NotificacionesAdminPage extends StatelessWidget {
  const NotificacionesAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Text(
              "CENTRO DE ALERTAS",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w300, letterSpacing: 4),
            ),
            const SizedBox(height: 30),
            
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildAdminAlert(
                    "NUEVO PEDIDO",
                    "El cliente Juan Perez ha realizado un pedido de 3 productos.",
                    Icons.shopping_cart,
                    Colors.greenAccent
                  ),
                  _buildAdminAlert(
                    "STOCK BAJO",
                    "El producto 'Audifonos Samsung' tiene menos de 5 unidades.",
                    Icons.warning_amber_rounded,
                    Colors.orangeAccent
                  ),
                  const SizedBox(height: 50),
                  const Center(
                    child: Text(
                      "NO HAY MÁS ALERTAS\nPOR REVISAR",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white10, fontSize: 14, fontWeight: FontWeight.bold),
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

  Widget _buildAdminAlert(String title, String msg, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(msg, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}