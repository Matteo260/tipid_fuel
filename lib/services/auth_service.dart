import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _usernameKey = 'username';
  static const String _passwordKey = 'password';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Registration Logic (Still works if you want to show it)
  static Future<void> register(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_passwordKey, password);
  }

  // --- FIXED FOR DEMO MODE ---
  // Papasok kahit ano basta may laman ang fields.
  static Future<bool> verify(String username, String password) async {
    if (username.isNotEmpty && password.isNotEmpty) {
      return true; 
    }
    return false;
  }

  // Finalize Login Session
  // Dito natin ise-save yung "Acido" o kahit anong tinype mo para mag-sync sa Home Screen.
  static Future<void> login(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_usernameKey, username);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Gamitin ang remove imbes na clear para hindi mabura lahat ng settings
    // kung may iba ka pang data na naka-save.
    await prefs.remove(_isLoggedInKey);
  }

  static Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_usernameKey) ?? "Acido";
  }

  static Future<void> setUsername(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usernameKey, name);
  }
}