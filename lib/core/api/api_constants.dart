import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Cambia a true cuando despliegues tu backend en Render/Railway
  static const bool _isProduction = true;

  static const String _prodUrl = 'https://miprogreso.onrender.com/api/v1';
  static const String _pcLanIp = '10.113.218.80';

  static String get baseUrl {
    if (_isProduction) return _prodUrl;
    return kIsWeb
        ? 'http://127.0.0.1:8000/api/v1'
        : 'http://$_pcLanIp:8000/api/v1';
  }

  // Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String me = '/auth/me';
  static const String anamnesis = '/anamnesis/';
  static const String anamnesisMe = '/anamnesis/me';
  static const String generarRutina = '/rutinas/generar';
  static const String rutinaActiva = '/rutinas/activa';
  static const String sesiones = '/sesiones/';
  static const String evaluaciones = '/progreso/evaluaciones';
  static const String resumenProgreso = '/progreso/resumen';
  static const String membresiaActiva = '/membresia/activa';
  static const String membresiaCheckIn = '/membresia/check-in';
  static const String membresiaAsignar = '/membresia/asignar';
  static const String membresiaPanelAdmin = '/membresia/admin/panel';
  static const String perfilMe = '/perfil/me';
  static const String perfilPassword = '/perfil/me/password';
  static const String perfilPreferencias = '/perfil/me/preferencias';

  // Rutinas
  static String reemplazarEjercicio(int rutinaId, int rutinaEjercicioId) =>
      '/api/v1/rutinas/$rutinaId/ejercicios/$rutinaEjercicioId/reemplazar';

  static String modoHoy(int rutinaId, int diaNumero, int minutosHoy) =>
      '/api/v1/rutinas/$rutinaId/dias/$diaNumero/modo-hoy?minutos_hoy=$minutosHoy';
}