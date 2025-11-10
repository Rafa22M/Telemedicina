import 'package:flutter/material.dart';
import '../../models/contenido_educativo.dart';
import '../../services/contenido_service.dart';

class ContenidoScreen extends StatefulWidget {
  const ContenidoScreen({super.key});

  @override
  State<ContenidoScreen> createState() => _ContenidoScreenState();
}

class _ContenidoScreenState extends State<ContenidoScreen> {
  final _contenidoService = ContenidoService();
  List<ContenidoEducativo> _contenidos = [];
  List<ContenidoEducativo> _contenidosFiltrados = [];
  String? _categoriaSeleccionada;
  bool _isLoading = true;

  final List<Map<String, dynamic>> _categorias = [
    {'value': null, 'label': 'Todas las categorías', 'icon': Icons.all_inclusive},
    {'value': 'salud_general', 'label': 'Salud General', 'icon': Icons.health_and_safety},
    {'value': 'nutricion', 'label': 'Nutrición', 'icon': Icons.restaurant},
    {'value': 'prevencion', 'label': 'Prevención', 'icon': Icons.shield},
    {'value': 'primeros_auxilios', 'label': 'Primeros Auxilios', 'icon': Icons.medical_services},
    {'value': 'salud_mental', 'label': 'Salud Mental', 'icon': Icons.psychology},
    {'value': 'enfermedades', 'label': 'Enfermedades', 'icon': Icons.coronavirus},
  ];

  @override
  void initState() {
    super.initState();
    _cargarContenidos();
  }

  Future<void> _cargarContenidos() async {
    setState(() => _isLoading = true);

    final result = await _contenidoService.getContenidos();

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success']) {
          _contenidos = result['contenidos'];
          _filtrarContenidos();
        }
      });
    }
  }

  void _filtrarContenidos() {
    setState(() {
      if (_categoriaSeleccionada == null) {
        _contenidosFiltrados = _contenidos;
      } else {
        _contenidosFiltrados = _contenidos
            .where((c) => c.categoria == _categoriaSeleccionada)
            .toList();
      }
    });
  }

  Color _getPrioridadColor(String? dificultad) {
    switch (dificultad) {
      case 'basico':
        return Colors.green;
      case 'intermedio':
        return Colors.orange;
      case 'avanzado':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoriaIcon(String categoria) {
    final cat = _categorias.firstWhere(
      (c) => c['value'] == categoria,
      orElse: () => {'icon': Icons.article},
    );
    return cat['icon'] as IconData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contenido Educativo'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filtro por categoría
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: DropdownButtonFormField<String>(
              value: _categoriaSeleccionada,
              decoration: const InputDecoration(
                labelText: 'Filtrar por categoría',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.filter_list),
              ),
              items: _categorias.map((cat) {
                return DropdownMenuItem<String>(
                  value: cat['value'] as String?,
                  child: Row(
                    children: [
                      Icon(cat['icon'] as IconData, size: 20),
                      const SizedBox(width: 8),
                      Text(cat['label'] as String),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _categoriaSeleccionada = value;
                  _filtrarContenidos();
                });
              },
            ),
          ),

          // Lista de contenidos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _contenidosFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.article_outlined,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No hay contenido educativo\nen esta categoría',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarContenidos,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _contenidosFiltrados.length,
                          itemBuilder: (context, index) {
                            final contenido = _contenidosFiltrados[index];
                            return _buildContenidoCard(contenido);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildContenidoCard(ContenidoEducativo contenido) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _mostrarDetalleContenido(contenido),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Categoría y dificultad
              Row(
                children: [
                  Icon(
                    _getCategoriaIcon(contenido.categoria),
                    size: 20,
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      contenido.categoria.replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                  if (contenido.dificultad != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getPrioridadColor(contenido.dificultad),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        contenido.dificultad!.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Título
              Text(
                contenido.titulo,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Resumen/Descripción
              Text(
                contenido.descripcion ?? 'Sin descripción',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),

              // Autor y fecha
              Row(
                children: [
                  if (contenido.autor != null) ...[
                    const Icon(Icons.person, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Dr. ${contenido.autor!['nombre']} ${contenido.autor!['apellido']}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(width: 16),
                  ],
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    _formatearFecha(contenido.createdAt),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final meses = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
    ];
    return '${fecha.day} ${meses[fecha.month - 1]} ${fecha.year}';
  }

  void _mostrarDetalleContenido(ContenidoEducativo contenido) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Categoría
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_getCategoriaIcon(contenido.categoria), size: 16, color: Colors.teal),
                    const SizedBox(width: 6),
                    Text(
                      contenido.categoria.replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Título
              Text(
                contenido.titulo,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Autor y fecha
              Row(
                children: [
                  if (contenido.autor != null) ...[
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.teal,
                      child: Text(
                        contenido.autor!['nombre'][0],
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dr. ${contenido.autor!['nombre']} ${contenido.autor!['apellido']}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _formatearFecha(contenido.createdAt),
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              // Contenido
              Text(
                contenido.contenido,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),

              // Tags
              if (contenido.tags != null && contenido.tags!.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: contenido.tags!.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '#$tag',
                        style: const TextStyle(fontSize: 12),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}