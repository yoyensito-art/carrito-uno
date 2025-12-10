class Product {
  final int id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;
  final int subcategoriaId;
  final String? rutaImagen; // puede ser null
  final String createdAt;

  Product({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
    required this.subcategoriaId,
    this.rutaImagen, // opcional
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.parse(json['id'].toString()),
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      precio: double.parse(json['precio'].toString()),
      stock: int.parse(json['stock'].toString()),
      subcategoriaId: int.parse(json['subcategoria_id'].toString()),
      rutaImagen: json['ruta_imagen'], // puede ser null
      createdAt: json['created_at'],
    );
  }
}
