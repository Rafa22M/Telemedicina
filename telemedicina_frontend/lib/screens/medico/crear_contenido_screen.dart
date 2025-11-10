import 'package:flutter/material.dart';
import '../../services/contenido_service.dart';

class CrearContenidoScreen extends StatefulWidget {
  const CrearContenidoScreen({super.key});

  @override
  State<CrearContenidoScreen> createState() => _CrearContenidoScreenState();
}

class _CrearContenidoScreenState extends State<CrearContenidoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contenidoService = ContenidoService();
  
  final _tituloController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _contenidoController = TextEditingController();
  final _tagsController = TextEditingController();
  
  String _categoriaSeleccionada = 'salud_general';
  String _dificultadSeleccionada = 'basico';
  String _idiomaSeleccionado = 'español';
  bool _publicado = true;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _categorias = [
    {'value': 'salud_general', 'label': 'Salud General', 'icon': Icons.health_and_safety},
    {'value': 'nutricion', 'label': 'Nutrición', 'icon': Icons.restaurant},
    {'value': 'prevencion', 'label': 'Prevención', 'icon': Icons.shield},
    {'value': 'primeros_auxilios', 'label': 'Primeros Auxilios', 'icon': Icons.medical_services},
    {'value': 'salud_mental', 'label': 'Salud Mental', 'icon': Icons.psychology},
    {'value': 'enfermedades', 'label': 'Enfermedades', 'icon': Icons.coronavirus},
  ];

  @override
  void dispose() {
    _tituloController.dispose();
    _descripcionController.dispose();
    _contenidoController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _crearContenido() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Procesar tags
    List<String>? tags;
    if (_tagsController.text.trim().isNotEmpty) {
      tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();
    }

    final data = {
      'titulo': _tituloController.text.trim(),
      'descripcion': _descripcionController.text.trim(),
      'contenido': _contenidoController.text.trim(),
      'categoria': _categoriaSeleccionada,
      'idioma': _idiomaSeleccionado,
      'tipo_contenido': 'texto',
      'publicado': _publicado,
      'dificultad': _dificultadSeleccionada,
      if (tags != null && tags.isNotEmpty) 'tags': tags,
    };

    final result = await _contenidoService.crearContenido(data);

    if (mounted) {
      setState(() => _isLoading = false);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Contenido creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ ${result['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Contenido Educativo'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Título
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título *',
                  hintText: 'Ej: Cómo prevenir la deshidratación',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingrese un título';
                  }
                  if (value.trim().length < 5) {
                    return 'El título debe tener al menos 5 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Descripción breve
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción breve (opcional)',
                  hintText: 'Resumen corto del contenido',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Categoría
              DropdownButtonFormField<String>(
                value: _categoriaSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Categoría *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categorias.map((cat) {
                  return DropdownMenuItem<String>(
                    value: cat['value'] as String,
                    child: Row(
                      children: [
                        Icon(cat['icon'] as IconData, size: 20, color: Colors.teal),
                        const SizedBox(width: 8),
                        Text(cat['label'] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _categoriaSeleccionada = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Dificultad
              DropdownButtonFormField<String>(
                value: _dificultadSeleccionada,
                decoration: const InputDecoration(
                  labelText: 'Nivel de dificultad *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.signal_cellular_alt),
                ),
                items: const [
                  DropdownMenuItem(value: 'basico', child: Text('🟢 Básico')),
                  DropdownMenuItem(value: 'intermedio', child: Text('🟡 Intermedio')),
                  DropdownMenuItem(value: 'avanzado', child: Text('🔴 Avanzado')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _dificultadSeleccionada = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Idioma
              DropdownButtonFormField<String>(
                value: _idiomaSeleccionado,
                decoration: const InputDecoration(
                  labelText: 'Idioma *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.language),
                ),
                items: const [
                  DropdownMenuItem(value: 'español', child: Text('Español')),
                  DropdownMenuItem(value: 'wayuunaiki', child: Text('Wayuunaiki')),
                  DropdownMenuItem(value: 'emberá', child: Text('Emberá')),
                  DropdownMenuItem(value: 'inglés', child: Text('Inglés')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _idiomaSeleccionado = value);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Contenido principal
              TextFormField(
                controller: _contenidoController,
                decoration: const InputDecoration(
                  labelText: 'Contenido *',
                  hintText: 'Escribe el contenido educativo completo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.article),
                  alignLabelWithHint: true,
                ),
                maxLines: 10,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Por favor ingrese el contenido';
                  }
                  if (value.trim().length < 50) {
                    return 'El contenido debe tener al menos 50 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Tags
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Etiquetas (opcional)',
                  hintText: 'Ej: hidratación, calor, verano',
                  helperText: 'Separa las etiquetas con comas',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
              ),
              const SizedBox(height: 16),

              // Publicar
              Card(
                child: SwitchListTile(
                  title: const Text('Publicar contenido'),
                  subtitle: const Text('El contenido será visible para los pacientes'),
                  value: _publicado,
                  onChanged: (value) {
                    setState(() => _publicado = value);
                  },
                  secondary: Icon(
                    _publicado ? Icons.visibility : Icons.visibility_off,
                    color: Colors.teal,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botón crear
              ElevatedButton(
                onPressed: _isLoading ? null : _crearContenido,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Crear Contenido',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 16),

              // Nota
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'El contenido será revisado antes de publicarse.',
                        style: TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}