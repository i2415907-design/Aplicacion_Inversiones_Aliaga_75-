import 'package:flutter/material.dart';

class NotificacionesVendedorPage extends StatelessWidget {
  const NotificacionesVendedorPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Simulación de notificaciones (Esto vendría de tu API)
    final List<Map<String, dynamic>> notificaciones = [
      {"id": 1, "titulo": "Nuevo pedido asignado", "msg": "Se te ha asignado el Pedido #1024 para hoy.", "tipo": "nuevo"},
      {"id": 2, "titulo": "Ruta Actualizada", "msg": "El cliente del Pedido #980 cambió su dirección.", "tipo": "urgente"},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text("CENTRO DE AVISOS", 
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w300, letterSpacing: 4)),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              itemCount: notificaciones.length,
              itemBuilder: (context, index) {
                final n = notificaciones[index];
                bool isUrgente = n['tipo'] == 'urgente';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isUrgente ? Colors.redAccent.withOpacity(0.1) : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: isUrgente ? Colors.redAccent.withOpacity(0.3) : Colors.white10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isUrgente ? Icons.warning_amber_rounded : Icons.notifications_active_outlined, 
                        color: isUrgente ? Colors.redAccent : Colors.orangeAccent
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n['titulo'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(n['msg'], style: const TextStyle(color: Colors.white60, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}