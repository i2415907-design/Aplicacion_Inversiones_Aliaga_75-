import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';
import 'package:rutasinversionesaliaga/service/vendedor_service.dart';

class PedidosEntregadosVendedorPage extends StatefulWidget {
  const PedidosEntregadosVendedorPage({super.key});

  @override
  State<PedidosEntregadosVendedorPage> createState() => _PedidosEntregadosVendedorPageState();
}

class _PedidosEntregadosVendedorPageState extends State<PedidosEntregadosVendedorPage> {
  final VendedorService _vendedorService = VendedorService();
  List<PedidoModel> _entregados = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    final lista = await _vendedorService.getPedidosEntregados(token);
    setState(() {
      _entregados = lista;
      _isLoading = false;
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
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent))
                : _entregados.isEmpty 
                  ? const Center(child: Text("Aún no tienes entregas registradas", style: TextStyle(color: Colors.white24)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: _entregados.length,
                      itemBuilder: (context, index) => _CardEntregaExito(pedido: _entregados[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardEntregaExito extends StatefulWidget {
  final PedidoModel pedido;
  const _CardEntregaExito({required this.pedido});

  @override
  State<_CardEntregaExito> createState() => _CardEntregaExitoState();
}

class _CardEntregaExitoState extends State<_CardEntregaExito> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.pedido;
    // Asumimos que los datos de reseña vienen en el JSON (puedes ajustar los nombres según tu API)
final double calificacion = double.tryParse(p.calificacion ?? '0') ?? 0;
    final String comentario = p.comentario ?? "Sin comentarios del cliente";
    final String urlFotoEvidencia = p.fotoEvidencia ?? "";

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.greenAccent.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          ListTile(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            leading: const Icon(Icons.check_circle, color: Colors.greenAccent),
            title: Text("Pedido #${p.idPedido}", style: const TextStyle(color: Colors.white, fontSize: 14)),
            subtitle: Text(p.cliente?.nombreCliente ?? "Cliente", style: const TextStyle(color: Colors.white38, fontSize: 11)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 14),
                const SizedBox(width: 4),
                Text(calificacion.toString(), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                Icon(_isExpanded ? Icons.expand_less : Icons.expand_more, color: Colors.white24),
              ],
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 10),
                  
                  // FOTO DE EVIDENCIA
                  if (urlFotoEvidencia.isNotEmpty)
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        image: DecorationImage(image: NetworkImage(urlFotoEvidencia), fit: BoxFit.cover),
                      ),
                    ),
                  
                  const SizedBox(height: 15),
                  const Text("RESEÑA DEL CLIENTE:", style: TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(comentario, style: const TextStyle(color: Colors.white70, fontSize: 13, fontStyle: FontStyle.italic)),
                  
                  const SizedBox(height: 15),
                  const Text("DETALLES:", style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold)),
                  Text("Fecha entrega: ${p.fecha}", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  Text("Total pagado: S/ ${p.total}", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            )
        ],
      ),
    );
  }
}