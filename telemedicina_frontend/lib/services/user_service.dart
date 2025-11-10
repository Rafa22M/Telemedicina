import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';

class UserService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Obtener lista de médicos
  Future<Map<String, dynamic>> getMedicos() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.get(
        Uri.parse(ApiConfig.medicos),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        List<User> medicos = (data['data'] as List)
            .map((json) => User.fromJson(json))
            .toList();

        return {
          'success': true,
          'medicos': medicos,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener médicos',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Obtener perfil del usuario actual
  Future<Map<String, dynamic>> getPerfil() async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      final response = await http.get(
        Uri.parse(ApiConfig.perfil),
        headers: ApiConfig.headersWithToken(token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'user': User.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al obtener perfil',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Actualizar perfil del usuario
  Future<Map<String, dynamic>> actualizarPerfil(Map<String, dynamic> datos) async {
    try {
      final token = await _getToken();
      if (token == null) {
        return {'success': false, 'message': 'No autenticado'};
      }

      // Primero obtener el ID del usuario actual
      final perfilResponse = await http.get(
        Uri.parse(ApiConfig.perfil),
        headers: ApiConfig.headersWithToken(token),
      );

      if (perfilResponse.statusCode != 200) {
        return {'success': false, 'message': 'Error al obtener perfil'};
      }

      final perfilData = jsonDecode(perfilResponse.body);
      final userId = perfilData['data']['id'];

      // Ahora actualizar usando el endpoint correcto
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/usuarios/$userId'),
        headers: ApiConfig.headersWithToken(token),
        body: jsonEncode(datos),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return {
          'success': true,
          'user': User.fromJson(data['data']),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al actualizar perfil',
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