import 'package:flutter/material.dart';
import '../models/rutina_model.dart';

void mostrarModalTecnicaEjercicio(BuildContext context, EjercicioModel ejercicio) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF171C1B),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) => ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            ejercicio.nombre,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _chipTag(ejercicio.grupoMuscular.toUpperCase(), const Color(0xFFF4D03F)),
              _chipTag(ejercicio.mecanica.toUpperCase(), const Color(0xFF2ECC71)),
              if (ejercicio.equipoRequerido != null)
                _chipTag(ejercicio.equipoRequerido!.toUpperCase(), Colors.white70),
            ],
          ),
          const SizedBox(height: 16),

          if (ejercicio.gifUrl != null && ejercicio.gifUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: Colors.white,
                height: 210,
                child: Image.network(
                  ejercicio.gifUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.fitness_center, size: 48, color: Colors.black54),
                  ),
                ),
              ),
            ),

          if (ejercicio.musculosSecundarios.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Músculos secundarios (0.5x): ${ejercicio.musculosSecundarios.join(", ")}',
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ],

          if (ejercicio.biomecanica != null && ejercicio.biomecanica!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Biomecánica', style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(ejercicio.biomecanica!, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
          ],

          const SizedBox(height: 16),
          const Text('Instrucciones de ejecución', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          ...ejercicio.instrucciones.asMap().entries.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.key + 1}. ', style: const TextStyle(color: Color(0xFF2ECC71), fontWeight: FontWeight.bold)),
                      Expanded(child: Text(e.value, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.35))),
                    ],
                  ),
                ),
              ),

          if (ejercicio.erroresComunes.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Errores comunes a evitar', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            ...ejercicio.erroresComunes.map(
              (err) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    Expanded(child: Text(err, style: const TextStyle(color: Colors.white70, fontSize: 13))),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 20),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2ECC71),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Entendido, volver al entrenamiento', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _chipTag(String label, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.14),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.6)),
    ),
    child: Text(label, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.bold)),
  );
}