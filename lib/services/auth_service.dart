//  VitalCare — Service Auth Flutter ↔ FastAPI
//  Login, Register, Profil, Logout


import 'package:flutter/material.dart';
import 'api_client.dart';

class AuthService extends ChangeNotifier {

  final _api = ApiClient();

  // État utilisateur connecté 
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;

  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading    => _isLoading;
  bool get isLoggedIn   => _currentUser != null;
  String get userRole   => _currentUser?['role'] ?? '';

  
  //  Connexion
  
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post(
        '/api/auth/login',
        body: {'email': email, 'password': password},
        requiresAuth: false,
      );

      // Sauvegarde les tokens JWT
      await _api.saveTokens(
        accessToken:  response['access_token'],
        refreshToken: response['refresh_token'],
      );

      // Sauvegarde l'utilisateur en mémoire
      _currentUser = response['user'];
      notifyListeners();

      return response;

    } on ApiException {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  
  //  Inscription
  
  Future<Map<String, dynamic>> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String role,
    String? tel,
    String? specialite,
    String? numeroOrdinal,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post(
        '/api/auth/register',
        body: {
          'nom':            nom,
          'prenom':         prenom,
          'email':          email,
          'password':       password,
          'role':           role,
          if (tel != null)            'tel':            tel,
          if (specialite != null)     'specialite':     specialite,
          if (numeroOrdinal != null)  'numero_ordinal': numeroOrdinal,
        },
        requiresAuth: false,
      );

      return response;

    } on ApiException {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  
  //  Récupérer le profil connecté
  
  Future<void> fetchMe() async {
    try {
      final response = await _api.get('/api/auth/me');
      _currentUser = response;
      notifyListeners();
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Token expiré → essaie de rafraîchir
        final refreshed = await _api.refreshAccessToken();
        if (refreshed) {
          await fetchMe();
        } else {
          await logout();
        }
      }
    }
  }

  
  //  Mise à jour profil
  
  Future<Map<String, dynamic>> updateProfile({
    String? nom,
    String? prenom,
    String? tel,
    String? password,
  }) async {
    final response = await _api.put(
      '/api/auth/me',
      body: {
        if (nom      != null) 'nom':      nom,
        if (prenom   != null) 'prenom':   prenom,
        if (tel      != null) 'tel':      tel,
        if (password != null) 'password': password,
      },
    );

    // Met à jour l'utilisateur en mémoire
    _currentUser = response;
    notifyListeners();
    return response;
  }

  
  //  Déconnexion
  
  Future<void> logout() async {
    try {
      await _api.post('/api/auth/logout');
    } catch (_) {
      // On déconnecte même si l'appel échoue
    } finally {
      await _api.clearTokens();
      _currentUser = null;
      notifyListeners();
    }
  }

  
  //  Vérification au démarrage de l'app
  
  Future<bool> checkAuthOnStartup() async {
    final loggedIn = await _api.isLoggedIn();
    if (loggedIn) {
      await fetchMe();
      return _currentUser != null;
    }
    return false;
  }
}