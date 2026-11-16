import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/injection/injection.dart';
import '../../../data/datasources/remote/retention_remote_datasource.dart';
import '../../widgets/common/app_card.dart';

class DailyAgendaScreen extends StatefulWidget {
  final String barberId;
  const DailyAgendaScreen({super.key, required this.barberId});
  @override
  State<DailyAgendaScreen> createState() => _DailyAgendaScreenState();
}

class _DailyAgendaScreenState extends State<DailyAgendaScreen> {
  final api = RetentionRemoteDataSource(sl<Dio>());
  Map<String, dynamic>? data;
  String? date, error;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await api.agenda(widget.barberId, date: date);
      if (mounted)
        setState(() {
          data = result;
          date = result['date'] as String;
          loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          error = RetentionRemoteDataSource.message(e);
          loading = false;
        });
    }
  }

  Future<void> changeDate() async {
    final initial = DateTime.parse(
      '${date ?? DateTime.now().toIso8601String().split('T').first}T00:00:00',
    );
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected == null || !mounted) return;
    setState(
      () => date =
          '${selected.year}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}',
    );
    load();
  }

  @override
  Widget build(BuildContext context) {
    final appointments = (data?['appointments'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    final nextId = data?['nextAppointmentId'];
    final next = appointments.where((item) => item['id'] == nextId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi agenda'),
        actions: [
          IconButton(
            tooltip: 'Configurar horarios',
            onPressed: () async {
              await context.push('/barber-availability');
              if (mounted) load();
            },
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: 'Cambiar fecha',
            onPressed: loading ? null : changeDate,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error!),
                    TextButton(
                      onPressed: load,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    date == data?['today'] ? 'Hoy · $date' : date ?? '',
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Horarios de tu barbería · ${data?['timezone']}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (next != null)
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PRÓXIMO CLIENTE',
                            style: TextStyle(
                              color: AppColors.primaryGold,
                              fontSize: 11,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${next['time']} · ${next['clientName']}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(next['serviceName'] as String),
                          TextButton(
                            onPressed: () async {
                              await context.push('/appointment/${next['id']}');
                              if (mounted) load();
                            },
                            child: const Text('Ver cita y gestionar'),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    '${appointments.where((item) => item['status'] != 'CANCELLED').length} citas · ${(data?['slots'] as List? ?? []).length} horarios libres',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  if (appointments.isEmpty)
                    const AppCard(
                      child: Text(
                        'Tu agenda está libre para este día. Comparte tu enlace de reservas para recibir citas.',
                      ),
                    ),
                  ...appointments.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        onTap: () async {
                          await context.push('/appointment/${item['id']}');
                          if (mounted) load();
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item['time']} · ${item['clientName']}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${item['serviceName']} · ${{'PENDING': 'Pendiente', 'CONFIRMED': 'Confirmada', 'COMPLETED': 'Completada', 'CANCELLED': 'Cancelada'}[item['status']] ?? item['status']}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            if ((item['notes'] as String?)?.isNotEmpty ==
                                true) ...[
                              const SizedBox(height: 8),
                              Text(
                                item['notes'] as String,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Horarios disponibles',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (data?['slots'] as List? ?? [])
                        .map((slot) => Chip(label: Text(slot as String)))
                        .toList(),
                  ),
                ],
              ),
            ),
    );
  }
}
