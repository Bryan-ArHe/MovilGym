import 'package:flutter/material.dart';
import '../models/panel_dueno_model.dart';
import '../services/membresia_service.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  static const Color _bgDark = Color(0xFF101413);
  static const Color _cardDark = Color(0xFF171C1B);
  static const Color _yellowAccent = Color(0xFFF4D03F);
  static const Color _emeraldAccent = Color(0xFF2ECC71);

  final _service = MembresiaService();
  PanelDuenoModel? _panel;
  bool _cargando = true;
  String _busqueda = '';
  String _filtro = 'todos'; // todos | activa | por_vencer | sin_membresia

  @override
  void initState() {
    super.initState();
    _cargarPanel();
  }

  Future<void> _cargarPanel() async {
    setState(() => _cargando = true);
    try {
      final data = await _service.obtenerPanelDueno();
      if (mounted) setState(() => _panel = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar panel: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _abrirModalActivar(AlumnoAdminItem alumno) async {
    String metodoPago = 'efectivo';
    final montoCtrl = TextEditingController();

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateModal) => AlertDialog(
          backgroundColor: _cardDark,
          title: Text(
            'Activar pase · ${alumno.nombreCompleto}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'efectivo', label: Text('Efectivo')),
                  ButtonSegment(value: 'qr', label: Text('QR')),
                ],
                selected: {metodoPago},
                onSelectionChanged: (val) =>
                    setStateModal(() => metodoPago = val.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: montoCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Monto Bs (opcional)',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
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
              child: const Text('Activar 30 sesiones'),
            ),
          ],
        ),
      ),
    );

    if (confirmado == true) {
      await _service.activarPaseParaAlumno(
        usuarioId: alumno.usuarioId,
        metodoPago: metodoPago,
        monto: int.tryParse(montoCtrl.text.trim()) ?? 0,
      );
      await _cargarPanel();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final alumnosFiltrados = (_panel?.alumnos ?? []).where((a) {
      final matchTexto = a.nombreCompleto.toLowerCase().contains(_busqueda) ||
          a.email.toLowerCase().contains(_busqueda);
      if (!matchTexto) return false;
      if (_filtro == 'todos') return true;
      return a.estado == _filtro;
    }).toList();

    return Scaffold(
      backgroundColor: _bgDark,
      body: RefreshIndicator(
        onRefresh: _cargarPanel,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                _kpiCard('Activos', '${_panel?.totalActivos ?? 0}', _emeraldAccent),
                const SizedBox(width: 8),
                _kpiCard('Por vencer', '${_panel?.totalPorVencer ?? 0}', _yellowAccent),
                const SizedBox(width: 8),
                _kpiCard('Pendientes', '${_panel?.totalSinMembresia ?? 0}', Colors.orangeAccent),
                const SizedBox(width: 8),
                _kpiCard('Hoy', '${_panel?.ingresosHoy ?? 0}', Colors.lightBlueAccent),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar alumno por nombre o correo...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: _cardDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _busqueda = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _chipFiltro('todos', 'Todos'),
                  _chipFiltro('sin_membresia', 'Pendientes'),
                  _chipFiltro('por_vencer', 'Por vencer'),
                  _chipFiltro('activa', 'Activos'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...alumnosFiltrados.map((a) => Card(
                  color: _cardDark,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(a.nombreCompleto,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      a.estado == 'sin_membresia'
                          ? 'Sin membresía · ${a.email}'
                          : '${a.ingresosRestantes}/${a.diasTotales} sesiones · Vence: ${a.fechaVencimiento ?? "-"}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    trailing: FilledButton(
                      onPressed: () => _abrirModalActivar(a),
                      child: Text(a.estado == 'sin_membresia' ? 'Activar' : 'Renovar'),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard(String titulo, String valor, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: _cardDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Text(valor,
                style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(titulo, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _chipFiltro(String key, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filtro == key,
        onSelected: (_) => setState(() => _filtro = key),
      ),
    );
  }
}