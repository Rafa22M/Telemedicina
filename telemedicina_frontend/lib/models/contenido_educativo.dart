class ContenidoEducativo {
  final String id;
  final String titulo;
  final String contenido;
  final String? descripcion;
  final String categoria;
  final String idioma;
  final String tipoContenido;
  final String autorId;
  final Map<String, dynamic>? autor;
  final bool publicado;
  final List<String>? tags;
  final String? dificultad;
  final DateTime createdAt;
  final DateTime updatedAt;

  ContenidoEducativo({
    required this.id,
    required this.titulo,
    required this.contenido,
    this.descripcion,
    required this.categoria,
    required this.idioma,
    required this.tipoContenido,
    required this.autorId,
    this.autor,
    required this.publicado,
    this.tags,
    this.dificultad,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ContenidoEducativo.fromJson(Map<String, dynamic> json) {
    return ContenidoEducativo(
      id: json['id'],
      titulo: json['titulo'],
      contenido: json['contenido'],
      descripcion: json['descripcion'],
      categoria: json['categoria'],
      idioma: json['idioma'] ?? 'español',
      tipoContenido: json['tipo_contenido'] ?? 'texto',
      autorId: json['autor_id'],
      autor: json['autor'],
      publicado: json['publicado'] ?? true,
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'])
          : null,
      dificultad: json['dificultad'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'descripcion': descripcion,
      'categoria': categoria,
      'idioma': idioma,
      'tipo_contenido': tipoContenido,
      'autor_id': autorId,
      'publicado': publicado,
      'tags': tags,
      'dificultad': dificultad,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}