class Consulta {
  final String id;
  final String pacienteId;
  final String? medicoId;
  final String motivo;
  final String? sintomas;
  final String? diagnostico;
  final String? tratamiento;
  final String estado;
  final String prioridad;
  final DateTime? fechaConsulta;
  final DateTime? fechaAtencion;
  final String? notasMedicas;
  final String tipoConsulta;
  final Map<String, dynamic>? paciente;
  final Map<String, dynamic>? medico;
  final DateTime createdAt;
  final DateTime updatedAt;

  Consulta({
    required this.id,
    required this.pacienteId,
    this.medicoId,
    required this.motivo,
    this.sintomas,
    this.diagnostico,
    this.tratamiento,
    required this.estado,
    required this.prioridad,
    this.fechaConsulta,
    this.fechaAtencion,
    this.notasMedicas,
    required this.tipoConsulta,
    this.paciente,
    this.medico,
    required this.createdAt,
    required this.updatedAt,
  });

  // Getter para compatibilidad con pantallas
  String get motivoConsulta => motivo;

  factory Consulta.fromJson(Map<String, dynamic> json) {
    return Consulta(
      id: json['id'],
      pacienteId: json['paciente_id'],
      medicoId: json['medico_id'],
      motivo: json['motivo'] ?? json['motivo_consulta'] ?? '',
      sintomas: json['sintomas'],
      diagnostico: json['diagnostico'],
      tratamiento: json['tratamiento'],
      estado: json['estado'] ?? 'pendiente',
      prioridad: json['prioridad'] ?? 'media',
      fechaConsulta: json['fecha_consulta'] != null
          ? DateTime.parse(json['fecha_consulta'])
          : null,
      fechaAtencion: json['fecha_atencion'] != null
          ? DateTime.parse(json['fecha_atencion'])
          : null,
      notasMedicas: json['notas_medicas'],
      tipoConsulta: json['tipo_consulta'] ?? 'general',
      paciente: json['paciente'],
      medico: json['medico'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  String get estadoTexto {
    switch (estado) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_proceso':
        return 'En Proceso';
      case 'completada':
        return 'Completada';
      case 'cancelada':
        return 'Cancelada';
      default:
        return estado;
    }
  }

  String get prioridadTexto {
    switch (prioridad) {
      case 'baja':
        return 'Baja';
      case 'media':
        return 'Media';
      case 'alta':
        return 'Alta';
      case 'urgente':
        return 'Urgente';
      default:
        return prioridad;
    }
  }
}