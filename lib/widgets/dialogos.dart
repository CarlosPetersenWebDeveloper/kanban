// ============================================================
//  Diálogos reutilizables
//  Funciones que abren un diálogo y devuelven el resultado.
//  Los que tienen campos de texto usan un StatefulWidget interno
//  para poder hacer dispose() del TextEditingController (si no,
//  quedan "colgados" en memoria = buena práctica que un revisor mira).
// ============================================================

import 'package:flutter/material.dart';

import '../models/tarjeta.dart';
import '../utils/paleta.dart';

// Pide un texto simple (crear/renombrar). Devuelve el texto o null.
Future<String?> pedirTexto(
  BuildContext context, {
  required String titulo,
  String inicial = '',
  String hint = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogoTexto(titulo: titulo, inicial: inicial, hint: hint),
  );
}

// Confirma una acción peligrosa. Devuelve true si aceptó. (Sin campos -> sin controller.)
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  String okTexto = 'Borrar',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(okTexto),
        ),
      ],
    ),
  );
  return r ?? false;
}

// Editor de tarjeta: título + descripción + color.
// Devuelve (titulo, descripcion, indiceColor) o null.
Future<(String, String, int)?> editorTarjeta(
  BuildContext context, {
  Tarjeta? tarjeta,
}) {
  return showDialog<(String, String, int)>(
    context: context,
    builder: (_) => _DialogoTarjeta(tarjeta: tarjeta),
  );
}

// ---------- Widgets internos (con dispose de los controllers) ----------

class _DialogoTexto extends StatefulWidget {
  final String titulo;
  final String inicial;
  final String hint;
  const _DialogoTexto({
    required this.titulo,
    required this.inicial,
    required this.hint,
  });

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _DialogoTarjeta extends StatefulWidget {
  final Tarjeta? tarjeta;
  const _DialogoTarjeta({this.tarjeta});

  @override
  State<_DialogoTarjeta> createState() => _DialogoTarjetaState();
}

class _DialogoTarjetaState extends State<_DialogoTarjeta> {
  late final TextEditingController _titulo =
      TextEditingController(text: widget.tarjeta?.titulo ?? '');
  late final TextEditingController _desc =
      TextEditingController(text: widget.tarjeta?.descripcion ?? '');
  late int _color = widget.tarjeta?.color ?? 0;

  @override
  void dispose() {
    _titulo.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.tarjeta == null ? 'Nueva tarjeta' : 'Editar tarjeta'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titulo,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _desc,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'Descripción (opcional)'),
            ),
            const SizedBox(height: 16),
            const Text('Color', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < paletaTarjetas.length; i++)
                  _PuntoColor(
                    color: paletaTarjetas[i],
                    seleccionado: _color == i,
                    onTap: () => setState(() => _color = i),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            final t = _titulo.text.trim();
            if (t.isEmpty) return; // sin título no guarda
            Navigator.pop(context, (t, _desc.text.trim(), _color));
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

// Un puntito de color elegible. Si color == null = "sin color".
class _PuntoColor extends StatelessWidget {
  final Color? color;
  final bool seleccionado;
  final VoidCallback onTap;
  const _PuntoColor({
    required this.color,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primario = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
          shape: BoxShape.circle,
          border: Border.all(
            color: seleccionado ? primario : Colors.grey,
            width: seleccionado ? 3 : 1,
          ),
        ),
        child: color == null
            ? const Icon(Icons.not_interested, size: 18, color: Colors.grey)
            : (seleccionado
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null),
      ),
    );
  }
}
