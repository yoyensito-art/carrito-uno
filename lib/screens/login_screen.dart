import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final Function toggleTheme; // ← agregamos esto

  LoginScreen({required this.toggleTheme});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;
  bool _showPass = false;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  void _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final logged = prefs.getBool('logged') ?? false;
    if (logged) {
      final nombre = prefs.getString('nombre') ?? '';
      final apellido = prefs.getString('apellido') ?? '';
      final email = prefs.getString('email') ?? '';
      final rol = prefs.getString('rol') ?? '';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            user: {
              'nombre': nombre,
              'apellido': apellido,
              'email': email,
              'rol': rol,
            },
            toggleTheme: widget.toggleTheme,
          ),
        ),
      );
    }
  }

  void _login() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Complete los datos')));
      return;
    }

    final emailRegExp = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
    if (!emailRegExp.hasMatch(email)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Email inválido')));
      return;
    }

    setState(() => _loading = true);

    try {
      final res = await ApiService.login(email, pass);
      setState(() => _loading = false);

      if (res['success']) {
        final user = res['user'];
        final prefs = await SharedPreferences.getInstance();
        prefs.setBool('logged', true);
        prefs.setString('nombre', user['nombre']);
        prefs.setString('apellido', user['apellido']);
        prefs.setString('email', user['email']);
        prefs.setString('rol', user['rol']);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                HomeScreen(user: user, toggleTheme: widget.toggleTheme),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Error desconocido')),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error de comunicación')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).brightness == Brightness.dark
        ? Colors.black
        : Color(0xffF5F5F5);
    final cardColor = Theme.of(context).brightness == Brightness.dark
        ? Color(0xFF1E1E1E)
        : Colors.white;
    final textColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ICONO DE CAMBIO DE TEMA
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: Icon(Icons.brightness_6, color: textColor),
                onPressed: () {
                  widget.toggleTheme();
                },
              ),
            ),

            // IMAGEN SUPERIOR
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRog4Nohdc1ZvD_U9zpTzmmbc9xiGJC_aoHFQ&s",
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            SizedBox(height: 20),
            Text(
              "MiniMarket Joel",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            SizedBox(height: 25),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 10,
                      spreadRadius: 1,
                      color: Colors.black12,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: textColor,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      style: TextStyle(color: textColor),
                    ),
                    SizedBox(height: 15),
                    TextField(
                      controller: _passCtrl,
                      obscureText: !_showPass,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: Icon(Icons.lock_outline, color: textColor),
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _showPass ? Icons.visibility : Icons.visibility_off,
                            color: textColor,
                          ),
                          onPressed: () =>
                              setState(() => _showPass = !_showPass),
                        ),
                      ),
                      style: TextStyle(color: textColor),
                    ),
                    SizedBox(height: 25),
                    _loading
                        ? CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color.fromARGB(255, 48, 9, 155),
                              padding: EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 90,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              "Ingresar",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                    SizedBox(height: 18),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RegisterScreen(toggleTheme: widget.toggleTheme),
                          ),
                        );
                      },
                      child: Text(
                        "¿No tienes cuenta? REGÍSTRATE",
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
