import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/injection/injection.dart';
import '../../../data/datasources/remote/retention_remote_datasource.dart';
import '../../../data/datasources/remote/upload_remote_datasource.dart';

class CutPreferencesSheet extends StatefulWidget {
  final String barberId;
  final String? barberName;
  const CutPreferencesSheet({
    super.key,
    required this.barberId,
    this.barberName,
  });
  static Future<Map<String, dynamic>?> show(
    BuildContext context,
    String barberId, {
    String? barberName,
  }) => showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundCard,
    builder: (_) =>
        CutPreferencesSheet(barberId: barberId, barberName: barberName),
  );
  @override
  State<CutPreferencesSheet> createState() => _CutPreferencesSheetState();
}

class _CutPreferencesSheetState extends State<CutPreferencesSheet> {
  final api = RetentionRemoteDataSource(sl<Dio>());
  final notes = TextEditingController();
  bool loading = true, saving = false, loaded = false;
  String? error, reference;
  int? interval;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await api.preferences(widget.barberId);
      if (!mounted) return;
      setState(() {
        notes.text = data['notes'] as String? ?? '';
        reference = data['referenceImageUrl'] as String?;
        interval = data['intervalDays'] as int?;
        loading = false;
        loaded = true;
      });
    } catch (e) {
      if (mounted)
        setState(() {
          error = RetentionRemoteDataSource.message(e);
          loading = false;
        });
    }
  }

  Future<void> image() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final url = await sl<UploadRemoteDataSource>().uploadFile(
        File(picked.path),
      );
      if (mounted) setState(() => reference = url);
    } catch (_) {
      if (mounted)
        setState(
          () => error =
              'No pudimos abrir o subir la imagen. Tus datos anteriores siguen guardados.',
        );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final data = await api.savePreferences(
        widget.barberId,
        notes: notes.text,
        referenceImageUrl: reference,
        intervalDays: interval,
      );
      if (mounted) Navigator.pop(context, data);
    } catch (e) {
      if (mounted) setState(() => error = RetentionRemoteDataSource.message(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tu corte, a tu manera',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (widget.barberName != null) ...[
            Text(
              'Con ${widget.barberName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
          ],
          const Text(
            'Guarda preferencias para este barbero. Podrás revisarlas antes de incluirlas en una reserva.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (!loaded) ...[
            Text(error ?? 'No pudimos cargar tus preferencias.'),
            TextButton(onPressed: load, child: const Text('Reintentar')),
          ] else ...[
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  error!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            TextField(
              controller: notes,
              enabled: !saving,
              maxLength: 1000,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: '¿Cómo te gusta el corte?',
                hintText:
                    'Por ejemplo: laterales al 0,5 y conservar el largo arriba',
              ),
            ),
            if (reference != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  AppConstants.buildImageUrl(reference),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Text('Imagen de referencia guardada'),
                ),
              ),
              TextButton(
                onPressed: saving
                    ? null
                    : () => setState(() => reference = null),
                child: const Text('Quitar referencia'),
              ),
            ],
            OutlinedButton.icon(
              onPressed: saving ? null : image,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Elegir imagen de referencia'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Recordarme el próximo corte'),
              subtitle: const Text(
                'Después de una visita completada, según la frecuencia que elijas.',
              ),
              value: interval != null,
              onChanged: saving
                  ? null
                  : (enabled) => setState(() => interval = enabled ? 28 : null),
            ),
            if (interval != null)
              DropdownButtonFormField<int>(
                initialValue: interval,
                decoration: const InputDecoration(labelText: '¿Cada cuánto?'),
                items:
                    {
                          14: 'Cada 2 semanas',
                          21: 'Cada 3 semanas',
                          28: 'Cada 4 semanas',
                          42: 'Cada 6 semanas',
                          if (![14, 21, 28, 42].contains(interval))
                            interval!: 'Cada $interval días',
                        }.entries
                        .map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                        )
                        .toList(),
                onChanged: saving
                    ? null
                    : (value) => setState(() => interval = value),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: saving ? null : save,
                child: Text(saving ? 'Guardando…' : 'Guardar preferencias'),
              ),
            ),
            if (error != null)
              TextButton(
                onPressed: saving ? null : load,
                child: const Text('Volver a cargar'),
              ),
          ],
        ],
      ),
    ),
  );
}
