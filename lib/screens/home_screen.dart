import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/rutina_model.dart';
import '../services/auth_service.dart';
import '../widgets/ejercicio_tecnica_sheet.dart';
import 'login_screen.dart';
import 'pase_membresia_screen.dart';
import 'perfil_screen.dart';
import 'progreso_screen.dart';
import 'workout_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _client = ApiClient();
  RutinaModel? _rutina;
  bool _loading = true;
  int _tabIndex = 0; // 0: Pase, 1: Rutina, 2: Progreso, 3: Perfil
  String _nombreUsuario = 'Socio Elevation Gym';
  bool _esAdmin = false;

  @override
  void initState() {
    super.initState();
    _inicializarDatos();
  }

  Future<void> _inicializarDatos() async {
    await Future.wait([
      _cargarPerfilBasico(),
      _cargarRutina(),
    ]);
  }

  Future<void> _cargarPerfilBasico() async {
    try {
      final usuario = await AuthService().getMe();
      if (mounted) {
        setState(() {
          _nombreUsuario = '${usuario.nombres} ${usuario.apellidos}'.trim();
          _esAdmin = usuario.rolNombre == 'admin';
        });
      }
    } catch (_) {}
  }

  Future<void> _cargarRutina() async {
    setState(() => _loading = true);
    try {
      final res = await _client.dio.get(ApiConstants.rutinaActiva);
      setState(() => _rutina = RutinaModel.fromJson(res.data));
    } catch (_) {
      setState(() => _rutina = null);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generarRutina() async {
    setState(() => _loading = true);
    try {
      final res = await _client.dio.post(ApiConstants.generarRutina);
      setState(() => _rutina = RutinaModel.fromJson(res.data));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al generar rutina: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<int, List<RutinaEjercicioModel>> _agruparPorDia(List<RutinaEjercicioModel> lista) {
    final mapa = <int, List<RutinaEjercicioModel>>{};
    for (final item in lista) {
      mapa.putIfAbsent(item.diaNumero, () => []).add(item);
    }
    for (final ejerciciosDia in mapa.values) {
      ejerciciosDia.sort((a, b) => a.orden.compareTo(b.orden));
    }
    final diasOrdenados = mapa.keys.toList()..sort();
    return {for (final d in diasOrdenados) d: mapa[d]!};
  }

  Widget _buildBottomNav() {
    return NavigationBar(
      selectedIndex: _tabIndex,
      onDestinationSelected: (i) {
        setState(() => _tabIndex = i);
        // Al volver a la pestaña Rutina, recarga por si el usuario regeneró desde Perfil
        if (i == 1) _cargarRutina();
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.badge_outlined),
          selectedIcon: Icon(Icons.badge),
          label: 'Pase',
        ),
        NavigationDestination(
          icon: Icon(Icons.fitness_center_outlined),
          selectedIcon: Icon(Icons.fitness_center),
          label: 'Rutina',
        ),
        NavigationDestination(
          icon: Icon(Icons.show_chart),
          label: 'Progreso',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    );
  }

  Future<void> _cerrarSesion() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Future<void> _abrirModoHoy(int dia) async {
    int minutosHoy = 35;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Modo Hoy'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('¿Cuánto tiempo tienes hoy? $minutosHoy min'),
              Slider(
                value: minutosHoy.toDouble(),
                min: 20,
                max: 90,
                divisions: 14,
                label: '$minutosHoy min',
                onChanged: (v) => setDialogState(() => minutosHoy = v.round()),
              ),
              const Text(
                'Se ajustarán series y descansos solo para esta sesión, sin cambiar tu rutina base.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ajustar y ver'),
            ),
          ],
        ),
      ),
    );

    if (confirmar != true || _rutina == null) return;

    try {
      final res = await _client.dio.get(
        ApiConstants.modoHoy(_rutina!.id, dia, minutosHoy),
      );
      final ejerciciosAjustados = (res.data['ejercicios'] as List<dynamic>? ?? []);

      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          builder: (_, controller) => ListView(
            controller: controller,
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Día $dia · Modo Hoy ($minutosHoy min)',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ...ejerciciosAjustados.map((ej) {
                final ss = ej['superserie'] != null ? '[${ej['superserie']}] ' : '';
                return Card(
                  child: ListTile(
                    title: Text('$ss${ej['nombre']}'),
                    subtitle: Text(
                      '${ej['series_objetivo']} series × ${ej['reps_min']}-${ej['reps_max']} reps • ${ej['descanso_segundos']}s descanso',
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar Modo Hoy: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // PESTAÑA 0: Pase Digital Elevation Gym (CU-19)
    if (_tabIndex == 0) {
      return Scaffold(
        body: PaseMembresiaScreen(
          nombreUsuario: _nombreUsuario,
          nombreRutinaHoy: _rutina?.splitTipo.toUpperCase(),
          onIrARutina: () => setState(() => _tabIndex = 1),
        ),
        bottomNavigationBar: _buildBottomNav(),
      );
    }

    // PESTAÑA 2: Progreso y Métricas
    if (_tabIndex == 2) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mi Progreso y Métricas'),
          actions: [
            IconButton(icon: const Icon(Icons.logout), onPressed: _cerrarSesion),
          ],
        ),
        body: const ProgresoScreen(),
        bottomNavigationBar: _buildBottomNav(),
      );
    }

    // PESTAÑA 3: Perfil de Usuario
    if (_tabIndex == 3) {
      return Scaffold(
        body: const PerfilScreen(),
        bottomNavigationBar: _buildBottomNav(),
      );
    }

    // PESTAÑA 1: Rutina Personalizada (CU-13 y CU-14)
    if (_loading) {
      return Scaffold(
        body: const Center(child: CircularProgressIndicator()),
        bottomNavigationBar: _buildBottomNav(),
      );
    }

    if (_rutina == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mi Plan de Entrenamiento'),
          actions: [
            IconButton(icon: const Icon(Icons.logout), onPressed: _cerrarSesion),
          ],
        ),
        body: Center(
          child: FilledButton.icon(
            onPressed: _generarRutina,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generar Mi Rutina Personalizada'),
          ),
        ),
        bottomNavigationBar: _buildBottomNav(),
      );
    }

    final diasMap = _agruparPorDia(_rutina!.ejercicios);
    final dias = diasMap.keys.toList();

    return DefaultTabController(
      length: dias.length,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_rutina!.nombre, style: const TextStyle(fontSize: 16)),
              Text(
                'Split: ${_rutina!.splitTipo.toUpperCase()}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Regenerar rutina',
              onPressed: _generarRutina,
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _cerrarSesion,
            ),
          ],
          bottom: TabBar(
            isScrollable: dias.length > 4,
            tabs: dias.map((d) => Tab(text: 'Día $d')).toList(),
          ),
        ),
        body: TabBarView(
          children: dias.map((dia) {
            final ejerciciosDia = diasMap[dia]!;
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: ejerciciosDia.length,
                    itemBuilder: (context, index) {
                      final item = ejerciciosDia[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          children: [
                            ListTile(
                              onTap: () => mostrarModalTecnicaEjercicio(
                                context,
                                item.ejercicio,
                              ),
                              leading: item.ejercicio.gifUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        item.ejercicio.gifUrl!,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.fitness_center),
                                      ),
                                    )
                                  : const Icon(Icons.fitness_center),
                              title: Text(
                                '${item.orden}. ${item.ejercicio.nombre}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '${item.seriesObjetivo} series × ${item.repsMin}-${item.repsMax} reps • RIR ${item.rirObjetivo} • ${item.descansoSegundos}s',
                              ),
                              trailing: const Icon(
                                Icons.info_outline_rounded,
                                size: 20,
                              ),
                            ),
                            if (item.alternativas.isNotEmpty)
                              Theme(
                                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                                  dense: true,
                                  leading: const Icon(Icons.swap_horiz_rounded, size: 18),
                                  title: Text(
                                    'Alternativas si está ocupado (${item.alternativas.length})',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                                  ),
                                  children: item.alternativas.map((alt) {
                                    return ListTile(
                                      dense: true,
                                      contentPadding: const EdgeInsets.only(left: 32, right: 16),
                                      title: Text(alt.nombre, style: const TextStyle(fontSize: 13)),
                                      subtitle: Text(
                                        'Equipo: ${alt.equipoRequerido ?? "variado"} · Ver técnica',
                                        style: const TextStyle(fontSize: 11.5),
                                      ),
                                      trailing: const Icon(Icons.visibility_outlined, size: 17),
                                      onTap: () => mostrarModalTecnicaEjercicio(context, alt),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _abrirModoHoy(dia),
                          icon: const Icon(Icons.timer_outlined, size: 18),
                          label: const Text('Modo Hoy: ajustar por tiempo'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkoutScreen(
                                  rutinaId: _rutina!.id,
                                  diaNumero: dia,
                                  ejercicios: ejerciciosDia,
                                ),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: const Icon(Icons.play_arrow),
                          label: Text('Iniciar Entrenamiento • Día $dia'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        bottomNavigationBar: _buildBottomNav(),
      ),
    );
  }
}