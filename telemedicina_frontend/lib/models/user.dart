class User {
  final String id;
  final String nombre;
  final String apellido;
  final String email;
  final String rol;
  final String? telefono;
  final String? comunidad;
  final String? idioma;
  final DateTime? fechaNacimiento;
  final String? genero;
  final String? direccion;
  final String? ciudad;
  final String? departamento;
  final String? pais;
  final String? especialidad;
  final String? licenciaMedica;

  User({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.rol,
    this.telefono,
    this.comunidad,
    this.idioma,
    this.fechaNacimiento,
    this.genero,
    this.direccion,
    this.ciudad,
    this.departamento,
    this.pais,
    this.especialidad,
    this.licenciaMedica,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nombre: json['nombre'],
      apellido: json['apellido'],
      email: json['email'],
      rol: json['rol'],
      telefono: json['telefono'],
      comunidad: json['comunidad'],
      idioma: json['idioma'],
      fechaNacimiento: json['fecha_nacimiento'] != null
          ? DateTime.parse(json['fecha_nacimiento'])
          : null,
      genero: json['genero'],
      direccion: json['direccion'],
      ciudad: json['ciudad'],
      departamento: json['departamento'],
      pais: json['pais'],
      especialidad: json['especialidad'],
      licenciaMedica: json['licencia_medica'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'rol': rol,
      'telefono': telefono,
      'comunidad': comunidad,
      'idioma': idioma,
      'fecha_nacimiento': fechaNacimiento?.toIso8601String(),
      'genero': genero,
      'direccion': direccion,
      'ciudad': ciudad,
      'departamento': departamento,
      'pais': pais,
      'especialidad': especialidad,
      'licencia_medica': licenciaMedica,
    };
  }

  String get nombreCompleto => '$nombre $apellido';
}