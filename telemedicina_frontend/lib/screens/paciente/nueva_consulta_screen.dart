import 'package:flutter/material.dart';
import '../../services/consulta_service.dart';
import '../../services/user_service.dart';
import '../../models/user.dart';

class NuevaConsultaScreen extends StatefulWidget {
  const NuevaConsultaScreen({super.key});

  @override
  State<NuevaConsultaScreen> createState() => _NuevaConsultaScreenState();
}

class _NuevaConsultaScreenState extends State<NuevaConsultaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _consultaService = ConsultaService();
  final _userService = UserService();
  
  final _motivoController = TextEditingController();
  final _sintomasController = TextEditingController();
  
  List<User> _medicos = [];
  String? _medicoSeleccionado;
  String _prioridad = 'normal';
  bool _isLoading = false;
  bool _loadingMedicos = true;

  @override
  void initState() {
    super.initState();
    _cargarMedicos();
  }

  Future<void> _cargarMedicos() async {
    setState(() => _loadingMedicos = true);
    
    final result = await _userService.getMedicos();
    
    if (mounted) {
      setState(() {
        _loadingMedicos = false;
        if (result['success']) {
          _medicos = result['medicos'];
        }
      });
    }
  }

  Future<void> _crearConsulta() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'motivo_consulta': _motivoController.text.trim(),
      'sintomas': _sintomasController.text.trim(),
      'prioridad': _prioridad,
      if (_medicoSeleccionado != null) 'medico_id': _medicoSeleccionado,
    };

    final result = await _consultaService.crearConsulta(data);

    if (mounted) {
      setState(() => _isLoading = false);

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Consulta creada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Retorna true para refrescar lista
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
  void dispose() {
    _motivoController.dispose();
    _sintomasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Consulta Médica'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _loadingMedicos
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Motivo de consulta
                    TextFormField(
                      controller: _motivoController,
                      decoration: const InputDecoration(
                        labelText: 'Motivo de la consulta *',
                        hintText: 'Ej: Dolor de cabeza persistente',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.medical_services),
                      ),
                      maxLines: 2,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor ingrese el motivo de consulta';
                        }
                        if (value.trim().length < 10) {
                          return 'El motivo debe tener al menos 10 caracteres';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Síntomas
                    TextFormField(
                      controller: _sintomasController,
                      decoration: const InputDecoration(
                        labelText: 'Síntomas *',
                        hintText: 'Describa sus síntomas en detalle',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Por favor describa sus síntomas';
                        }
                        if (value.trim().length < 20) {
                          return 'Describa sus síntomas con más detalle (mín. 20 caracteres)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Prioridad
                    DropdownButtonFormField<String>(
                      value: _prioridad,
                      decoration: const InputDecoration(
                        labelText: 'Prioridad',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.priority_high),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'baja', child: Text('🟢 Baja')),
                        DropdownMenuItem(value: 'normal', child: Text('🟡 Normal')),
                        DropdownMenuItem(value: 'alta', child: Text('🟠 Alta')),
                        DropdownMenuItem(value: 'urgente', child: Text('🔴 Urgente')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _prioridad = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Selección de médico (opcional)
                    DropdownButtonFormField<String>(
                      value: _medicoSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Médico preferido (opcional)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                        helperText: 'Si no selecciona, se asignará automáticamente',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Sin preferencia'),
                        ),
                        ..._medicos.map((medico) => DropdownMenuItem(
                          value: medico.id,
                          child: Text('Dr. ${medico.nombre} ${medico.apellido}'),
                        )),
                      ],
                      onChanged: (value) {
                        setState(() => _medicoSeleccionado = value);
                      },
                    ),
                    const SizedBox(height: 24),

                    // Botón crear consulta
                    ElevatedButton(
                      onPressed: _isLoading ? null : _crearConsulta,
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
                              'Crear Consulta',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                    const SizedBox(height: 16),

                    // Nota informativa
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
                              'Un médico revisará su consulta y le responderá lo antes posible.',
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