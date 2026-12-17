import 'package:flutter/material.dart';
import '../models/perfil_model.dart';
import '../services/auth_service.dart';
import '../services/perfil_service.dart';
import 'login_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final PerfilService _perfilService = PerfilService();
  final AuthService _authService = AuthService();

  PerfilModel? _perfil;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final perfil = await _perfilService.obtenerPerfil();
      if (!mounted) return;
      setState(() {
        _perfil = perfil;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  void _mostrarSnack(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  Future<void> _abrirEditarNombre() async {
    if (_perfil == null) return;
    final nombresCtrl = TextEditingController(text: _perfil!.nombres);
    final apellidosCtrl = TextEditingController(text: _perfil!.apellidos);

    final guardado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar datos personales'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombresCtrl,
              decoration: const InputDecoration(labelText: 'Nombres'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: apellidosCtrl,
              decoration: const InputDecoration(labelText: 'Apellidos'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (guardado != true) return;
    try {
      final actualizado = await _perfilService.actualizarPerfil(
        nombres: nombresCtrl.text,
        apellidos: apellidosCtrl.text,
      );
      if (!mounted) return;
      setState(() => _perfil = actualizado);
      _mostrarSnack('Perfil actualizado');
    } catch (e) {
      _mostrarSnack(e.toString().replaceFirst('Exception: ', ''), esError: true);
    }
  }

  Future<void> _abrirEditarPreferencias() async {
    if (_perfil?.anamnesis == null) {
      _mostrarSnack('Primero completa tu evaluación inicial', esError: true);
      return;
    }

    int dias = (_perfil!.anamnesis!.diasSemana ?? 3).clamp(2, 6);
    int minutos = (_perfil!.anamnesis!.minutosPorSesion ?? 60).clamp(20, 180);

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Disponibilidad de entrenamiento'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Días por semana: $dias'),
              Slider(
                value: dias.toDouble(),
                min: 2,
                max: 6,
                divisions: 4,
                label: '$dias días',
                onChanged: (v) => setDialogState(() => dias = v.round()),
              ),
              const SizedBox(height: 12),
              Text('Minutos por sesión: $minutos min'),
              Slider(
                value: minutos.toDouble(),
                min: 20,
                max: 120,
                divisions: 10,
                label: '$minutos min',
                onChanged: (v) => setDialogState(() => minutos = v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (confirmar != true) return;

    try {
      final res = await _perfilService.actualizarPreferencias(
        diasSemana: dias,
        minutosPorSesion: minutos,
        regenerarRutina: false,
      );

      if (res.requiereRegenerar && mounted) {
        final regenerar = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('¿Regenerar tu rutina?'),
            content: Text(
              'Cambiaste tu disponibilidad a $dias días / $minutos min. '
              '¿Deseas generar una nueva rutina adaptada ahora? '
              'Tu historial anterior se conservará.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Después'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Regenerar ahora'),
              ),
            ],
          ),
        );

        if (regenerar == true) {
          await _perfilService.actualizarPreferencias(
            diasSemana: dias,
            minutosPorSesion: minutos,
            regenerarRutina: true,
          );
          _mostrarSnack('Preferencias guardadas y nueva rutina generada');
        } else {
          _mostrarSnack('Preferencias guardadas');
        }
      } else {
        _mostrarSnack(res.mensaje);
      }

      await _cargarPerfil();
    } catch (e) {
      _mostrarSnack(e.toString().replaceFirst('Exception: ', ''), esError: true);
    }
  }

  Future<void> _abrirCambiarPassword() async {
    final actualCtrl = TextEditingController();
    final nuevaCtrl = TextEditingController();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: actualCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña actual'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nuevaCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Nueva contraseña (mín. 6 caracteres)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;
    try {
      final msg = await _perfilService.cambiarPassword(
        passwordActual: actualCtrl.text,
        passwordNueva: nuevaCtrl.text,
      );
      _mostrarSnack(msg);
    } catch (e) {
      _mostrarSnack(e.toString().replaceFirst('Exception: ', ''), esError: true);
    }
  }

  Future<void> _cerrarSesion() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _cargarPerfil,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _cargarPerfil,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Tarjeta de usuario
                      Card(
                        child: ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(
                            _perfil!.nombreCompleto,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${_perfil!.email}\nRol: ${_perfil!.rol}'),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: _abrirEditarNombre,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tarjeta de rutina y preferencias
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Entrenamiento',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: _abrirEditarPreferencias,
                                    icon: const Icon(Icons.tune, size: 18),
                                    label: const Text('Editar días/hora'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _perfil!.tieneRutinaActiva
                                    ? 'Rutina activa: ${_perfil!.nombreRutinaActiva}'
                                    : 'Sin rutina activa',
                              ),
                              if (_perfil!.anamnesis != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  '${_perfil!.anamnesis!.diasSemana ?? '-'} días/semana · '
                                  '${_perfil!.anamnesis!.minutosPorSesion ?? '-'} min/sesión',
                                ),
                                Text(
                                  'Objetivo: ${_perfil!.anamnesis!.objetivoPrincipal ?? '-'} '
                                  '· Nivel: ${_perfil!.anamnesis!.nivelId ?? '-'}',
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Tarjeta de membresía
                      if (_perfil!.membresia != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Membresía · ${_perfil!.membresia!.gimnasioNombre}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Estado: ${_perfil!.membresia!.activa ? 'Activa' : 'Inactiva / Vencida'}',
                                ),
                                Text(
                                  'Días restantes: ${_perfil!.membresia!.diasRestantes} '
                                  'de ${_perfil!.membresia!.diasTotales} '
                                  '(usados: ${_perfil!.membresia!.diasUsados})',
                                ),
                                Text(
                                  'Vence: ${_perfil!.membresia!.fechaVencimiento.toIso8601String().split('T').first}',
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Acciones de cuenta
                      ListTile(
                        leading: const Icon(Icons.lock_outline),
                        title: const Text('Cambiar contraseña'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _abrirCambiarPassword,
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.redAccent),
                        title: const Text(
                          'Cerrar sesión',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                        onTap: _cerrarSesion,
                      ),
                    ],
                  ),
                ),
    );
  }
}