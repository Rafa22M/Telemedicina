class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  static const String login = '$baseUrl/auth/login';
  static const String registro = '$baseUrl/auth/registro';
  static const String perfil = '$baseUrl/auth/perfil';
  static const String consultas = '$baseUrl/consultas';
  static const String contenido = '$baseUrl/contenido';
  static const String medicos = '$baseUrl/usuarios/medicos';
  
  static Map<String, String> headers = {
    'Content-Type': 'application/json',
  };
  
  static Map<String, String> headersWithToken(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}