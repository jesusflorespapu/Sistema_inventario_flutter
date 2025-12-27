import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const InventarioApp());
}

class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistema Edgardo',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Colors.indigoAccent,
          secondary: Colors.blueAccent,
          surface: Color(0xFF1E1E1E),
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) return const MainMenu();
          return const LoginPage();
        },
      ),
    );
  }
}

// --- 0. PÁGINA DE LOGIN ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void iniciarSesion() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passCtrl.text.trim(),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error: Datos incorrectos")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.power_settings_new,
                color: Colors.redAccent, size: 30),
            onPressed: () => SystemNavigator.pop(),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            margin: const EdgeInsets.all(25),
            elevation: 10,
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shield_moon,
                      size: 80, color: Colors.indigoAccent),
                  const SizedBox(height: 10),
                  const Text("Sistema Edgardo",
                      style:
                          TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const Text("Ingresa para continuar",
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 30),
                  TextField(
                    controller: emailCtrl,
                    decoration: InputDecoration(
                      labelText: "Correo",
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Contraseña",
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: iniciarSesion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigoAccent,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("INGRESAR"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- 1. MENÚ PRINCIPAL ---
class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Control'),
        actions: [
          IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Hola de nuevo,",
                    style: TextStyle(fontSize: 18, color: Colors.grey)),
                Text(user?.email ?? "Usuario",
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigoAccent)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              children: [
                _buildModulo(context, 'Inventario', Icons.inventory_2_outlined,
                    Colors.blueAccent, const InventarioPage()),
                _buildModulo(context, 'Ventas', Icons.shopping_basket_outlined,
                    Colors.greenAccent, const VentasPage()),
                _buildModulo(context, 'Clientes', Icons.people_outline,
                    Colors.orangeAccent, const ClientesPage()),
                _buildModulo(
                    context,
                    'Facturas PDF',
                    Icons.receipt_long_outlined,
                    Colors.redAccent,
                    const FacturasPage()),
                _buildModulo(context, 'Tasa de Cambio', Icons.currency_exchange,
                    Colors.amberAccent, const TasaCambioPage()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModulo(BuildContext context, String titulo, IconData icono,
      Color color, Widget pagina) {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (context) => pagina)),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 35, color: color),
            const SizedBox(height: 12),
            Text(titulo,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// --- 2. PÁGINA DE INVENTARIO (CON PRECIO EN BS) ---
class InventarioPage extends StatelessWidget {
  const InventarioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Inventario')),
      body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('configuracion')
              .doc('tasa')
              .snapshots(),
          builder: (context, tasaSnapshot) {
            double tasa = 1.0;
            if (tasaSnapshot.hasData && tasaSnapshot.data!.exists) {
              tasa = (tasaSnapshot.data!['valor'] ?? 1.0).toDouble();
            }

            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('inventario')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                return ListView(
                  padding: const EdgeInsets.all(10),
                  children: snapshot.data!.docs.map((doc) {
                    Map<String, dynamic> data =
                        doc.data() as Map<String, dynamic>;
                    double precioUsd = (data['precio'] ?? 0.0).toDouble();
                    double precioBs = precioUsd * tasa;

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.inventory_2,
                            color: Colors.blueAccent),
                        title: Text(
                            "${data['nombre'] ?? 'Sin nombre'} ${data['modelo'] != null ? '(${data['modelo']})' : ''}"),
                        subtitle: Text(
                          'ID: ${data['codigo'] ?? 'N/A'}\n'
                          'Stock: ${data['cantidad'] ?? 0}\n'
                          'Precio: \$${precioUsd.toStringAsFixed(2)} | Bs ${precioBs.toStringAsFixed(2)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                                icon:
                                    const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _mostrarFormularioInventario(
                                    context,
                                    doc: doc)),
                            IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.redAccent),
                                onPressed: () =>
                                    _confirmarEliminacion(context, doc.id)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            );
          }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormularioInventario(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmarEliminacion(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar Producto"),
        content:
            const Text("¿Estás seguro de que quieres borrar este producto?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                FirebaseFirestore.instance
                    .collection('inventario')
                    .doc(id)
                    .delete();
                Navigator.pop(context);
              },
              child: const Text("Eliminar",
                  style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  void _mostrarFormularioInventario(BuildContext context,
      {DocumentSnapshot? doc}) {
    final Map<String, dynamic>? data = doc?.data() as Map<String, dynamic>?;
    final nombreCtrl =
        TextEditingController(text: data?['nombre']?.toString() ?? '');
    final precioCtrl =
        TextEditingController(text: data?['precio']?.toString() ?? '');
    final cantidadCtrl =
        TextEditingController(text: data?['cantidad']?.toString() ?? '');
    final codigoCtrl =
        TextEditingController(text: data?['codigo']?.toString() ?? '');
    final modeloCtrl =
        TextEditingController(text: data?['modelo']?.toString() ?? '');
    final serialCtrl =
        TextEditingController(text: data?['serial']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(doc == null ? 'Nuevo Producto' : 'Editar Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: codigoCtrl,
                  decoration: const InputDecoration(labelText: 'Código ID')),
              TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre')),
              TextField(
                  controller: modeloCtrl,
                  decoration: const InputDecoration(labelText: 'Modelo')),
              TextField(
                  controller: serialCtrl,
                  decoration: const InputDecoration(labelText: 'Serial')),
              TextField(
                  controller: precioCtrl,
                  decoration: const InputDecoration(labelText: 'Precio \$'),
                  keyboardType: TextInputType.number),
              TextField(
                  controller: cantidadCtrl,
                  decoration: const InputDecoration(labelText: 'Stock'),
                  keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final nuevosDatos = {
                'nombre': nombreCtrl.text,
                'codigo': codigoCtrl.text,
                'modelo': modeloCtrl.text,
                'serial': serialCtrl.text,
                'precio': double.tryParse(precioCtrl.text) ?? 0.0,
                'cantidad': int.tryParse(cantidadCtrl.text) ?? 0,
                'fecha_actualizacion': DateTime.now(),
              };
              if (doc == null) {
                await FirebaseFirestore.instance
                    .collection('inventario')
                    .add(nuevosDatos);
              } else {
                await FirebaseFirestore.instance
                    .collection('inventario')
                    .doc(doc.id)
                    .update(nuevosDatos);
              }
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

// --- 3. PÁGINA DE VENTAS (MODIFICADA PARA GUARDAR TASA) ---
class VentasPage extends StatefulWidget {
  const VentasPage({super.key});
  @override
  State<VentasPage> createState() => _VentasPageState();
}

class _VentasPageState extends State<VentasPage> {
  DocumentSnapshot? productoSeleccionado;
  final cantidadController = TextEditingController();
  final nombreClienteCtrl = TextEditingController();
  final cedulaClienteCtrl = TextEditingController();

  void registrarVenta() async {
    if (productoSeleccionado == null ||
        cantidadController.text.isEmpty ||
        nombreClienteCtrl.text.isEmpty ||
        cedulaClienteCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error: Datos incompletos")));
      return;
    }

    // Obtener tasa actual para el registro
    var tasaDoc = await FirebaseFirestore.instance
        .collection('configuracion')
        .doc('tasa')
        .get();
    double tasaMomento =
        tasaDoc.exists ? (tasaDoc.data()!['valor'] ?? 1.0).toDouble() : 1.0;

    int cant = int.tryParse(cantidadController.text) ?? 0;
    int stock = productoSeleccionado!['cantidad'] ?? 0;
    double precioUnidad = (productoSeleccionado!['precio'] ?? 0.0).toDouble();

    if (cant > 0 && cant <= stock) {
      await FirebaseFirestore.instance
          .collection('inventario')
          .doc(productoSeleccionado!.id)
          .update({'cantidad': stock - cant});

      await FirebaseFirestore.instance.collection('ventas').add({
        'producto': productoSeleccionado!['nombre'],
        'cantidad': cant,
        'total': precioUnidad * cant,
        'tasa_momento': tasaMomento, // Guardamos la tasa al vender
        'cliente': nombreClienteCtrl.text,
        'cedula': cedulaClienteCtrl.text,
        'fecha': DateTime.now(),
      });

      await FirebaseFirestore.instance.collection('clientes').add({
        'nombre': nombreClienteCtrl.text,
        'cedula': cedulaClienteCtrl.text,
        'telefono': 'N/A'
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Venta')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text("Datos del Cliente",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.indigoAccent)),
                      TextField(
                          controller: nombreClienteCtrl,
                          decoration: const InputDecoration(
                              labelText: "Nombre del Cliente")),
                      TextField(
                          controller: cedulaClienteCtrl,
                          decoration:
                              const InputDecoration(labelText: "Cédula / RIF")),
                    ],
                  ),
                ),
              ),
            ),
            StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('inventario')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const CircularProgressIndicator();
                  return ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: snapshot.data!.docs
                        .map((doc) => ListTile(
                              title: Text(doc['nombre']),
                              subtitle: Text(
                                  "Stock: ${doc['cantidad']} - \$${doc['precio']}"),
                              leading: Radio(
                                value: doc.id,
                                groupValue: productoSeleccionado?.id,
                                onChanged: (v) =>
                                    setState(() => productoSeleccionado = doc),
                              ),
                              onTap: () =>
                                  setState(() => productoSeleccionado = doc),
                            ))
                        .toList(),
                  );
                }),
            if (productoSeleccionado != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  TextField(
                      controller: cantidadController,
                      decoration:
                          const InputDecoration(labelText: "Cantidad a vender"),
                      keyboardType: TextInputType.number),
                  const SizedBox(height: 10),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50)),
                      onPressed: registrarVenta,
                      child: const Text("COMPLETAR VENTA")),
                ]),
              )
          ],
        ),
      ),
    );
  }
}

