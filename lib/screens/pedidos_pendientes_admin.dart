import 'package:flutter/material.dart';
import 'package:rutasinversionesaliaga/service/admin_service.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminPendientesPage extends StatefulWidget {
  const AdminPendientesPage({super.key});

  @override
  State<AdminPendientesPage> createState() => _AdminPendientesPageState();
}

class _AdminPendientesPageState extends State<AdminPendientesPage> {
  final AdminService _adminService = AdminService();
  Future<List<PedidoModel>>? _pedidosFuture;

  @override
  void initState() {
    super.initState();
    _fetchPedidos();
  }

  void _fetchPedidos() {
    setState(() {
      // Usamos el servicio de admin para traer solo pendientes
      _pedidosFuture = _adminService.getPedidosPorEstado('pendiente').then((dynamic lista) {
        // Mapeamos el dynamic a tu PedidoModel para reusar tu lógica
        return (lista as List).map((e) => PedidoModel.fromJson(e)).toList();
      });
    });
  }

  Future<void> _cambiarEstado(int idPedido) async {
    // Cambiamos a 'enviado' para que aparezca en la siguiente pestaña
    bool success = await _adminService.actualizarEstadoPedido(idPedido, 'enviado');
    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pedido enviado a ruta"), backgroundColor: Colors.green),
        );
        _fetchPedidos(); // Refrescar lista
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
            const Text("PEDIDOS PENDIENTES", 
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<PedidoModel>>(
                future: _pedidosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF2ECC71)));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No hay pedidos pendientes", style: TextStyle(color: Colors.white54)));
                  }

                  final pedidos = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: pedidos.length,
                    itemBuilder: (context, index) => _buildPedidoAdminCard(pedidos[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

// ... (imports iguales)

  Widget _buildPedidoAdminCard(PedidoModel pedido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFC4C4C4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ExpansionTile(
        iconColor: Colors.black,
        collapsedIconColor: Colors.black,
        title: Text("PEDIDO N° ${pedido.idPedido}", 
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        subtitle: Text("Cliente: ${pedido.cliente?.nombreCliente ?? 'N/A'}", 
          style: const TextStyle(color: Colors.black54, fontSize: 13)),
        children: [
          const Divider(color: Colors.black12, indent: 15, endIndent: 15),
          
          ...pedido.detalles.map((prod) => ListTile(
            dense: true,
            leading: const Icon(Icons.shopping_basket_outlined, color: Colors.black45),
            title: Text(prod.nombre, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
            subtitle: Text("Cantidad: ${prod.cantidad}", style: const TextStyle(color: Colors.black54)),
          )).toList(),

          Padding(
            padding: const EdgeInsets.all(15),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _rowInfo(Icons.location_on, "Distrito: ${pedido.distrito?.nombre ?? 'N/A'}"),
                  _rowInfo(Icons.home, "Dirección: ${pedido.tempDireccion}"),
                  _rowInfo(Icons.explore, "Ref: ${pedido.tempReferencia}"),
                  // AGREGADO: Quién tomó el pedido originalmente
                  _rowInfo(Icons.assignment_ind, "Registrado por: ${pedido.nombreEncargado}"), 
                  const SizedBox(height: 15),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _cambiarEstado(pedido.idPedido),
                      icon: const Icon(Icons.local_shipping, color: Colors.white),
                      label: const Text("DESPACHAR PEDIDO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2ECC71),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
          Expanded(child: Text(text, style: const TextStyle(color: Colors.black87, fontSize: 13))),
        ],
      ),
    );
  }
}