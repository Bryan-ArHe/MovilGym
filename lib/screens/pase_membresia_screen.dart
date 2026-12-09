import 'package:flutter/material.dart';
import '../models/membresia_model.dart';
import '../services/membresia_service.dart';

class PaseMembresiaScreen extends StatefulWidget {
  final String nombreUsuario;
  final String? nombreRutinaHoy;
  final VoidCallback onIrARutina;

  const PaseMembresiaScreen({
    super.key,
    required this.nombreUsuario,
    this.nombreRutinaHoy,
    required this.onIrARutina,
  });

  @override
  State<PaseMembresiaScreen> createState() => _PaseMembresiaScreenState();
}

class _PaseMembresiaScreenState extends State<PaseMembresiaScreen> {
  static const Color _bgDark = Color(0xFF101413);
  static const Color _cardDark = Color(0xFF171C1B);
  static const Color _tileDark = Color(0xFF232928);
  static const Color _yellowAccent = Color(0xFFF4D03F);
  static const Color _emeraldAccent = Color(0xFF2ECC71);

  final _service = MembresiaService();
  MembresiaModel? _membresia;
  bool _cargando = true;
  bool _procesandoCheckIn = false;

  @override
  void initState() {
    super.initState();
    _cargarMembresia();
  }

  Future<void> _cargarMembresia() async {
    setState(() => _cargando = true);
    try {
      final data = await _service.obtenerActiva();
      if (mounted) setState(() => _membresia = data);
    } catch (e) {
      _mostrarSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _hacerCheckIn() async {
    setState(() => _procesandoCheckIn = true);
    try {
      final actualizada = await _service.registrarCheckIn();
      if (mounted) {
        setState(() => _membresia = actualizada);
        _mostrarSnack('Ingreso Día ${actualizada.ingresosConsumidos} registrado. ¡A entrenar!');
      }
    } catch (e) {
      _mostrarSnack(e.toString().replaceFirst('Exception: ', ''), isError: true);
    } finally {
      if (mounted) setState(() => _procesandoCheckIn = false);
    }
  }

  void _mostrarSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: isError ? Colors.redAccent.shade700 : _emeraldAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatearFecha(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]}-${parts[1]}-${parts[0].substring(2)}';
  }

