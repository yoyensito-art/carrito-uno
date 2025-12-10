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

      print('statusCode: ${res.statusCode}');
      print('body: ${res.body}');

      if (res.statusCode == 200) {
        final List jsonData = json.decode(
          res.body,
        ); // PHP devuelve array directo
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

  // OBTENER UN PRODUCTO ESPECÍFICO
  static Future<Product> getProduct(int id) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/get_product.php?id=$id'));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data['success']) {
          return Product.fromJson(data['product']);
        } else {
          throw Exception(data['message']);
        }
      } else {
        throw Exception(
          'Error al cargar el producto, statusCode: ${res.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error de comunicación con el servidor: $e');
    }
  }
}
