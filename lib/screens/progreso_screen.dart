import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/progreso_model.dart';
import '../services/progreso_service.dart';

class ProgresoScreen extends StatefulWidget {
  const ProgresoScreen({super.key});

  @override
  State<ProgresoScreen> createState() => _ProgresoScreenState();
}

class _ProgresoScreenState extends State<ProgresoScreen> {
  final _service = ProgresoService();
  ProgresoResumenModel? _resumen;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.obtenerResumen();
      if (mounted) setState(() => _resumen = data);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _abrirFormularioEvaluacion() {
    final pesoCtrl = TextEditingController();
    final cinturaCtrl = TextEditingController();
    final caderaCtrl = TextEditingController();
    final brazoCtrl = TextEditingController();
    final musloCtrl = TextEditingController();
    final notasCtrl = TextEditingController();
    bool guardando = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Nuevo Control Antropométrico',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.yellowAccent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Registra tus medidas periódicas para evaluar evolución',
                      style: TextStyle(color: Colors.white60, fontSize: 12.5),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: pesoCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Peso corporal (kg) *',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: cinturaCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Cintura (cm)',
                              prefixIcon: Icon(Icons.straighten_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: caderaCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Cadera (cm)',
                              prefixIcon: Icon(Icons.straighten_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: brazoCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Brazo (cm)',
                              prefixIcon: Icon(Icons.fitness_center_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: musloCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Muslo (cm)',
                              prefixIcon: Icon(Icons.accessibility_new_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notasCtrl,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Observaciones (opcional)',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: guardando
                            ? null
                            : () async {
                                final peso = double.tryParse(pesoCtrl.text);
                                if (peso == null || peso <= 20) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Ingresa un peso válido en kg'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  return;
                                }

                                setModalState(() => guardando = true);
                                try {
                                  await _service.registrarEvaluacion(
                                    EvaluacionCreateModel(
                                      pesoKg: peso,
                                      cinturaCm: double.tryParse(cinturaCtrl.text),
                                      caderaCm: double.tryParse(caderaCtrl.text),
                                      brazoCm: double.tryParse(brazoCtrl.text),
                                      musloCm: double.tryParse(musloCtrl.text),
                                      notas: notasCtrl.text.trim(),
                                    ),
                                  );
                                  if (!ctx.mounted) return;
                                  Navigator.pop(ctx);
                                  _cargarDatos();
                                } catch (e) {
                                  setModalState(() => guardando = false);
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString().replaceAll('Exception: ', '')),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                        child: guardando
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Text('GUARDAR EVALUACIÓN'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.yellowAccent),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_rounded, color: Colors.redAccent, size: 48),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _cargarDatos,
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final r = _resumen!;
    final cambioPositivo = (r.cambioPesoKg ?? 0) >= 0;

    return Scaffold(
      body: RefreshIndicator(
        color: AppTheme.yellowAccent,
        backgroundColor: AppTheme.cardDark,
        onRefresh: _cargarDatos,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    titulo: 'Sesiones',
                    valor: '${r.totalSesiones}',
                    icono: Icons.event_available_rounded,
                    accentColor: AppTheme.yellowAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    titulo: 'Tonelaje Total',
                    valor: '${r.volumenTotalKg.toStringAsFixed(0)} kg',
                    icono: Icons.fitness_center_rounded,
                    accentColor: AppTheme.emeraldAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    titulo: 'Peso Actual',
                    valor: r.pesoActualKg != null && r.pesoActualKg! > 0
                        ? '${r.pesoActualKg!.toStringAsFixed(1)} kg'
                        : '--',
                    icono: Icons.monitor_weight_outlined,
                    accentColor: AppTheme.yellowAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    titulo: 'Diferencia Peso',
                    valor: r.cambioPesoKg != null
                        ? '${cambioPositivo ? '+' : ''}${r.cambioPesoKg!.toStringAsFixed(1)} kg'
                        : '--',
                    icono: Icons.trending_up_rounded,
                    accentColor: cambioPositivo ? AppTheme.emeraldAccent : AppTheme.yellowAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'HISTORIAL DE EVALUACIONES',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w800,
                color: AppTheme.yellowAccent,
              ),
            ),
            const SizedBox(height: 10),
            if (r.historialEvaluaciones.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text(
                    'Aún no tienes evaluaciones registradas. Presiona "Registrar Medidas" para guardar tu punto de partida.',
                    style: TextStyle(color: Colors.white70, height: 1.4),
                  ),
                ),
              )
            else
              ...r.historialEvaluaciones.map(
                (ev) {
                  final detalles = [
                    if (ev.cinturaCm != null) 'Cintura: ${ev.cinturaCm} cm',
                    if (ev.caderaCm != null) 'Cadera: ${ev.caderaCm} cm',
                    if (ev.brazoCm != null) 'Brazo: ${ev.brazoCm} cm',
                    if (ev.musloCm != null) 'Muslo: ${ev.musloCm} cm',
                  ].join(' • ');

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.yellowAccent.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.straighten_rounded, color: AppTheme.yellowAccent, size: 20),
                      ),
                      title: Text(
                        '${ev.pesoKg.toStringAsFixed(1)} kg · ${ev.fecha}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      subtitle: detalles.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                detalles,
                                style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                              ),
                            )
                          : null,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.yellowAccent,
        foregroundColor: Colors.black,
        onPressed: _abrirFormularioEvaluacion,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Registrar Medidas',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color accentColor;

  const _MetricCard({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icono, color: accentColor, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              titulo,
              style: const TextStyle(fontSize: 12, color: Colors.white60),
            ),
            const SizedBox(height: 4),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}