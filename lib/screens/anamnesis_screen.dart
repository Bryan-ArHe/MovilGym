import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/anamnesis_model.dart';
import '../services/anamnesis_service.dart';
import 'home_screen.dart';

class AnamnesisScreen extends StatefulWidget {
  const AnamnesisScreen({super.key});

  @override
  State<AnamnesisScreen> createState() => _AnamnesisScreenState();
}

class _AnamnesisScreenState extends State<AnamnesisScreen> {
  final _service = AnamnesisService();
  int _currentStep = 0;
  bool _saving = false;

  // Paso 1: Biometría
  DateTime _fechaNacimiento = DateTime(1995, 1, 1);
  String _sexoBiologico = 'M';
  final _pesoCtrl = TextEditingController(text: '75');
  final _estaturaCtrl = TextEditingController(text: '175');
  String _actividadLaboral = 'sedentario';

  // Paso 2: Seguridad y lesiones
  bool _parqApto = true;
  final List<String> _opcionesLesion = ['hombro', 'espalda_baja', 'rodilla', 'muneca', 'cuello'];
  final Set<String> _zonasSeleccionadas = {};

  // Paso 3: Experiencia
  bool _experienciaPrevia = true;
  String _nivelId = 'intermedio';

  // Paso 4: Objetivo y disponibilidad
  String _objetivo = 'hipertrofia';
  int _diasSemana = 4;
  int _minutosSesion = 60;
  String _equipamiento = 'gimnasio_completo';

  @override
  void initState() {
    super.initState();
    _pesoCtrl.addListener(() => setState(() {}));
    _estaturaCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pesoCtrl.dispose();
    _estaturaCtrl.dispose();
    super.dispose();
  }

  double? get _imcCalculado {
    final peso = double.tryParse(_pesoCtrl.text);
    final estCm = double.tryParse(_estaturaCtrl.text);
    if (peso == null || estCm == null || peso < 30 || estCm < 100) return null;
    final estM = estCm / 100;
    return peso / (estM * estM);
  }

  Future<void> _guardar() async {
    final peso = double.tryParse(_pesoCtrl.text);
    final estatura = double.tryParse(_estaturaCtrl.text);
    if (peso == null || peso < 30 || peso > 250 || estatura == null || estatura < 100 || estatura > 230) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verifica que tu peso (30-250 kg) y estatura (100-230 cm) sean válidos.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      setState(() => _currentStep = 0);
      return;
    }

