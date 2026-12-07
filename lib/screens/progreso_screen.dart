import 'package:flutter/material.dart';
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
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Nuevo Control Antropométrico',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: pesoCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Peso corporal (kg) *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: cinturaCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Cintura (cm)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: caderaCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Cadera (cm)',
                              border: OutlineInputBorder(),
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
                            decoration: const InputDecoration(
                              labelText: 'Brazo (cm)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: musloCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Muslo (cm)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notasCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Observaciones (opcional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: guardando
                          ? null
                          : () async {
                              final peso = double.tryParse(pesoCtrl.text);
                              if (peso == null || peso <= 20) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Ingresa un peso válido en kg')),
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
                      child: Text(guardando ? 'Guardando...' : 'Guardar Evaluación'),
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
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: _cargarDatos, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    final r = _resumen!;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _cargarDatos,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    titulo: 'Sesiones',
                    valor: '${r.totalSesiones}',
                    icono: Icons.event_available,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    titulo: 'Tonelaje Total',
                    valor: '${r.volumenTotalKg.toStringAsFixed(0)} kg',
                    icono: Icons.fitness_center,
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
                    icono: Icons.monitor_weight,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    titulo: 'Diferencia Peso',
                    valor: r.cambioPesoKg != null
                        ? '${r.cambioPesoKg! >= 0 ? '+' : ''}${r.cambioPesoKg!.toStringAsFixed(1)} kg'
                        : '--',
                    icono: Icons.trending_up,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Historial de Evaluaciones',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (r.historialEvaluaciones.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aún no tienes evaluaciones registradas. Toca + para agregar la primera.'),
                ),
              )
            else
              ...r.historialEvaluaciones.map(
                (ev) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.straighten, color: Colors.deepOrange),
                    title: Text('${ev.pesoKg.toStringAsFixed(1)} kg • ${ev.fecha}'),
                    subtitle: Text(
                      [
                        if (ev.cinturaCm != null) 'Cintura: ${ev.cinturaCm} cm',
                        if (ev.caderaCm != null) 'Cadera: ${ev.caderaCm} cm',
                        if (ev.brazoCm != null) 'Brazo: ${ev.brazoCm} cm',
                        if (ev.musloCm != null) 'Muslo: ${ev.musloCm} cm',
                      ].join(' • '),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormularioEvaluacion,
        icon: const Icon(Icons.add),
        label: const Text('Registrar Medidas'),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;

  const _MetricCard({
    required this.titulo,
    required this.valor,
    required this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: Colors.deepOrange, size: 22),
            const SizedBox(height: 8),
            Text(titulo, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}