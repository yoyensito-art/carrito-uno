import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2/ProjectMarket";

  // LOGIN
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login.php'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'email': email, 'password': password},
      );
      return json.decode(res.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de comunicación con el servidor',
      };
    }
  }

  // REGISTRO
  static Future<Map<String, dynamic>> register(
    String nombre,
    String apellido,
    String email,
    String password,
  ) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/register.php'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'nombre': nombre,
          'apellido': apellido,
          'email': email,
          'password': password,
        },
      );
      return json.decode(res.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de comunicación con el servidor',
      };
    }
  }

  // OBTENER TODOS LOS PRODUCTOS
  static Future<List<Product>> getProducts() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/get_products.php'));
      if (res.statusCode == 200) {
        final List jsonData = json.decode(res.body);
        return jsonData.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception(
          'Error al cargar productos, statusCode: ${res.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error de comunicación con el servidor: $e');
    }
  }

  // ACTUALIZAR STOCK DE UN PRODUCTO
  static Future<bool> actualizarStock(int productId, int stock) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/update_stock.php'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'id': productId.toString(), 'stock': stock.toString()},
      );

      final data = json.decode(res.body);
      return data['success'] ?? false;
    } catch (e) {
      print('Error actualizarStock: $e');
      return false;
    }
  }

  // ACTUALIZAR STOCK DE VARIOS PRODUCTOS
  static Future<void> disminuirStock(List<dynamic> items) async {
    for (var item in items) {
      try {
        bool ok = await actualizarStock(item.product.id, item.cantidad);
        if (!ok)
          print(
            'No se pudo actualizar stock del producto ${item.product.nombre}',
          );
      } catch (e) {
        print(
          'Error al actualizar stock del producto ${item.product.nombre}: $e',
        );
      }
    }
  }
}
