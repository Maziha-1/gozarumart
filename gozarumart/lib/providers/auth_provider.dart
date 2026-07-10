import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../utils/api_constants.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  UserModel? _user;

  bool get isAuthenticated => _token != null;
  UserModel? get user => _user;
  String? get token => _token;

  Future<void> login(String email, String password) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/login');
    try {
      final response = await http.post(
        url,
        body: {'email': email, 'password': password},
      ).timeout(const Duration(seconds: 10));

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        _token = responseData['access_token'];
        _user = UserModel.fromJson(responseData['user']);
        
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('auth_token', _token!);
        
        notifyListeners();
      } else {
        String errorMessage = responseData['message'] ?? 'Login failed';
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          final List<String> messages = [];
          errors.forEach((key, value) {
            if (value is List) {
              messages.addAll(value.map((e) => e.toString()));
            } else {
              messages.add(value.toString());
            }
          });
          if (messages.isNotEmpty) {
            errorMessage = messages.join('\n');
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/register');
    try {
      final response = await http.post(
        url,
        body: {'name': name, 'email': email, 'password': password},
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 'success') {
        _token = responseData['access_token'];
        _user = UserModel.fromJson(responseData['user']);
        
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('auth_token', _token!);
        
        notifyListeners();
      } else {
        String errorMessage = responseData['message'] ?? 'Registration failed';
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          final List<String> messages = [];
          errors.forEach((key, value) {
            if (value is List) {
              messages.addAll(value.map((e) => e.toString()));
            } else {
              messages.add(value.toString());
            }
          });
          if (messages.isNotEmpty) {
            errorMessage = messages.join('\n');
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    if (_token != null) {
      final url = Uri.parse('${ApiConstants.baseUrl}/logout');
      try {
        await http.post(
          url,
          headers: {'Authorization': 'Bearer $_token'},
        );
      } catch (e) {
        // Ignore error on logout
      }
    }
    
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('auth_token');
    
    notifyListeners();
  }

  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('auth_token')) {
      return false;
    }
    
    _token = prefs.getString('auth_token');
    return true;
  }
}
