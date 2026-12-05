import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/injection/injection.dart';
import '../../../core/services/analytics_service.dart';
import '../../../data/datasources/remote/retention_remote_datasource.dart';
import '../../cubit/appointment/appointment_cubit.dart';
import '../common/app_card.dart';

class RetentionHomeCard extends StatefulWidget {
  const RetentionHomeCard({super.key});
  @override
  State<RetentionHomeCard> createState() => _RetentionHomeCardState();
}

class _RetentionHomeCardState extends State<RetentionHomeCard>
    with WidgetsBindingObserver {
  StreamSubscription<void>? changes;
  Map<String, dynamic>? data;
  int requestId = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    changes = RetentionRemoteDataSource.changes.listen((_) => load());
    load();
  }

  @override
  void dispose() {
    changes?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) load();
  }

  Future<void> load() async {
    final id = ++requestId;
    try {
      final result = await RetentionRemoteDataSource(sl<Dio>()).home();
      if (mounted && id == requestId) setState(() => data = result);
    } catch (_) {
      /* Discovery remains usable when suggestions are unavailable. */
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<AppointmentCubit, AppointmentState>(
    listener: (_, state) {
      if (state is AppointmentLoaded) load();
    },
    child: Builder(
      builder: (context) {
        final last = data?['lastAppointment'] as Map<String, dynamic>?;
        final reminders = data?['reminders'] as List? ?? [];
        if (last == null && reminders.isEmpty) return const SizedBox.shrink();
        final due = reminders.isEmpty
            ? null
            : reminders.first as Map<String, dynamic>;
        final barberId = due?['barberId'] ?? last?['barberId'];
        final name =
            due?['barberName'] ?? last?['barber']?['name'] ?? 'tu barbero';
        final String? serviceId = last != null && last['barberId'] == barberId
            ? (last['serviceId'] as String?)
            : null;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  due == null
                      ? 'Tu barbero, una vez más.'
                      : '¿Listo para tu próximo corte?',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  due == null
                      ? 'Vuelve a reservar con $name. Elige un nuevo horario y revisa el precio actual.'
                      : 'Llegó la frecuencia que elegiste para volver con $name.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () {
                    sl<AnalyticsService>().trackEvent(
                      eventName: 'rebooking_started',
                      eventType: 'user_action',
                      properties: {'barberId': barberId},
                    );
                    context.push(
                      '/booking/$barberId${serviceId == null ? '' : '?serviceId=${Uri.encodeComponent(serviceId)}'}',
                    );
                  },
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: const Text('Reservar otra vez'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
