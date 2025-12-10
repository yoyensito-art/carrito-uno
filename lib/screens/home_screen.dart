import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../providers/carrito_provider.dart';
import 'carrito_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map user;
  final Function toggleTheme;

  HomeScreen({required this.user, required this.toggleTheme});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _productsFuture;
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  final TextEditingController _searchCtrl = TextEditingController();

  bool isGridView = true;
  String _sortOrder = "none";

  late String _dateMessage;

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService.getProducts();
    _dateMessage =
        "Ingreso: ${DateFormat('dd/MM/yyyy – hh:mm a').format(DateTime.now())}";
    _searchCtrl.addListener(_applyFilters);
  }

  void _applyFilters() {
    String query = _searchCtrl.text.toLowerCase();
    setState(() {
      _filteredProducts = _allProducts.where((p) {
        return p.nombre.toLowerCase().contains(query) ||
            p.descripcion.toLowerCase().contains(query);
      }).toList();
      _applySorting();
    });
  }

  void _applySorting() {
    if (_sortOrder == "asc") {
      _filteredProducts.sort((a, b) => a.precio.compareTo(b.precio));
    } else if (_sortOrder == "desc") {
      _filteredProducts.sort((a, b) => b.precio.compareTo(a.precio));
    }
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(toggleTheme: widget.toggleTheme),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carrito = Provider.of<CarritoProvider>(context);
    final bg = Theme.of(context).brightness == Brightness.dark
        ? Colors.black
        : Color(0xffF5F5F5);
    final textColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          "Bienvenido ${widget.user['nombre']}",
          style: TextStyle(color: textColor),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.brightness_6, color: textColor),
            onPressed: () => widget.toggleTheme(),
          ),
          IconButton(
            icon: Icon(Icons.logout, color: textColor),
            onPressed: () => _logout(context),
          ),
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.shopping_cart, color: textColor),
                if (carrito.items.isNotEmpty)
                  Positioned(
                    right: 0,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.red,
                      child: Text(
                        carrito.items.length.toString(),
                        style: TextStyle(fontSize: 12, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CarritoScreen()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(
              child: Text(
                "Error al cargar productos",
                style: TextStyle(color: textColor),
              ),
            );
          if (!snapshot.hasData || snapshot.data!.isEmpty)
            return Center(
              child: Text(
                "No hay productos disponibles",
                style: TextStyle(color: textColor),
              ),
            );

          if (_allProducts.isEmpty) {
            _allProducts = snapshot.data!;
            _filteredProducts = List.from(_allProducts);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _dateMessage,
                  style: TextStyle(color: textColor, fontSize: 14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: "Buscar producto...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  DropdownButton<String>(
                    value: _sortOrder,
                    items: [
                      DropdownMenuItem(
                        value: "none",
                        child: Text("Sin ordenar"),
                      ),
                      DropdownMenuItem(value: "asc", child: Text("Precio ↑")),
                      DropdownMenuItem(value: "desc", child: Text("Precio ↓")),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _sortOrder = val!;
                        _applySorting();
                      });
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      isGridView ? Icons.view_list : Icons.grid_view,
                      size: 28,
                    ),
                    onPressed: () {
                      setState(() {
                        isGridView = !isGridView;
                      });
                    },
                  ),
                ],
              ),
              Expanded(
                child: isGridView
                    ? _buildGridView(textColor, carrito)
                    : _buildListView(textColor, carrito),
              ),
            ],
          );
        },
      ),
    );
  }

  // --------- GRID VIEW ---------
  Widget _buildGridView(Color textColor, CarritoProvider carrito) {
    return GridView.builder(
      padding: EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.68, // mejor proporción para imagen+texto+botón
      ),
      itemCount: _filteredProducts.length,
      itemBuilder: (_, index) =>
          _buildCard(_filteredProducts[index], textColor, carrito),
    );
  }

  // --------- LIST VIEW ---------
  Widget _buildListView(Color textColor, CarritoProvider carrito) {
    return ListView.builder(
      padding: EdgeInsets.all(12),
      itemCount: _filteredProducts.length,
      itemBuilder: (_, index) {
        final p = _filteredProducts[index];
        return Card(
          child: ListTile(
            leading: Image.network(
              'http://10.0.2.2/ProjectMarket/img/${p.rutaImagen}',
              width: 60,
              fit: BoxFit.contain,
            ),
            title: Text(p.nombre),
            subtitle: Text(p.descripcion),
            trailing: IconButton(
              icon: Icon(Icons.add_shopping_cart, color: Colors.green),
              onPressed: p.stock > 0 ? () => carrito.agregarAlCarrito(p) : null,
              tooltip: 'Agregar al carrito',
            ),
          ),
        );
      },
    );
  }

  // --------- CARD PROFESIONAL ESTILO CATÁLOGO ---------
  Widget _buildCard(Product product, Color textColor, CarritoProvider carrito) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen 60%
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.network(
                'http://10.0.2.2/ProjectMarket/img/${product.rutaImagen}',
                fit: BoxFit.contain,
                width: double.infinity,
              ),
            ),
          ),
          // Texto 25%
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: Text(
                      product.nombre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      product.descripcion,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      "S/. ${product.precio.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Botón al fondo 15%
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                icon: Icon(Icons.add_shopping_cart, size: 18),
                label: Text('Agregar', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: EdgeInsets.symmetric(horizontal: 4),
                ),
                onPressed: product.stock > 0
                    ? () => carrito.agregarAlCarrito(product)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
