import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/consulta.dart';

class ConsultaService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Obtener todas las consultas del usuario
  Future<Map<String, dynamic>> getConsultas() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.get(
        Uri.parse(ApiConfig.consultas),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        List<Consulta> consultas = (data['data']['consultas'] as List)
            .map((json) => Consulta.fromJson(json))
            .toList();

        return {
          'success': true,
          'consultas': consultas,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener consultas',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Obtener una consulta específica
  Future<Map<String, dynamic>> getConsultaById(String id) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.consultas}/$id'),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'consulta': Consulta.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener consulta',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Crear nueva consulta
  Future<Map<String, dynamic>> crearConsulta(Map<String, dynamic> datos) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.post(
        Uri.parse(ApiConfig.consultas),
        headers: ApiConfig.headersWithToken(token),
        body: jsonEncode(datos),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success']) {
        return {
          'success': true,
          'consulta': Consulta.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al crear consulta',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Actualizar consulta (para médicos)
  Future<Map<String, dynamic>> actualizarConsulta(
    String id,
    Map<String, dynamic> datos,
  ) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.consultas}/$id'),
        headers: ApiConfig.headersWithToken(token),
        body: jsonEncode(datos),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'consulta': Consulta.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al actualizar consulta',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Cancelar consulta
  Future<Map<String, dynamic>> cancelarConsulta(String id) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.consultas}/$id'),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al cancelar consulta',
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