import 'package:flutter/material.dart';

void main() => runApp(const TiendaPlantasApp());

class TiendaPlantasApp extends StatelessWidget {
  const TiendaPlantasApp({super.key});

  @override
  Widget build(BuildContext){
    return MaterialApp(
      title: 'Tienda de plantas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const PantallaPlantas(),
    );
  }
}

//MODELO DE DATOS
class Planta {
  final String nombre;
  final double precio;
  final String imagenUrl;
  final bool disponible; //controlar el color del Chip

  const Planta({
    required this.nombre,
    required this.precio,
    required this.imagenUrl,
    required this.disponible,
});

  Planta copyWith({String? nombre, double? precio, String? imagenUrl, bool? disponible}) {
    return Planta(
      nombre: nombre ?? this.nombre,
      precio: precio ?? this.precio,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      disponible:  disponible ?? this.disponible,
    );
  }
}

//PANTALLA PRINCIPAL
class PantallaPlantas extends StatefulWidget{
  const PantallaPlantas({super.key});

  @override
  State<PantallaPlantas> createState() => _PantallaPlantasState();
}

class _PantallaPlantasState extends State<PantallaPlantas> {
  // Estado local: la lista vive dentro del state
  final List<Planta> _plantas = [
    const Planta(nombre: 'Margarita',
        precio: 100,
        imagenUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSyADved5wq--vvEppPkKX7u2KfzlvWSjJnq7SPLRIxErgDlFAUZNXG_RHk&s=10',
        disponible: true),
    const Planta(nombre: 'Girasol',
        precio: 50,
        imagenUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSxunNlusSfs5cPLSWRLT-oZnuNtJiidPxx4VpwRlGg7tl3P6qZw3pfUWE&s=10',
        disponible: false),
    const Planta(nombre: 'kantuta',
        precio: 120,
        imagenUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS_1hAWH1sh-4J7l10ahsMbpn0nqSdJZRm0hah5RKyQT7MHHDpG4Q4kzV8&s=10',
        disponible: true),
  ];

  String _busqueda = '';

  //Lista derivada segun el texto de busqueda(logica separada de la UI)
  List<Planta> get _plantasFiltradas {
    if (_busqueda.isEmpty) return _plantas;
    final q = _busqueda.toLowerCase();
    return _plantas.where((p) => p.nombre.toLowerCase().contains(q)).toList();
  }

  int get _disponibles =>
      _plantas
          .where((p) => p.disponible)
          .length;

  int get _agotados => _plantas.length - _disponibles;

//Cambiar la disponibilidad al instante reemplazando el objeto con CopyWith
  void _toogleDisponible(Planta planta) {
    final i = _plantas.indexOf(planta);
    if (i == -1) return;
    setState(() =>
    _plantas[i] = planta.copyWith(disponible: !planta.disponible));
  }

//Eliminar y "Deshacer" con un SnackBar
  void _eliminar(Planta planta) {
    final index = _plantas.indexOf(planta);
    if (index == -1) return;
    setState(() => _plantas.removeAt(index));
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text('${planta.nombre} eliminada'),
        action: SnackBarAction(label: 'Deshacer',
          onPressed: () => setState(() => _plantas.insert(index, planta)),
        ),
      ));
  }

