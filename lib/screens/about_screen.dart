import 'package:flutter/material.dart';

import '../themes/app_theme.dart';
import '../widgets/widgets.dart';

/// Pantalla informativa de foco con créditos del equipo y formulario de sugerencias.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _movieController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _movieController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de foco')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BentoContainer(
              color: AppTheme.indigoBlue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.acidLime,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'v1.0.0',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkBlack,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'foco',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.surfaceWhite,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Explorador de cine en estética Bento-grid claro con búsqueda en vivo, tráilers integrados y Watchlist persistente.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: AppTheme.surfaceWhite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const BentoContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Equipo de desarrollo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkBlack,
                    ),
                  ),
                  SizedBox(height: 12),
                  _AuthorRow(
                    initials: 'JE',
                    name: 'Jesús Ernández',
                    role: 'Desarrollo Flutter y arquitectura',
                  ),
                  SizedBox(height: 10),
                  _AuthorRow(
                    initials: 'AA',
                    name: 'Abdul Aboujokh',
                    role: 'Diseño Bento UI e integración API',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const BentoContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Datos y tecnología',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.inkBlack,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Proyecto final de Programación 3 impulsado por The Movie Database (TMDB), Provider, SharedPreferences y reproducción integrada de YouTube.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            BentoContainer(
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sugerir mejora o película',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.inkBlack,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Envía una recomendación para futuras versiones de foco.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _movieController,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Título o tema',
                        hint: 'Ej. Modo filtro por género',
                      ),
                      validator: (value) {
                        final clean = value?.trim() ?? '';
                        if (clean.isEmpty) {
                          return 'Ingresa un título o tema.';
                        }
                        if (clean.length < 3) {
                          return 'Debe tener al menos 3 caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: _inputDecoration(
                        label: 'Comentario',
                        hint: 'Cuéntanos qué te gustaría ver en la app...',
                      ),
                      validator: (value) {
                        final clean = value?.trim() ?? '';
                        if (clean.isEmpty) {
                          return 'Escribe un comentario breve.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitSuggestion,
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Enviar sugerencia'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la decoración consistente para los campos del formulario.
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppTheme.mistGray,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.indigoBlue, width: 1.5),
      ),
    );
  }

  /// Valida los campos limpios con trim(), reinicia el formulario y muestra confirmación.
  void _submitSuggestion() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final title = _movieController.text.trim();
    FocusScope.of(context).unfocus();
    _movieController.clear();
    _noteController.clear();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          backgroundColor: AppTheme.inkBlack,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            'Sugerencia "$title" registrada. ¡Gracias por aportar a foco!',
            style: const TextStyle(color: AppTheme.surfaceWhite),
          ),
        ),
      );
  }
}

/// Fila con avatar de iniciales para mostrar a cada integrante del equipo.
class _AuthorRow extends StatelessWidget {
  final String initials;
  final String name;
  final String role;

  const _AuthorRow({
    required this.initials,
    required this.name,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppTheme.acidLime,
          child: Text(
            initials,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.inkBlack,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkBlack,
                ),
              ),
              Text(
                role,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
