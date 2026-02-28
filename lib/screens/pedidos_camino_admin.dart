import 'package:flutter/material.dart';
import 'package:rutasinversionesaliaga/service/admin_service.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';

class AdminEnCaminoPage extends StatefulWidget {
  const AdminEnCaminoPage({super.key});

  @override
  State<AdminEnCaminoPage> createState() => _AdminEnCaminoPageState();
}

class _AdminEnCaminoPageState extends State<AdminEnCaminoPage> {
  final AdminService _adminService = AdminService();
  Future<List<PedidoModel>>? _pedidosFuture;

  @override
  void initState() {
    super.initState();
    _fetchPedidos();
  }

  void _fetchPedidos() {
    setState(() {
      _pedidosFuture = _adminService.getPedidosPorEstado('enviado').then((dynamic lista) {
        return (lista as List).map((e) => PedidoModel.fromJson(e)).toList();
      });
    });
  }

  Future<void> _finalizarPedido(int idPedido) async {
    bool success = await _adminService.actualizarEstadoPedido(idPedido, 'entregado');
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("¡Pedido marcado como ENTREGADO!"), backgroundColor: Colors.blue),
        );
        _fetchPedidos(); 
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text("PEDIDOS EN RUTA", 
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<PedidoModel>>(
                future: _pedidosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No hay pedidos en ruta actualmente", style: TextStyle(color: Colors.white54)));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) => _buildEnCaminoCard(snapshot.data![index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

// ... (imports y lógica de fetch iguales)

  Widget _buildEnCaminoCard(PedidoModel pedido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFC4C4C4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.directions_bike, color: Colors.black87),
        title: Text("PEDIDO N° ${pedido.idPedido}", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        subtitle: Text("Cliente: ${pedido.cliente?.nombreCliente ?? 'N/A'}", style: const TextStyle(color: Colors.black54)),
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INFO DETALLADA DE ENTREGA
                _rowInfo(Icons.location_on, "Distrito: ${pedido.distrito?.nombre ?? 'N/A'}"),
                _rowInfo(Icons.home, "Dirección: ${pedido.tempDireccion}"),
                _rowInfo(Icons.explore, "Ref: ${pedido.tempReferencia}"),
                const SizedBox(height: 15),

                // Info del Repartidor (ENCARGADO CORREGIDO)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(10)),
                  child: Row(
                    children: [
                      const CircleAvatar(backgroundColor: Colors.black12, child: Icon(Icons.delivery_dining, color: Colors.black)),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("VENDEDOR / ENCARGADO:", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          Text(pedido.nombreEncargado, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _finalizarPedido(pedido.idPedido),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("CONFIRMAR ENTREGA FINAL", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
  Widget _rowInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.black87, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}