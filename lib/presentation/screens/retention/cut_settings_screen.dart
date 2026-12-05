import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/injection/injection.dart';
import '../../../data/datasources/remote/retention_remote_datasource.dart';
import '../../widgets/retention/cut_preferences_sheet.dart';

class CutSettingsScreen extends StatefulWidget {
  const CutSettingsScreen({super.key});

  @override
  State<CutSettingsScreen> createState() => _CutSettingsScreenState();
}

class _CutSettingsScreenState extends State<CutSettingsScreen> {
  final search = TextEditingController();
  Timer? debounce;
  bool searching = false;
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> items = [];
  int requestId = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final id = ++requestId;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await RetentionRemoteDataSource(
        sl<Dio>(),
      ).listPreferences(search: searching ? search.text : null);
      if (mounted && id == requestId)
        setState(() {
          items = result;
          loading = false;
        });
    } catch (e) {
      if (mounted && id == requestId)
        setState(() {
          error = RetentionRemoteDataSource.message(e);
          loading = false;
        });
    }
  }

  Future<void> edit(Map<String, dynamic> barber) async {
    final result = await CutPreferencesSheet.show(
      context,
      barber['id'] as String,
      barberName: barber['name'] as String,
    );
    if (mounted && result != null) await load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mis cortes y recordatorios')),
    body: RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Todo en tu perfil',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Gestiona aquí cómo te gusta el corte y cuándo volver. Las preferencias y los recordatorios se guardan por barbero, para que puedas elegir algo distinto con cada uno.',
          ),
          const SizedBox(height: 20),
          if (!searching)
            OutlinedButton.icon(
              onPressed: () {
                setState(() => searching = true);
                load();
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Añadir barbero'),
            )
          else ...[
            TextField(
              controller: search,
              decoration: const InputDecoration(
                labelText: 'Buscar barbero por nombre',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) {
                debounce?.cancel();
                // Invalidate the current request immediately, before debounce fires.
                requestId++;
                setState(() => loading = true);
                debounce = Timer(const Duration(milliseconds: 300), load);
              },
            ),
            TextButton(
              onPressed: () {
                debounce?.cancel();
                setState(() {
                  searching = false;
                  search.clear();
                });
                load();
              },
              child: const Text('Ver mis barberos'),
            ),
          ],
          const SizedBox(height: 12),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (error != null) ...[
            Text(error!),
            TextButton(onPressed: load, child: const Text('Reintentar')),
          ] else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                searching
                    ? 'No encontramos barberos con ese nombre.'
                    : 'Todavía no tienes preferencias guardadas. Añade un barbero para configurar tu corte y su recordatorio.',
              ),
            )
          else ...[
            if (searching && items.length == 50)
              const Text(
                'Mostramos los primeros 50 resultados. Escribe un nombre para afinar la búsqueda.',
              ),
            ...items.map((barber) {
              final preference = barber['preference'] as Map<String, dynamic>?;
              final days = preference?['intervalDays'];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const Icon(Icons.content_cut_rounded),
                  title: Text(barber['name'] as String),
                  subtitle: Text(
                    preference == null
                        ? 'Configurar mi corte con este barbero'
                        : days == null
                        ? 'Preferencias guardadas · Sin recordatorio'
                        : 'Preferencias guardadas · Cada $days días',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => edit(barber),
                ),
              );
            }),
          ],
        ],
      ),
    ),
  );
}