// --- 4. PÁGINA DE FACTURAS (CON BOTÓN ELIMINAR Y BS) ---
class FacturasPage extends StatelessWidget {
  const FacturasPage({super.key});

  Future<void> _generarPDF(Map<String, dynamic> venta) async {
    final pdf = pw.Document();
    double totalUsd = (venta['total'] ?? 0.0).toDouble();
    double tasa = (venta['tasa_momento'] ?? 1.0).toDouble();
    double totalBs = totalUsd * tasa;

    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      margin: const pw.EdgeInsets.all(10),
      build: (pw.Context context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Center(
              child: pw.Text("SISTEMA EDGARDO",
                  style: pw.TextStyle(
                      fontSize: 14, fontWeight: pw.FontWeight.bold))),
          pw.Divider(),
          pw.Text(
              "FECHA: ${venta['fecha'].toDate().toString().substring(0, 16)}"),
          pw.Text("CLIENTE: ${venta['cliente']}"),
          pw.Divider(),
          pw.Text("PRODUCTO: ${venta['producto']}"),
          pw.Text("CANTIDAD: ${venta['cantidad']}"),
          pw.Text("TOTAL USD: \$${totalUsd.toStringAsFixed(2)}"),
          pw.Text("TOTAL BS: ${totalBs.toStringAsFixed(2)} Bs"),
          pw.Text("TASA: ${tasa.toStringAsFixed(2)} Bs/\$"),
          pw.Divider(),
          pw.Center(child: pw.Text("Gracias por su compra")),
        ],
      ),
    ));
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  void _eliminarFactura(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("¿Eliminar Factura?"),
        content: const Text(
            "Esta acción borrará el registro de la venta permanentemente."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('ventas')
                  .doc(id)
                  .delete();
              if (context.mounted) Navigator.pop(context);
            },
            child:
                const Text("Eliminar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Facturas')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('ventas')
            .orderBy('fecha', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final v = doc.data() as Map<String, dynamic>;
              double totalUsd = (v['total'] ?? 0.0).toDouble();
              double tasa = (v['tasa_momento'] ?? 1.0).toDouble();

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading:
                      const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                  title: Text("${v['producto']} - ${v['cliente']}"),
                  subtitle: Text(
                      "Total: \$${totalUsd.toStringAsFixed(2)} | Bs ${(totalUsd * tasa).toStringAsFixed(2)}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.grey),
                    onPressed: () => _eliminarFactura(context, doc.id),
                  ),
                  onTap: () => _generarPDF(v),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// --- 5. PÁGINA DE CLIENTES ---
class ClientesPage extends StatelessWidget {
  const ClientesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('clientes').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          return ListView(
            children: snapshot.data!.docs
                .map((doc) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.person,
                            color: Colors.orangeAccent),
                        title: Text(doc['nombre']),
                        subtitle: Text("ID: ${doc['cedula']}"),
                      ),
                    ))
                .toList(),
          );
        },
      ),
    );
  }
}

