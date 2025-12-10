import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class CarritoItem {
  final Product product;
  int cantidad;

  CarritoItem({required this.product, this.cantidad = 1});
}

class CarritoProvider extends ChangeNotifier {
  final List<CarritoItem> _items = [];

  List<CarritoItem> get items => _items;

  void agregarAlCarrito(Product product) {
    var existing = _items.firstWhere(
      (item) => item.product.id == product.id,
      orElse: () => CarritoItem(product: product, cantidad: 0),
    );
    if (existing.cantidad == 0) {
      _items.add(CarritoItem(product: product));
    } else {
      existing.cantidad++;
    }
    notifyListeners();
  }

  void eliminarDelCarrito(Product product) {
    _items.removeWhere((item) => item.product.id == product.id);
    notifyListeners();
  }

  void cambiarCantidad(Product product, int cantidad) {
    var existing = _items.firstWhere((item) => item.product.id == product.id);
    existing.cantidad = cantidad;
    notifyListeners();
  }

  Future<void> finalizarCompra() async {
    await ApiService.disminuirStock(_items);
    _items.clear();
    notifyListeners();
  }

  /// 🔹 Aquí agregamos la función total
  double total() {
    double sum = 0;
    for (var item in _items) {
      sum += item.product.precio * item.cantidad;
    }
    return sum;
  }
}
