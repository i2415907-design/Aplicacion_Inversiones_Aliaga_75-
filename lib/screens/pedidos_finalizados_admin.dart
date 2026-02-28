import 'package:flutter/material.dart';
import 'package:rutasinversionesaliaga/service/admin_service.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';

class AdminFinalizadosPage extends StatefulWidget {
  const AdminFinalizadosPage({super.key});

  @override
  State<AdminFinalizadosPage> createState() => _AdminFinalizadosPageState();
}

class _AdminFinalizadosPageState extends State<AdminFinalizadosPage> {
  final AdminService _adminService = AdminService();
  Future<List<PedidoModel>>? _pedidosFuture;

  @override
  void initState() {
    super.initState();
    _fetchPedidos();
  }

  void _fetchPedidos() {
    setState(() {
      _pedidosFuture = _adminService.getPedidosPorEstado('entregado').then((dynamic lista) {
        return (lista as List).map((e) => PedidoModel.fromJson(e)).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text("HISTORIAL DE ENTREGAS", 
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<PedidoModel>>(
                future: _pedidosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No hay pedidos finalizados", style: TextStyle(color: Colors.white54)));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) => _buildFinalizadoCard(snapshot.data![index]),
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

  Widget _buildFinalizadoCard(PedidoModel pedido) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: const Color(0xFFC4C4C4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.check_circle, color: Colors.green),
        title: Text("PEDIDO N° ${pedido.idPedido}", style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Entregado por: ${pedido.nombreEncargado}"),
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _rowInfo(Icons.person, "Cliente: ${pedido.cliente?.nombreCliente ?? 'N/A'}"),
                _rowInfo(Icons.home, "Dirección: ${pedido.tempDireccion}"),
                const Divider(height: 30),
                const Text("DETALLES DE LA EXPERIENCIA:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                
                // Si tempIdDistrito es null es un ejemplo, usa tu lógica de reseña real
                pedido.total == "0" 
                  ? _buildSinResenaWidget()
                  : _buildDetalleResena(pedido),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSinResenaWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black12)
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.black54),
          SizedBox(width: 10),
          Text("El cliente aún no ha calificado este pedido.", 
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildDetalleResena(PedidoModel pedido) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Estrellas (Simulado con 5 por ahora o usa pedido.resena.calificacion)
        Row(
          children: List.generate(5, (index) => const Icon(Icons.star, color: Colors.orange, size: 20)),
        ),
        const SizedBox(height: 8),
        const Text("Excelente servicio, llegó muy rápido y el producto está en perfecto estado.",
          style: TextStyle(color: Colors.black87, fontSize: 14)),
        const SizedBox(height: 15),
        // FOTO DE ENTREGA
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            'https://via.placeholder.com/400x200', // Reemplazar por pedido.resena.imagenUrl
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 150, 
              color: Colors.black12, 
              child: const Icon(Icons.broken_image, color: Colors.black26)
            ),
          ),
        ),
      ],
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