import 'package:flutter/material.dart';
import '../core/api/api_client.dart';
import '../core/api/api_constants.dart';
import '../models/rutina_model.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _client = ApiClient();
  RutinaModel? _rutina;
  bool _loading = true;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Plan de Entrenamiento'),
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rutina == null
              ? Center(
                  child: FilledButton.icon(
                    onPressed: _generarRutina,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Generar Mi Rutina Personalizada'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Colors.deepOrange.shade50,
                      child: ListTile(
                        title: Text(
                          _rutina!.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Split: ${_rutina!.splitTipo.toUpperCase()}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Regenerar rutina',
                          onPressed: _generarRutina,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._rutina!.ejercicios.map(
                      (item) => Card(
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
                          title: Text('Día ${item.diaNumero} • ${item.ejercicio.nombre}'),
                          subtitle: Text(
                            '${item.seriesObjetivo} series × ${item.repsMin}-${item.repsMax} reps • RIR ${item.rirObjetivo} • Descanso ${item.descansoSegundos}s',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}