import 'dart:async';
import 'package:flutter/material.dart';
import '../models/rutina_model.dart';
import '../models/sesion_model.dart';
import '../services/sesion_service.dart';

class _SerieEditable {
  final int numeroSerie;
  final TextEditingController pesoCtrl;
  final TextEditingController repsCtrl;
  int rir;
  bool completada;

  _SerieEditable({
    required this.numeroSerie,
    required int repsInicial,
    required this.rir,
  })  : pesoCtrl = TextEditingController(text: '20'),
        repsCtrl = TextEditingController(text: repsInicial.toString()),
        completada = false;
}

class WorkoutScreen extends StatefulWidget {
  final int rutinaId;
  final int diaNumero;
  final List<RutinaEjercicioModel> ejercicios;

  const WorkoutScreen({
    super.key,
    required this.rutinaId,
    required this.diaNumero,
    required this.ejercicios,
  });

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final _sesionService = SesionService();
  final _notasCtrl = TextEditingController();
  final DateTime _inicioSesion = DateTime.now();

  late Map<int, List<_SerieEditable>> _seriesPorEjercicio;
  int _fatigaPercibida = 7;
  bool _guardando = false;

  // Temporizador de descanso
  Timer? _restTimer;
  int _segundosRestantes = 0;

  @override
  void initState() {
    super.initState();
    _seriesPorEjercicio = {
      for (final item in widget.ejercicios)
        item.id: List.generate(
          item.seriesObjetivo,
          (index) => _SerieEditable(
            numeroSerie: index + 1,
            repsInicial: item.repsMin,
            rir: item.rirObjetivo,
          ),
        ),
    };
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _notasCtrl.dispose();
    for (final lista in _seriesPorEjercicio.values) {
      for (final s in lista) {
        s.pesoCtrl.dispose();
        s.repsCtrl.dispose();
      }
    }
    super.dispose();
  }

  void _iniciarDescanso(int segundos) {
    _restTimer?.cancel();
    setState(() => _segundosRestantes = segundos);
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_segundosRestantes <= 1) {
        timer.cancel();
        if (mounted) setState(() => _segundosRestantes = 0);
      } else {
        if (mounted) setState(() => _segundosRestantes--);
      }
    });
  }

  Future<void> _finalizarEntrenamiento() async {
    final List<SerieRegistroModel> seriesCompletadas = [];

    for (final item in widget.ejercicios) {
      final lista = _seriesPorEjercicio[item.id] ?? [];
      for (final s in lista) {
        if (s.completada) {
          seriesCompletadas.add(
            SerieRegistroModel(
              ejercicioId: item.ejercicio.id,
              numeroSerie: s.numeroSerie,
              pesoKg: double.tryParse(s.pesoCtrl.text) ?? 0.0,
              repeticionesLogradas: int.tryParse(s.repsCtrl.text) ?? item.repsMin,
              rirReal: s.rir,
              completada: true,
            ),
          );
        }
      }
    }

    if (seriesCompletadas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Marca al menos una serie como completada antes de guardar.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      final duracionMin = DateTime.now().difference(_inicioSesion).inMinutes.clamp(5, 300);

      final sesion = SesionCreateModel(
        rutinaId: widget.rutinaId,
        diaNumero: widget.diaNumero,
        duracionMinutos: duracionMin,
        fatigaPercibida: _fatigaPercibida,
        notas: _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
        series: seriesCompletadas,
      );

      await _sesionService.registrarSesion(sesion);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Entrenamiento guardado con éxito!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Entrenamiento • Día ${widget.diaNumero}'),
        actions: [
          if (_segundosRestantes > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: const Icon(Icons.timer, size: 18),
                label: Text('${_segundosRestantes}s'),
                backgroundColor: Colors.deepOrange.shade100,
                onPressed: () {
                  _restTimer?.cancel();
                  setState(() => _segundosRestantes = 0);
                },
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...widget.ejercicios.map((item) {
            final series = _seriesPorEjercicio[item.id]!;
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.ejercicio.nombre,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Meta: ${item.seriesObjetivo} × ${item.repsMin}-${item.repsMax} reps • RIR ${item.rirObjetivo} • Descanso ${item.descansoSegundos}s',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                    const Divider(height: 20),
                    ...series.map((s) {
                      final repsActual = int.tryParse(s.repsCtrl.text) ?? 0;
                      final subeCarga = s.completada &&
                          repsActual >= item.repsMax &&
                          s.rir <= item.rirObjetivo;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: subeCarga
                              ? Colors.green.shade50
                              : s.completada
                                  ? Colors.deepOrange.shade50
                                  : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 28,
                              child: Text(
                                'S${s.numeroSerie}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: s.pesoCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(
                                  labelText: 'Kg',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: s.repsCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  labelText: 'Reps',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<int>(
                              value: s.rir,
                              underline: const SizedBox(),
                              items: [0, 1, 2, 3, 4]
                                  .map((r) => DropdownMenuItem(value: r, child: Text('RIR $r')))
                                  .toList(),
                              onChanged: (v) => setState(() => s.rir = v!),
                            ),
                            Checkbox(
                              value: s.completada,
                              onChanged: (val) {
                                setState(() => s.completada = val ?? false);
                                if (val == true) {
                                  _iniciarDescanso(item.descansoSegundos);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          }),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Fatiga percibida de la sesión (RPE): $_fatigaPercibida / 10'),
                  Slider(
                    value: _fatigaPercibida.toDouble(),
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$_fatigaPercibida',
                    onChanged: (v) => setState(() => _fatigaPercibida = v.round()),
                  ),
                  TextField(
                    controller: _notasCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notas de la sesión (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _guardando ? null : _finalizarEntrenamiento,
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            icon: _guardando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.check_circle),
            label: const Text('Finalizar y Guardar Sesión'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}