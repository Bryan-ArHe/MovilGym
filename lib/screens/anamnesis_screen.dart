import 'package:flutter/material.dart';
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

  Future<void> _guardar() async {
    setState(() => _saving = true);
    try {
      final fechaStr =
          '${_fechaNacimiento.year}-${_fechaNacimiento.month.toString().padLeft(2, '0')}-${_fechaNacimiento.day.toString().padLeft(2, '0')}';

      final modelo = AnamnesisModel(
        fechaNacimiento: fechaStr,
        sexoBiologico: _sexoBiologico,
        pesoInicialKg: double.tryParse(_pesoCtrl.text) ?? 70.0,
        estaturaCm: double.tryParse(_estaturaCtrl.text) ?? 170.0,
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
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Evaluación Inicial (Anamnesis)')),
      body: Stepper(
        currentStep: _currentStep,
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
                FilledButton(
                  onPressed: _saving ? null : details.onStepContinue,
                  child: Text(_currentStep == 3 ? 'Finalizar y Continuar' : 'Siguiente'),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Atrás'),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('1. Biometría y Actividad'),
            isActive: _currentStep >= 0,
            content: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Fecha de nacimiento'),
                  subtitle: Text('${_fechaNacimiento.day}/${_fechaNacimiento.month}/${_fechaNacimiento.year}'),
                  trailing: const Icon(Icons.calendar_today),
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
                DropdownButtonFormField<String>(
                  initialValue: _sexoBiologico,
                  decoration: const InputDecoration(labelText: 'Sexo biológico'),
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
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Peso (kg)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _estaturaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Estatura (cm)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _actividadLaboral,
                  decoration: const InputDecoration(labelText: 'Actividad laboral'),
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
            title: const Text('2. Salud y Lesiones (PAR-Q)'),
            isActive: _currentStep >= 1,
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
                const Text('Selecciona zonas con molestias o lesiones previas:'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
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
            title: const Text('3. Experiencia en Fuerza'),
            isActive: _currentStep >= 2,
            content: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('¿Tienes experiencia previa levantando pesas?'),
                  value: _experienciaPrevia,
                  onChanged: (v) => setState(() => _experienciaPrevia = v),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _nivelId,
                  decoration: const InputDecoration(labelText: 'Nivel actual'),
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
            title: const Text('4. Objetivo y Disponibilidad'),
            isActive: _currentStep >= 3,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _objetivo,
                  decoration: const InputDecoration(labelText: 'Objetivo principal'),
                  items: const [
                    DropdownMenuItem(value: 'hipertrofia', child: Text('Hipertrofia (Ganancia muscular)')),
                    DropdownMenuItem(value: 'perdida_grasa', child: Text('Pérdida de grasa')),
                    DropdownMenuItem(value: 'fuerza', child: Text('Fuerza máxima')),
                    DropdownMenuItem(value: 'salud', child: Text('Salud y acondicionamiento')),
                  ],
                  onChanged: (v) => setState(() => _objetivo = v!),
                ),
                const SizedBox(height: 16),
                Text('Días por semana: $_diasSemana días'),
                Slider(
                  value: _diasSemana.toDouble(),
                  min: 2,
                  max: 6,
                  divisions: 4,
                  label: '$_diasSemana días',
                  onChanged: (v) => setState(() => _diasSemana = v.round()),
                ),
                Text('Duración por sesión: $_minutosSesion min'),
                Slider(
                  value: _minutosSesion.toDouble(),
                  min: 30,
                  max: 120,
                  divisions: 6,
                  label: '$_minutosSesion min',
                  onChanged: (v) => setState(() => _minutosSesion = v.round()),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _equipamiento,
                  decoration: const InputDecoration(labelText: 'Equipamiento disponible'),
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