  void _mostrarModalQR(MembresiaModel m) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _yellowAccent, width: 1.5),
        ),
        title: const Text(
          'Pase de Acceso QR',
          textAlign: TextAlign.center,
          style: TextStyle(color: _yellowAccent, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.qr_code_2_rounded, size: 170, color: Colors.black87),
            ),
            const SizedBox(height: 14),
            Text(
              widget.nombreUsuario,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'ID Pase #${m.id} · ${m.ingresosConsumidos}/${m.diasTotales} ingresos',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar', style: TextStyle(color: _yellowAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgDark,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator(color: _yellowAccent))
                  : _membresia == null
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          color: _yellowAccent,
                          backgroundColor: _cardDark,
                          onRefresh: _cargarMembresia,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                            child: _buildContenidoMembresia(_membresia!),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _tileDark,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Icon(Icons.fitness_center_rounded, color: _yellowAccent, size: 20),
              ),
              const SizedBox(width: 8),
              RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  children: [
                    TextSpan(text: 'Movil', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'Gym', style: TextStyle(color: _emeraldAccent)),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  'assets/images/elevation_gym_logo.png',
                  height: 32,
                  width: 32,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.shield, color: _yellowAccent, size: 28),
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Elevation Gym',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _tileDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Text(
                      'Pase Digital',
                      style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.card_membership_rounded, color: _yellowAccent, size: 56),
            const SizedBox(height: 16),
            const Text(
              'Sin pase de ingreso activo',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Activa tu tarjeta digital de 30 sesiones (Lunes a Sábado) para registrar tu asistencia.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: _yellowAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                setState(() => _cargando = true);
                try {
                  final nuevo = await _service.activarPase();
                  if (mounted) setState(() => _membresia = nuevo);
                } catch (e) {
                  _mostrarSnack(e.toString(), isError: true);
                } finally {
                  if (mounted) setState(() => _cargando = false);
                }
              },
              icon: const Icon(Icons.add_card_rounded),
              label: const Text('Activar Pase 30 Días', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContenidoMembresia(MembresiaModel m) {
    final esDomingo = DateTime.now().weekday == DateTime.sunday && !m.atiendeDomingos;
    final progreso = (m.ingresosConsumidos / m.diasTotales).clamp(0.0, 1.0);
    final siguienteDia = (m.ingresosConsumidos + 1).clamp(1, m.diasTotales);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CONTROL DE INGRESO',
          style: TextStyle(color: Colors.white60, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        const Text(
          'PASE DE MEMBRESÍA',
          style: TextStyle(color: _yellowAccent, fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _cardDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _yellowAccent.withOpacity(0.65), width: 1.3),
            boxShadow: [
              BoxShadow(
                color: _yellowAccent.withOpacity(0.08),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDatoSocio('NOMBRE:', widget.nombreUsuario),
                        const SizedBox(height: 8),
                        _buildDatoSocio('FECHA INICIO:', _formatearFecha(m.fechaInicio)),
                        const SizedBox(height: 8),
                        _buildDatoSocio('VENCIMIENTO:', _formatearFecha(m.fechaVencimiento)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      SizedBox(
                        height: 86,
                        width: 86,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: progreso,
                              strokeWidth: 7,
                              backgroundColor: _tileDark,
                              valueColor: const AlwaysStoppedAnimation<Color>(_yellowAccent),
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${m.ingresosConsumidos} / ${m.diasTotales}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Text(
                                    'Ingresos',
                                    style: TextStyle(color: Colors.white60, fontSize: 10),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _emeraldAccent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _emeraldAccent.withOpacity(0.6)),
                        ),
                        child: Text(
                          '${m.estado.toUpperCase()} · ${m.ingresosRestantes} disp.',
                          style: const TextStyle(
                            color: _emeraldAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(color: Colors.white12, height: 1),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: m.diasTotales,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, index) {
                  final numeroDia = index + 1;
                  final completado = numeroDia <= m.ingresosConsumidos;
                  final esSiguienteHoy = numeroDia == siguienteDia && m.puedeIngresarHoy;

                  return GestureDetector(
                    onTap: completado && index < m.ingresosRegistrados.length
                        ? () => _mostrarSnack('Ingreso #$numeroDia registrado el ${_formatearFecha(m.ingresosRegistrados[index])}')
                        : null,
                    child: Container(
                      decoration: BoxDecoration(
                        color: completado ? _yellowAccent : _tileDark,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: esSiguienteHoy
                              ? _yellowAccent
                              : (completado ? _yellowAccent : Colors.white12),
                          width: esSiguienteHoy ? 1.8 : 1.0,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '$numeroDia',
                            style: TextStyle(
                              color: completado ? Colors.black : (esSiguienteHoy ? Colors.white : Colors.white54),
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          if (completado)
                            const Positioned(
                              right: 3,
                              bottom: 3,
                              child: Icon(Icons.check_circle, size: 10, color: Colors.black87),
                            ),
                          if (esSiguienteHoy)
                            const Positioned(
                              right: 4,
                              bottom: 4,
                              child: CircleAvatar(radius: 2.5, backgroundColor: _yellowAccent),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: _tileDark,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: Colors.white70, size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${m.gimnasioDireccion} (Lun–Sáb)',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _mostrarModalQR(m),
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18, color: _yellowAccent),
                    label: const Text('Acceso QR', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: m.puedeIngresarHoy ? _yellowAccent : _tileDark,
              foregroundColor: m.puedeIngresarHoy ? Colors.black : Colors.white60,
              disabledBackgroundColor: _tileDark,
              disabledForegroundColor: Colors.white54,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: (m.puedeIngresarHoy && !_procesandoCheckIn) ? _hacerCheckIn : null,
            icon: _procesandoCheckIn
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                  )
                : Icon(
                    esDomingo
                        ? Icons.event_busy_rounded
                        : (m.puedeIngresarHoy ? Icons.qr_code_scanner_rounded : Icons.check_circle_outline),
                  ),
            label: Text(
              m.puedeIngresarHoy
                  ? 'Registrar Ingreso Hoy (Día $siguienteDia)'
                  : (m.motivoBloqueo ?? 'Ingreso no disponible hoy'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: TextButton.icon(
            onPressed: widget.onIrARutina,
            icon: const Icon(Icons.fitness_center_rounded, color: _yellowAccent, size: 18),
            label: Text(
              widget.nombreRutinaHoy != null
                  ? 'Ir a Mi Rutina (${widget.nombreRutinaHoy}) →'
                  : 'Ir a Mi Rutina del Día →',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatoSocio(String label, String valor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w600)),
        Text(valor, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}