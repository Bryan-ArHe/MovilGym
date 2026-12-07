import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/rutina_model.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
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
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _cargarRutina();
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

  @override
  Widget build(BuildContext context) {
    if (_tabIndex == 1) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mi Progreso y Métricas'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await AuthService().logout();
                if (!context.mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),
          ],
        ),
        body: const ProgresoScreen(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Rutina'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Progreso'),
          ],
        ),
      );
    }

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_rutina == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mi Plan de Entrenamiento')),
        body: Center(
          child: FilledButton.icon(
            onPressed: _generarRutina,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generar Mi Rutina Personalizada'),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Rutina'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Progreso'),
          ],
        ),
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
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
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
              onPressed: () async {
                await AuthService().logout();
                if (!context.mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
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
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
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
                          title: Text('${item.orden}. ${item.ejercicio.nombre}'),
                          subtitle: Text(
                            '${item.seriesObjetivo} series × ${item.repsMin}-${item.repsMax} reps • RIR ${item.rirObjetivo} • Descanso ${item.descansoSegundos}s',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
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
                ),
              ],
            );
          }).toList(),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Rutina'),
            NavigationDestination(icon: Icon(Icons.show_chart), label: 'Progreso'),
          ],
        ),
      ),
    );
  }
}