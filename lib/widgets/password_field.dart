import 'package:flutter/material.dart';

class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool mostrarFortaleza;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final String? Function(String?)? validator;

  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Contraseña',
    this.mostrarFortaleza = false,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.validator,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _oculta = true;
  double _fuerza = 0.0;

  @override
  void initState() {
    super.initState();
    if (widget.mostrarFortaleza) {
      widget.controller.addListener(_evaluarFortaleza);
    }
  }

  @override
  void dispose() {
    if (widget.mostrarFortaleza) {
      widget.controller.removeListener(_evaluarFortaleza);
    }
    super.dispose();
  }

  void _evaluarFortaleza() {
    final text = widget.controller.text;
    double score = 0;
    if (text.length >= 6) score += 0.34;
    if (RegExp(r'[A-Z]').hasMatch(text) && RegExp(r'[a-z]').hasMatch(text)) score += 0.33;
    if (RegExp(r'[0-9!@#\$&*~]').hasMatch(text)) score += 0.33;
    if (mounted) setState(() => _fuerza = score.clamp(0.0, 1.0));
  }

  Color get _colorFuerza {
    if (_fuerza <= 0.34) return Colors.redAccent;
    if (_fuerza <= 0.67) return const Color(0xFFF4D03F);
    return const Color(0xFF2ECC71);
  }

  String get _textoFuerza {
    if (_fuerza <= 0.34) return 'Débil (mín. 6 caracteres)';
    if (_fuerza <= 0.67) return 'Media (agrega números o símbolos)';
    return 'Segura';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          obscureText: _oculta,
          textInputAction: widget.textInputAction,
          autofillHints: const [AutofillHints.password],
          onFieldSubmitted: (_) => widget.onSubmitted?.call(),
          validator: widget.validator ??
              (val) {
                if (val == null || val.isEmpty) return 'Ingresa tu contraseña';
                if (val.length < 6) return 'Mínimo 6 caracteres';
                return null;
              },
          decoration: InputDecoration(
            labelText: widget.label,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              tooltip: _oculta ? 'Mostrar contraseña' : 'Ocultar contraseña',
              icon: Icon(
                _oculta ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              ),
              onPressed: () => setState(() => _oculta = !_oculta),
            ),
          ),
        ),
        if (widget.mostrarFortaleza && widget.controller.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _fuerza,
              minHeight: 4,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(_colorFuerza),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _textoFuerza,
            style: TextStyle(color: _colorFuerza, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}