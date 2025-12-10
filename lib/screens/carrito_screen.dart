import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/carrito_provider.dart';

class CarritoScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final carrito = Provider.of<CarritoProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Carrito de compras')),
      body: carrito.items.isEmpty
          ? Center(child: Text('El carrito está vacío'))
          : ListView.builder(
              itemCount: carrito.items.length,
              itemBuilder: (context, index) {
                final item = carrito.items[index];

                // URL completa de la imagen
                final imageUrl =
                    item.product.rutaImagen != null &&
                        item.product.rutaImagen!.isNotEmpty
                    ? 'http://10.0.2.2/ProjectMarket/img/${item.product.rutaImagen}'
                    : null;

                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    leading: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 50,
                                  height: 50,
                                  color: Colors.grey[300],
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey[700],
                                  ),
                                ),
                          )
                        : Container(
                            width: 50,
                            height: 50,
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey[700],
                            ),
                          ),
                    title: Text(item.product.nombre),
                    subtitle: Text('Cantidad: ${item.cantidad}'),
                    trailing: Text(
                      'S/. ${(item.product.precio * item.cantidad).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(10),
        height: 70,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total: S/. ${carrito.total().toStringAsFixed(2)}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton(
              onPressed: carrito.items.isEmpty
                  ? null
                  : () async {
                      // 🔹 Aquí llamamos a finalizarCompra que actualiza el stock
                      await carrito.finalizarCompra();

                      // 🔹 Mostrar mensaje de éxito
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => AlertDialog(
                          title: Text('¡Compra realizada con éxito!'),
                          content: Text(
                            'Gracias por su compra. ¡Vuelva pronto!',
                          ),
                          actions: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop(); // Cierra diálogo
                                Navigator.of(context).pop(); // Vuelve al Home
                              },
                              child: Text('Aceptar'),
                            ),
                          ],
                        ),
                      );
                    },
              child: Text('Comprar'),
            ),
          ],
        ),
      ),
    );
  }
}
