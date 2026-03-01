import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';
import 'package:rutasinversionesaliaga/service/vendedor_service.dart';

class ListaPedidosVendedorPage extends StatefulWidget {
  const ListaPedidosVendedorPage({super.key});

  @override
  State<ListaPedidosVendedorPage> createState() => _ListaPedidosVendedorPageState();
}

class _ListaPedidosVendedorPageState extends State<ListaPedidosVendedorPage> {
  final VendedorService _vendedorService = VendedorService();
  List<PedidoModel> _pedidos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';
    
    final lista = await _vendedorService.getPedidosAsignados(token);
    setState(() {
      _pedidos = lista;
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
            const Text(
              "MIS ENTREGAS PENDIENTES",
              style: TextStyle(
                color: Colors.white, 
                fontSize: 18, 
                fontWeight: FontWeight.w300, 
                letterSpacing: 3
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                : _pedidos.isEmpty 
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _cargarPedidos,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        itemCount: _pedidos.length,
                        itemBuilder: (context, index) => _PedidoCardVendedor(pedido: _pedidos[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        "NO TIENES PEDIDOS\nASIGNADOS POR AHORA",
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white24, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PedidoCardVendedor extends StatefulWidget {
  final PedidoModel pedido;
  const _PedidoCardVendedor({required this.pedido});

  @override
  State<_PedidoCardVendedor> createState() => _PedidoCardVendedorState();
}

class _PedidoCardVendedorState extends State<_PedidoCardVendedor> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.pedido;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          // CABECERA DEL PEDIDO (Siempre visible)
          ListTile(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            leading: const CircleAvatar(
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.local_shipping, color: Colors.white, size: 20),
            ),
            title: Text("Pedido #${p.idPedido}", 
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text("${p.cliente?.nombreCliente} ${p.cliente?.apellidoCliente}", 
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
            trailing: Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              color: Colors.white38,
            ),
          ),

          // CUERPO DETALLADO (Visible al expandir)
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Colors.white10),
                  _infoRow(Icons.person, "CLIENTE", "${p.cliente?.nombreCliente} ${p.cliente?.apellidoCliente}"),
                  _infoRow(Icons.phone, "TELÉFONO", p.cliente?.telefonoCliente ?? "Sin teléfono"),
                  _infoRow(Icons.location_on, "DIRECCIÓN", p.tempDireccion ?? "Sin dirección"),
                  _infoRow(Icons.explore, "REFERENCIA", p.tempReferencia ?? "Sin referencia"),
                  _infoRow(Icons.calendar_today, "FECHA", p.fecha),
                  
                  const SizedBox(height: 15),
                  const Text("PRODUCTOS:", 
                    style: TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  
                  // Lista de productos
                  ...p.detalles.map((d) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text("• ${d.cantidad}x ${d.nombre}", 
                      style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  )),

                  const SizedBox(height: 25),
                  
                  // BOTONES DE ACCIÓN
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _isExpanded = false),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white24),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("VOLVER", style: TextStyle(color: Colors.white70)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // Navegamos al mapa pasando el objeto pedido completo
                            context.push('/Vendedor_Mapa', extra: p);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.greenAccent.shade700,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text("INICIAR ENTREGA", 
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white38),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white24, fontSize: 9, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}