//Un mismo formulario sirve para AGREGAR y para EDITAR
  Future<void> _mostrarFormulario({Planta? existente}) async {
    final nombreCtrl = TextEditingController(text: existente?.nombre ?? '');
    final precioCtrl = TextEditingController(
      text: existente != null ? existente.precio.toStringAsFixed(2) : '',
    );
    bool disponible = existente?.disponible ?? true;
    final esEdicion = existente != null;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(esEdicion ? 'Editar planta' : 'Nueva planta'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(labelText: 'Nombre'),
                    ),
                    TextField(
                      controller: precioCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Precio (Bs.)'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('disponible'),
                        const Spacer(),
                        Switch(
                          value: disponible,
                          onChanged: (v) =>
                              setStateDialog(() => disponible = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('cancelar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final nombre = nombreCtrl.text.trim();
                    final precio = double.tryParse(precioCtrl.text
                        .trim()
                        .replaceAll(',', '.')) ?? 0.0;
                    if (nombre.isEmpty) return; // validacion minima
                    setState(() {
                      if (esEdicion) {
                        final i = _plantas.indexOf(existente);
                        _plantas[i] = existente.copyWith(nombre: nombre,
                            precio: precio,
                            disponible: disponible);
                      } else {
                        _plantas.add(Planta(
                          nombre: nombre,
                          precio: precio,
                          imagenUrl: 'https://picsum.photos/seed/$nombre/200',
                          disponible: disponible,
                        ));
                      }
                    });
                    Navigator.pop(context); //cerrar el dialogo al guardar
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context){
    final lista = _plantasFiltradas;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda de plantas'),
        actions: [
          Center(
            child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Text('${_plantas.length} items'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          //Buscador en vivo
          Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Buscar planta...',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _busqueda =v),
              ),
          ),
          // Resumen de inventario
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12 ),
              child: Row(
                children: [
                  Chip(
                    avatar: const Icon(Icons.check_circle, color:  Colors.green, size: 18),
                    label: Text('Disponibles: $_disponibles'),
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    avatar: const Icon(Icons.cancel, color:  Colors.red, size: 18),
                    label: Text('Agotados: $_agotados'),
                  ),
                ],
              ),
          ),
          const SizedBox(height: 4),
          // Lista dinamica con eliminar por deslizamiento
          Expanded(
              child: lista.isEmpty
                  ? const Center(child: Text('No hay plantas que coincidan'))
                  : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: lista.length,
                  itemBuilder: (context, index){
                    final planta = lista[index];
                    return Dismissible(
                        key: ObjectKey(planta),
                        direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding:  const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _eliminar(planta),
                      child: _TarjetaPlanta(
                        planta: planta,
                        onToggle: () => _toogleDisponible(planta),
                        onEditar: () => _mostrarFormulario(existente: planta),
                      ),
                    );
                  }
              )
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _mostrarFormulario(),
          icon: const Icon(Icons.add),
          label: const Text('agregar')
      ),
    );
  }
}

// TARJETA
class _TarjetaPlanta extends StatelessWidget {
  final Planta planta;
  final VoidCallback onToggle;
  final VoidCallback onEditar;
  const _TarjetaPlanta({required this.planta, required this.onToggle, required this.onEditar});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child:  InkWell(
        onTap:  onEditar, // tocar la tarjeta para abrir el editor
        borderRadius: BorderRadius.circular(12),
        child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //Image widget ESTATICO
                ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(8),
                  child: Image.network(
                    planta.imagenUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (c,e,s) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.green.shade100,
                      child: const Icon(Icons.local_florist, color:  Colors.green,)
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                //Expanded evita OVERFLOW con textos largos
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        planta.nombre,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text('Bs. ${planta.precio.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          // RENDERIZADO AUTOMATICO DEL CHIP
                          if(planta.disponible)
                            Chip(
                              label: const Text('Disponible'),
                              backgroundColor: Colors.green.shade100,
                              labelStyle: const TextStyle(color: Colors.green),
                            )
                          else
                            Chip(
                              label: const Text('Agotado'),
                              backgroundColor: Colors.red.shade100,
                              labelStyle: const TextStyle(color: Colors.red),
                            ),
                          const Spacer(),
                          //Cambio rapido de disponibilidad
                          IconButton(
                            tooltip: 'Cambiar disponibilidad',
                            icon: Icon(
                              planta.disponible ? Icons.toggle_on : Icons.toggle_off,
                              color: planta.disponible ? Colors.green : Colors.grey,
                              size: 32,
                            ),
                            onPressed: onToggle,
                          ),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
        ),
      ),
    );
  }
}