// --- 6. PÁGINA DE TASA DE CAMBIO (NUEVA) ---
class TasaCambioPage extends StatefulWidget {
  const TasaCambioPage({super.key});
  @override
  State<TasaCambioPage> createState() => _TasaCambioPageState();
}

class _TasaCambioPageState extends State<TasaCambioPage> {
  final tasaCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración de Tasa')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('configuracion')
            .doc('tasa')
            .snapshots(),
        builder: (context, snapshot) {
          double valorActual = 1.0;
          if (snapshot.hasData && snapshot.data!.exists) {
            valorActual = (snapshot.data!['valor'] ?? 1.0).toDouble();
          }

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const Text("Tasa Actual del Dólar",
                    style: TextStyle(fontSize: 18)),
                Text("${valorActual.toStringAsFixed(2)} Bs",
                    style: const TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: Colors.amberAccent)),
                const SizedBox(height: 30),
                TextField(
                  controller: tasaCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: "Nueva Tasa (Bs por 1 \$)",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.currency_exchange),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amberAccent,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50)),
                  onPressed: () async {
                    double? nuevoValor = double.tryParse(tasaCtrl.text);
                    if (nuevoValor != null) {
                      await FirebaseFirestore.instance
                          .collection('configuracion')
                          .doc('tasa')
                          .set({'valor': nuevoValor});
                      tasaCtrl.clear();
                      if (mounted)
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Tasa actualizada correctamente")));
                    }
                  },
                  child: const Text("ACTUALIZAR TASA EN TODO EL SISTEMA",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