    setState(() => _saving = true);
    try {
      final fechaStr =
          '${_fechaNacimiento.year}-${_fechaNacimiento.month.toString().padLeft(2, '0')}-${_fechaNacimiento.day.toString().padLeft(2, '0')}';

      final modelo = AnamnesisModel(
        fechaNacimiento: fechaStr,
        sexoBiologico: _sexoBiologico,
        pesoInicialKg: peso,
        estaturaCm: estatura,
        actividadLaboral: _actividadLaboral,
        parqApto: _parqApto,
        zonasLesion: _zonasSeleccionadas.toList(),
        experienciaPreviaFuerza: _experienciaPrevia,
        nivelId: _nivelId,
        objetivoPrincipal: _objetivo,
        diasSemana: _diasSemana,
        minutosPorSesion: _minutosSesion,
        equipamientoDisponible: _equipamiento,
      );

      await _service.guardarAnamnesis(modelo);
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.redAccent.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imc = _imcCalculado;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Evaluación Inicial (Anamnesis)'),
            Text(
              'Personaliza tu rutina biomecánica',
              style: TextStyle(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepTapped: (step) => setState(() => _currentStep = step),
        onStepContinue: () {
          if (_currentStep < 3) {
            setState(() => _currentStep++);
          } else {
            _guardar();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: FilledButton(
                      onPressed: _saving ? null : details.onStepContinue,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                            )
                          : Text(_currentStep == 3 ? 'Finalizar y Continuar' : 'Siguiente'),
                    ),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _saving ? null : details.onStepCancel,
                    child: const Text('Atrás'),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('1. Biometría y Actividad', style: TextStyle(fontWeight: FontWeight.bold)),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            content: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.inputFill,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.cake_outlined, color: AppTheme.yellowAccent),
                    title: const Text('Fecha de nacimiento', style: TextStyle(fontSize: 13, color: Colors.white70)),
                    subtitle: Text(
                      '${_fechaNacimiento.day.toString().padLeft(2, '0')}/${_fechaNacimiento.month.toString().padLeft(2, '0')}/${_fechaNacimiento.year}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                    ),
                    trailing: const Icon(Icons.calendar_today_rounded, size: 18, color: AppTheme.yellowAccent),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _fechaNacimiento,
                        firstDate: DateTime(1940),
                        lastDate: DateTime.now().subtract(const Duration(days: 365 * 14)),
                      );
                      if (picked != null) setState(() => _fechaNacimiento = picked);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _sexoBiologico,
                  dropdownColor: AppTheme.cardDark,
                  decoration: const InputDecoration(
                    labelText: 'Sexo biológico',
                    prefixIcon: Icon(Icons.wc_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'M', child: Text('Masculino')),
                    DropdownMenuItem(value: 'F', child: Text('Femenino')),
                  ],
                  onChanged: (v) => setState(() => _sexoBiologico = v!),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _pesoCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Peso (kg)',
                          prefixIcon: Icon(Icons.monitor_weight_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _estaturaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Estatura (cm)',
                          prefixIcon: Icon(Icons.height_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
                if (imc != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.emeraldAccent.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.emeraldAccent.withOpacity(0.4)),
                    ),
                    child: Text(
                      'IMC estimado: ${imc.toStringAsFixed(1)} kg/m²',
                      style: const TextStyle(
                        color: AppTheme.emeraldAccent,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _actividadLaboral,
                  dropdownColor: AppTheme.cardDark,
                  decoration: const InputDecoration(
                    labelText: 'Actividad laboral',
                    prefixIcon: Icon(Icons.work_outline_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'sedentario', child: Text('Sedentario (oficina/estudio)')),
                    DropdownMenuItem(value: 'ligero', child: Text('Ligero (caminatas frecuentes)')),
                    DropdownMenuItem(value: 'moderado_intenso', child: Text('Moderado / Intenso (trabajo físico)')),
                  ],
                  onChanged: (v) => setState(() => _actividadLaboral = v!),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('2. Salud y Lesiones (PAR-Q)', style: TextStyle(fontWeight: FontWeight.bold)),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('¿Apto médicamente para actividad física?'),
                  subtitle: const Text('Sin dolor torácico, mareos ni restricciones médicas'),
                  value: _parqApto,
                  onChanged: (v) => setState(() => _parqApto = v),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selecciona zonas con molestias o lesiones previas (el algoritmo filtrará ejercicios de riesgo):',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _opcionesLesion.map((zona) {
                    final selected = _zonasSeleccionadas.contains(zona);
                    return FilterChip(
                      label: Text(zona.replaceAll('_', ' ').toUpperCase()),
                      selected: selected,
                      onSelected: (val) {
                        setState(() {
                          val ? _zonasSeleccionadas.add(zona) : _zonasSeleccionadas.remove(zona);
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('3. Experiencia en Fuerza', style: TextStyle(fontWeight: FontWeight.bold)),
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            content: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('¿Tienes experiencia previa levantando pesas?'),
                  value: _experienciaPrevia,
                  onChanged: (v) => setState(() => _experienciaPrevia = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _nivelId,
                  dropdownColor: AppTheme.cardDark,
                  decoration: const InputDecoration(
                    labelText: 'Nivel actual',
                    prefixIcon: Icon(Icons.trending_up_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'principiante', child: Text('Principiante (< 6 meses)')),
                    DropdownMenuItem(value: 'intermedio', child: Text('Intermedio (6 meses - 2 años)')),
                    DropdownMenuItem(value: 'avanzado', child: Text('Avanzado (> 2 años)')),
                  ],
                  onChanged: (v) => setState(() => _nivelId = v!),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('4. Objetivo y Disponibilidad', style: TextStyle(fontWeight: FontWeight.bold)),
            isActive: _currentStep >= 3,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _objetivo,
                  dropdownColor: AppTheme.cardDark,
                  decoration: const InputDecoration(
                    labelText: 'Objetivo principal',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'hipertrofia', child: Text('Hipertrofia (Ganancia muscular)')),
                    DropdownMenuItem(value: 'perdida_grasa', child: Text('Pérdida de grasa')),
                    DropdownMenuItem(value: 'fuerza', child: Text('Fuerza máxima')),
                    DropdownMenuItem(value: 'salud', child: Text('Salud y acondicionamiento')),
                  ],
                  onChanged: (v) => setState(() => _objetivo = v!),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Días por semana: $_diasSemana días',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Text(
                      'Lun–Sáb (Dom cerrado)',
                      style: TextStyle(color: AppTheme.yellowAccent, fontSize: 11.5),
                    ),
                  ],
                ),
                Slider(
                  value: _diasSemana.toDouble(),
                  min: 2,
                  max: 6,
                  divisions: 4,
                  label: '$_diasSemana días',
                  onChanged: (v) => setState(() => _diasSemana = v.round()),
                ),
                Text(
                  'Duración por sesión: $_minutosSesion min',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Slider(
                  value: _minutosSesion.toDouble(),
                  min: 30,
                  max: 120,
                  divisions: 6,
                  label: '$_minutosSesion min',
                  onChanged: (v) => setState(() => _minutosSesion = v.round()),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _equipamiento,
                  dropdownColor: AppTheme.cardDark,
                  decoration: const InputDecoration(
                    labelText: 'Equipamiento disponible',
                    prefixIcon: Icon(Icons.fitness_center_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'gimnasio_completo', child: Text('Gimnasio completo')),
                    DropdownMenuItem(value: 'casa', child: Text('En casa / Peso corporal y mancuernas')),
                  ],
                  onChanged: (v) => setState(() => _equipamiento = v!),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}