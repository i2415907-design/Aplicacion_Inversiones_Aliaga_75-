import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutasinversionesaliaga/service/pedido_service.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';

class RecibidosPedidoPage extends StatefulWidget {
  const RecibidosPedidoPage({super.key});

  @override
  State<RecibidosPedidoPage> createState() => _RecibidosPedidoPageState();
}

class _RecibidosPedidoPageState extends State<RecibidosPedidoPage> {
  final PedidoService _pedidoService = PedidoService();
  Future<List<PedidoModel>>? _pedidosRecibidos;

  @override
  void initState() {
    super.initState();
    _loadRecibidos();
  }

  Future<void> _loadRecibidos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');
    if (token != null) {
      setState(() {
        // Obtenemos todos y filtramos por estado 'entregado'
        _pedidosRecibidos = _pedidoService.getMisPedidos(token).then(
          (list) => list.where((p) => p.estado.toLowerCase() == 'entregado').toList()
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),
            const Text(
              "RECIBIDOS",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w300,
                letterSpacing: 4,
              ),
            ),
            const Text(
              "HISTORIAL DE PEDIDOS FINALIZADOS",
              style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1.2),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: FutureBuilder<List<PedidoModel>>(
                future: _pedidosRecibidos,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF2ECC71)));
                  }
                  
                  final pedidos = snapshot.data ?? [];

                  if (pedidos.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: pedidos.length + 1, // +1 para el mensaje final
                    itemBuilder: (context, index) {
                      if (index == pedidos.length) {
                        return _buildEndMessage();
                      }
                      return _buildReceivedCard(pedidos[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceivedCard(PedidoModel pedido) {
    // Tomamos el primer producto para la imagen/icono del card

    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("PEDIDO N°${pedido.idPedido} • ${pedido.detalles.length} Prods.",
              style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 15),
          
          Row(
            children: [
              Container(
                height: 60,
                width: 60,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.inventory_2_outlined, color: Colors.white38, size: 30),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  pedido.detalles.map((e) => e.nombre).join(", "),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              )
            ],
          ),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.all(15),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Entregado en:", style: TextStyle(color: Colors.white38, fontSize: 11)),
                const SizedBox(height: 5),
                Text(
                  "${pedido.tempDireccion}\nRef: ${pedido.tempReferencia}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2ECC71).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2ECC71).withOpacity(0.5)),
                ),
                child: const Text("ENTREGADO",
                    style: TextStyle(color: Color(0xFF2ECC71), fontSize: 9, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Finalizado el: ${pedido.fecha}",
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text("AÚN NO TIENES\nPEDIDOS RECIBIDOS",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white10, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
    );
  }

  Widget _buildEndMessage() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 30),
      child: Center(
        child: Text("HISTORIAL COMPLETO",
            style: TextStyle(color: Colors.white10, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
    );
  }
}