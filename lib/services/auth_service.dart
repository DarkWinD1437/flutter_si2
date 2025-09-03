import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  //static const String baseUrl = 'http://10.0.2.2:8000'; // Para emulador Android
  static const String baseUrl = 'http://localhost:8000'; // Para iOS/web

  // ⭐ Método modificado para devolver Map en lugar de String
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      print('🔄 Intentando login en: $baseUrl/api/login/');
      print('📝 Datos: username=$username');

      final response = await http.post(
        Uri.parse('$baseUrl/api/token/'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // ⭐ Diferentes formatos posibles de token
        final token = data['token'] ?? data['key'] ?? data['access_token'] ?? data['access'];
        
        if (token != null) {
          // Guardar token en SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
          await prefs.setString('username', username);
          
          return {
            'success': true,
            'data': data,
            'token': token,
          };
        } else {
          return {
            'success': false,
            'error': 'No se recibió token en la respuesta del servidor'
          };
        }
      } else {
        // ⭐ Manejo de errores HTTP
        try {
          final errorData = json.decode(response.body);
          return {
            'success': false, 
            'error': errorData['error'] ?? 
                     errorData['detail'] ?? 
                     errorData['message'] ??
                     'Error del servidor (${response.statusCode})'
          };
        } catch (e) {
          return {
            'success': false, 
            'error': 'Error HTTP ${response.statusCode}: ${response.body}'
          };
        }
      }
    } catch (e) {
      print('❌ Error de conexión: $e');
      return {
        'success': false, 
        'error': 'Error de conexión: $e'
      };
    }
  }

  // ⭐ Método para probar conexión (útil para debug)
  Future<Map<String, dynamic>> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/login/'),
        headers: {'Accept': 'application/json'},
      );
      
      print('✅ Prueba de conexión: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Conexión exitosa'};
      } else if (response.statusCode == 405) {
        return {'success': true, 'message': 'Endpoint existe (método no permitido)'};
      } else {
        return {'success': false, 'error': 'Error HTTP: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'error': 'Error de conexión: $e'};
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  // ⭐ Método adicional para verificar si hay sesión activa
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ⭐ Método para obtener información del usuario si está disponible
  Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http.get(
        Uri.parse('$baseUrl/api/user/profile/'),
        headers: {
          'Authorization': 'Token $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}