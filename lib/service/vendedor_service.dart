import 'package:dio/dio.dart';
import 'package:rutasinversionesaliaga/models/pedido_model.dart';

class VendedorService {
  final Dio _dio = Dio();
  final String baseUrl = "https://inversionesaliaga.com/v1";

  // Obtener pedidos asignados al trabajador
// vendedor_service.dart

Future<List<PedidoModel>> getPedidosAsignados(String token) async {
  try {
    final response = await _dio.get('$baseUrl/vendedor/mis-pedidos', 
      queryParameters: {'token': token});
    
    // Verificamos si response.data es una lista
    if (response.data is List) {
      return (response.data as List)
          .map((p) => PedidoModel.fromJson(p))
          .toList();
    }
    return [];
  } catch (e) {
    print("Error en service: $e");
    return [];
  }
}

  // Actualizar estado a "En camino"
  Future<bool> iniciarRuta(String token, int idPedido) async {
    try {
      await _dio.post('$baseUrl/vendedor/iniciar-ruta', 
        queryParameters: {'token': token},
        data: {'id_pedido': idPedido});
      return true;
    } catch (e) {
      return false;
    }
  }

  // Finalizar entrega con evidencia (Multipart)
Future<bool> finalizarEntrega(String token, int idPedido, String imagePath) async {
  try {
    // 1. Datos del formulario
    FormData formData = FormData.fromMap({
      "id_pedido": idPedido,
      "estado": "entregado",
    });

    // 2. Adjuntar archivo solo si existe el path
    if (imagePath.isNotEmpty) {
      formData.files.add(MapEntry(
        "foto_evidencia", 
        await MultipartFile.fromFile(imagePath),
      ));
    }

    // 3. Petición POST correcta
    final response = await _dio.post(
      '$baseUrl/vendedor/completar-pedido', // Ruta exacta de api.php
      data: formData,
      queryParameters: {'token': token}, // Importante para tu middleware api.key
      options: Options(headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      }),
    );

    return response.statusCode == 200;
  } catch (e) {
    print("Error detallado en finalizarEntrega: $e");
    return false;
  }
}
  Future<bool> cancelarEntrega(String token, int idPedido, String motivo) async {
  try {
    await _dio.post('$baseUrl/vendedor/cancelar-entrega', 
      queryParameters: {'token': token},
      data: {
        'id_pedido': idPedido,
        'motivo': motivo,
        'nuevo_estado': 'pendiente' // Forzamos el regreso a pendiente
      }
    );
    return true;
  } catch (e) {
    return false;
  }
}
Future<List<PedidoModel>> getPedidosEntregados(String token) async {
  try {
    final response = await _dio.get('$baseUrl/vendedor/mis-entregas', 
      queryParameters: {'token': token});
    
    return (response.data as List)
        .map((p) => PedidoModel.fromJson(p))
        .toList();
  } catch (e) {
    return [];
  }
}
}