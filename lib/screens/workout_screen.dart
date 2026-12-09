import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/rutina_model.dart';
import '../models/sesion_model.dart';
import '../services/sesion_service.dart';
import '../widgets/ejercicio_tecnica_sheet.dart';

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
    FocusScope.of(context).unfocus();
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
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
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
          backgroundColor: AppTheme.emeraldAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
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
        title: Text('Entrenamiento · Día ${widget.diaNumero}'),
        actions: [
          if (_segundosRestantes > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ActionChip(
                avatar: const Icon(Icons.timer_rounded, size: 18, color: Colors.black),
                label: Text(
                  '${_segundosRestantes}s',
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900),
                ),
                backgroundColor: AppTheme.yellowAccent,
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
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.orden}. ${item.ejercicio.nombre}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Meta: ${item.seriesObjetivo} × ${item.repsMin}-${item.repsMax} reps • RIR ${item.rirObjetivo} • ${item.descansoSegundos}s',
                                style: const TextStyle(color: Colors.white60, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Ver técnica y GIF',
                          icon: const Icon(Icons.info_outline_rounded, color: AppTheme.yellowAccent),
                          onPressed: () => mostrarModalTecnicaEjercicio(context, item.ejercicio),
                        ),
                      ],
                    ),
                    const Divider(height: 20, color: Colors.white12),
                    ...series.map((s) {
                      final repsActual = int.tryParse(s.repsCtrl.text) ?? 0;
                      final subeCarga = s.completada &&
                          repsActual >= item.repsMax &&
                          s.rir <= item.rirObjetivo;

                      final Color rowBg = subeCarga
                          ? AppTheme.emeraldAccent.withOpacity(0.18)
                          : s.completada
                              ? AppTheme.yellowAccent.withOpacity(0.14)
                              : AppTheme.inputFill;

                      final Color borderCol = subeCarga
                          ? AppTheme.emeraldAccent
                          : s.completada
                              ? AppTheme.yellowAccent.withOpacity(0.7)
                              : Colors.white10;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: rowBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderCol),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 30,
                                  child: Text(
                                    'S${s.numeroSerie}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: subeCarga
                                          ? AppTheme.emeraldAccent
                                          : (s.completada ? AppTheme.yellowAccent : Colors.white70),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: s.pesoCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(
                                      labelText: 'Kg',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: s.repsCtrl,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setState(() {}),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    decoration: const InputDecoration(
                                      labelText: 'Reps',
                                      isDense: true,
                                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                DropdownButton<int>(
                                  value: s.rir,
                                  dropdownColor: AppTheme.cardDark,
                                  underline: const SizedBox(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                  items: [0, 1, 2, 3, 4]
                                      .map((r) => DropdownMenuItem(value: r, child: Text('RIR $r')))
                                      .toList(),
                                  onChanged: (v) => setState(() => s.rir = v!),
                                ),
                                Checkbox(
                                  value: s.completada,
                                  activeColor: subeCarga ? AppTheme.emeraldAccent : AppTheme.yellowAccent,
                                  checkColor: Colors.black,
                                  onChanged: (val) {
                                    setState(() => s.completada = val ?? false);
                                    if (val == true) {
                                      _iniciarDescanso(item.descansoSegundos);
                                    }
                                  },
                                ),
                              ],
                            ),
                            if (subeCarga)
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Icon(Icons.trending_up_rounded, size: 14, color: AppTheme.emeraldAccent),
                                    SizedBox(width: 6),
                                    Text(
                                      'Doble progresión alcanzada: ¡Sube +2.5 kg la próxima sesión!',
                                      style: TextStyle(
                                        color: AppTheme.emeraldAccent,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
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
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Fatiga percibida (RPE)',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        '$_fatigaPercibida / 10',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppTheme.yellowAccent,
                        ),
                      ),
                    ],
                  ),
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
                      prefixIcon: Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _guardando ? null : _finalizarEntrenamiento,
              icon: _guardando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : const Icon(Icons.check_circle_rounded),
              label: const Text('FINALIZAR Y GUARDAR SESIÓN'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}