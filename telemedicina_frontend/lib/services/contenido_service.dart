import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/contenido_educativo.dart';

class ContenidoService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Obtener todos los contenidos educativos
  Future<Map<String, dynamic>> getContenidos({String? categoria}) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      String url = ApiConfig.contenido;
      if (categoria != null) {
        url += '?categoria=$categoria';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        List<ContenidoEducativo> contenidos = (data['data'] as List)
            .map((json) => ContenidoEducativo.fromJson(json))
            .toList();

        return {
          'success': true,
          'contenidos': contenidos,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener contenidos',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Obtener un contenido específico por ID
  Future<Map<String, dynamic>> getContenidoById(String id) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.contenido}/$id'),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'contenido': ContenidoEducativo.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener contenido',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Crear nuevo contenido educativo (solo médicos/admin)
  Future<Map<String, dynamic>> crearContenido(Map<String, dynamic> datos) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.post(
        Uri.parse(ApiConfig.contenido),
        headers: ApiConfig.headersWithToken(token),
        body: jsonEncode(datos),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success']) {
        return {
          'success': true,
          'contenido': ContenidoEducativo.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al crear contenido',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Actualizar contenido educativo
  Future<Map<String, dynamic>> actualizarContenido(
    String id,
    Map<String, dynamic> datos,
  ) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.contenido}/$id'),
        headers: ApiConfig.headersWithToken(token),
        body: jsonEncode(datos),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'contenido': ContenidoEducativo.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al actualizar contenido',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Eliminar contenido educativo
  Future<Map<String, dynamic>> eliminarContenido(String id) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.contenido}/$id'),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al eliminar contenido',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Obtener categorías disponibles
  Future<Map<String, dynamic>> getCategorias() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.contenido}/categorias'),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'categorias': data['data'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener categorías',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }
}