import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/consulta.dart';
import '../../services/consulta_service.dart';

class ListaConsultasScreen extends StatefulWidget {
  const ListaConsultasScreen({super.key});

  @override
  State<ListaConsultasScreen> createState() => _ListaConsultasScreenState();
}

class _ListaConsultasScreenState extends State<ListaConsultasScreen> {
  final _consultaService = ConsultaService();
  List<Consulta> _consultas = [];
  List<Consulta> _consultasFiltradas = [];
  String _filtroEstado = 'todas';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarConsultas();
  }

  Future<void> _cargarConsultas() async {
    setState(() => _isLoading = true);

    final result = await _consultaService.getConsultas();

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['success']) {
          _consultas = result['consultas'];
          _filtrarConsultas();
        }
      });
    }
  }

  void _filtrarConsultas() {
    setState(() {
      if (_filtroEstado == 'todas') {
        _consultasFiltradas = _consultas;
      } else {
        _consultasFiltradas = _consultas
            .where((c) => c.estado == _filtroEstado)
            .toList();
      }
    });
  }

  Color _getEstadoColor(String estado) {
    switch (estado) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
        return Colors.blue;
      case 'completada':
        return Colors.green;
      case 'cancelada':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getPrioridadColor(String prioridad) {
    switch (prioridad) {
      case 'urgente':
        return Colors.red;
      case 'alta':
        return Colors.orange;
      case 'normal':
        return Colors.blue;
      case 'baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultas Asignadas'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filtros
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Row(
              children: [
                const Text('Filtrar: ', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFiltroChip('Todas', 'todas'),
                        _buildFiltroChip('Pendientes', 'pendiente'),
                        _buildFiltroChip('En Proceso', 'en_proceso'),
                        _buildFiltroChip('Completadas', 'completada'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Lista de consultas
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _consultasFiltradas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text(
                              'No hay consultas ${_filtroEstado == "todas" ? "" : "con estado: $_filtroEstado"}',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarConsultas,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _consultasFiltradas.length,
                          itemBuilder: (context, index) {
                            final consulta = _consultasFiltradas[index];
                            return _buildConsultaCard(consulta);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltroChip(String label, String value) {
    final isSelected = _filtroEstado == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _filtroEstado = value;
            _filtrarConsultas();
          });
        },
        selectedColor: Colors.teal,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildConsultaCard(Consulta consulta) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _mostrarDetalleConsulta(consulta),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Estado y Prioridad
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getEstadoColor(consulta.estado),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      consulta.estado.toUpperCase().replaceAll('_', ' '),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPrioridadColor(consulta.prioridad),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flag, size: 12, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          consulta.prioridad.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('dd/MM/yyyy').format(consulta.createdAt),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Paciente
              if (consulta.paciente != null) ...[
                Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: Colors.teal),
                    const SizedBox(width: 8),
                    Text(
                      '${consulta.paciente!['nombre']} ${consulta.paciente!['apellido']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              // Motivo
              Text(
                consulta.motivoConsulta,
                style: const TextStyle(fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDetalleConsulta(Consulta consulta) {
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
        builder: (context, scrollController) {
          final diagnosticoController = TextEditingController(text: consulta.diagnostico ?? '');
          final tratamientoController = TextEditingController(text: consulta.tratamiento ?? '');
          String estadoSeleccionado = consulta.estado;

          return StatefulBuilder(
            builder: (context, setModalState) => SingleChildScrollView(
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

                  // Título
                  const Text(
                    'Detalle de Consulta',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Paciente
                  if (consulta.paciente != null) ...[
                    _buildDetailSection(
                      'Paciente',
                      '${consulta.paciente!['nombre']} ${consulta.paciente!['apellido']}',
                      Icons.person,
                    ),
                  ],

                  // Fecha
                  _buildDetailSection(
                    'Fecha',
                    DateFormat('dd/MM/yyyy HH:mm').format(consulta.createdAt),
                    Icons.calendar_today,
                  ),

                  // Estado y Prioridad
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailSection(
                          'Estado',
                          consulta.estado.replaceAll('_', ' ').toUpperCase(),
                          Icons.info,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildDetailSection(
                          'Prioridad',
                          consulta.prioridad.toUpperCase(),
                          Icons.flag,
                        ),
                      ),
                    ],
                  ),

                  const Divider(height: 32),

                  // Motivo de consulta
                  const Text(
                    'Motivo de Consulta',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 8),
                  Text(consulta.motivoConsulta, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 16),

                  // Síntomas
                  const Text(
                    'Síntomas',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 8),
                  Text(consulta.sintomas ?? 'Sin síntomas registrados', style: const TextStyle(fontSize: 16)),

                  const Divider(height: 32),

                  // Cambiar estado
                  const Text(
                    'Actualizar Estado',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: estadoSeleccionado,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'pendiente', child: Text('Pendiente')),
                      DropdownMenuItem(value: 'en_proceso', child: Text('En Proceso')),
                      DropdownMenuItem(value: 'completada', child: Text('Completada')),
                      DropdownMenuItem(value: 'cancelada', child: Text('Cancelada')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => estadoSeleccionado = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Diagnóstico
                  const Text(
                    'Diagnóstico',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: diagnosticoController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Escriba el diagnóstico médico',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Tratamiento
                  const Text(
                    'Tratamiento',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: tratamientoController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Indique el tratamiento a seguir',
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),

                  // Botón guardar
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final data = {
                          'estado': estadoSeleccionado,
                          if (diagnosticoController.text.trim().isNotEmpty)
                            'diagnostico': diagnosticoController.text.trim(),
                          if (tratamientoController.text.trim().isNotEmpty)
                            'tratamiento': tratamientoController.text.trim(),
                        };

                        final result = await _consultaService.actualizarConsulta(
                          consulta.id,
                          data,
                        );

                        if (context.mounted) {
                          if (result['success']) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Consulta actualizada exitosamente'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _cargarConsultas();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('❌ ${result['message']}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Guardar Cambios',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailSection(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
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