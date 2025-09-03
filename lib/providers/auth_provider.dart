import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  String? _token;
  String? _username;
  bool _isLoading = false;
  String? _error;

  String? get token => _token;
  String? get username => _username;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ⭐ Nuevo método para limpiar errores
  void clearError() {
    _error = null;
    notifyListeners();
  }


  Future<void> testConnection() async {
  try {
    final result = await _authService.testConnection();
    if (result['success'] == true) {
      print('✅ Conexión exitosa con el servidor Django');
    } else {
      print('❌ Error de conexión: ${result['error']}');
      throw Exception(result['error']);
    }
  } catch (e) {
    print('❌ Error al probar conexión: $e');
    throw e;
  }
}

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null; // Limpiar error anterior
    notifyListeners();

    try {
      // ⭐ Cambiamos para usar el nuevo método que devuelve Map
      final result = await _authService.login(username, password);
      
      if (result['success'] == true) {
        _token = result['data']['token'];
        _username = username;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        // ⭐ Manejo de error desde el servidor
        _error = result['error'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      // ⭐ Manejo de errores de conexión
      _error = 'Error de conexión: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _token = null;
    _username = null;
    _error = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    try {
      final token = await _authService.getToken();
      final username = await _authService.getUsername();
      
      if (token != null) {
        _token = token;
        _username = username;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Error al verificar autenticación: $e';
      notifyListeners();
    }
  }
}