import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import 'login_screen.dart';
import 'package:intl/intl.dart';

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

  // Tamaños de texto
  final double nameFontSize = 15;
  final double descFontSize = 9;
  final double priceFontSize = 15;

  // Vista: grid o lista
  bool isGridView = true;

  // Orden actual
  String _sortOrder = "none";

  // Fecha y hora
  late String _dateMessage;

  @override
  void initState() {
    super.initState();
    _productsFuture = ApiService.getProducts();

    final now = DateTime.now();
    _dateMessage = "Ingreso: ${DateFormat('dd/MM/yyyy – hh:mm a').format(now)}";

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
        ],
      ),

      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error al cargar productos",
                style: TextStyle(color: textColor),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No hay productos disponibles",
                style: TextStyle(color: textColor),
              ),
            );
          }

          // Guardamos y filtramos la primera vez
          if (_allProducts.isEmpty) {
            _allProducts = snapshot.data!;
            _filteredProducts = List.from(_allProducts);
          }

          return Column(
            children: [
              // Mensaje de bienvenida con fecha y hora 🕒
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _dateMessage,
                  style: TextStyle(color: textColor, fontSize: 14),
                ),
              ),

              // BUSCADOR 🔍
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

              // FILTROS: Ordenamiento + Vista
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
                    ? _buildGridView(textColor)
                    : _buildListView(textColor),
              ),
            ],
          );
        },
      ),
    );
  }

  // -------------------------------
  // VISTA EN GRILLA
  // -------------------------------
  Widget _buildGridView(Color textColor) {
    return GridView.builder(
      padding: EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: _filteredProducts.length,
      itemBuilder: (_, index) {
        return _buildCard(_filteredProducts[index], textColor);
      },
    );
  }

  // -------------------------------
  // VISTA EN LISTA
  // -------------------------------
  Widget _buildListView(Color textColor) {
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
              fit: BoxFit.cover,
            ),
            title: Text(p.nombre),
            subtitle: Text(p.descripcion),
            trailing: Text(
              "S/. ${p.precio.toStringAsFixed(2)}",
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  // -------------------------------
  // CARD PARA GRILLA
  // -------------------------------
  Widget _buildCard(Product product, Color textColor) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Expanded(
            flex: 6,
            child: Image.network(
              'http://10.0.2.2/ProjectMarket/img/${product.rutaImagen}',
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                SizedBox(height: 4),
                Text(
                  product.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: nameFontSize,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  product.descripcion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: descFontSize),
                ),
                SizedBox(height: 6),
                Text(
                  "S/. ${product.precio.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: priceFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
