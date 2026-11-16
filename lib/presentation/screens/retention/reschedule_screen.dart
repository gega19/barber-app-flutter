import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/injection/injection.dart';
import '../../../core/services/analytics_service.dart';
import '../../../data/datasources/remote/retention_remote_datasource.dart';
import '../../../domain/entities/appointment_entity.dart';
import '../../widgets/booking/availability_selection_step.dart';

class RescheduleScreen extends StatefulWidget {
  final AppointmentEntity appointment;
  const RescheduleScreen({super.key, required this.appointment});
  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  final api = RetentionRemoteDataSource(sl<Dio>());
  late DateTime date;
  String? time, error;
  List<String> slots = [];
  bool loading = true, saving = false;
  int requestId = 0;
  String get ymd =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  @override
  void initState() {
    super.initState();
    date = DateTime.parse('${widget.appointment.dateYmd}T00:00:00');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (date.isBefore(today)) date = today;
    load();
  }

  Future<void> load() async {
    final id = ++requestId;
    setState(() {
      loading = true;
      time = null;
      error = null;
      slots = [];
    });
    try {
      final response = await sl<Dio>().get(
        '${api.base}/barber-availability/${widget.appointment.barber!.id}/slots',
        queryParameters: {'date': ymd},
      );
      if (mounted && requestId == id)
        setState(() {
          slots = List<String>.from(response.data['data']['availableSlots']);
          loading = false;
        });
    } catch (e) {
      if (mounted && requestId == id)
        setState(() {
          error = RetentionRemoteDataSource.message(e);
          loading = false;
        });
    }
  }

  Future<void> save() async {
    if (saving || time == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar nuevo horario'),
        content: Text(
          'Tu cita del ${widget.appointment.dateYmd} a las ${widget.appointment.time} cambiará al $ymd a las $time. El barbero deberá confirmar el nuevo horario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reprogramar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await api.reschedule(widget.appointment.id, ymd, time!);
      await sl<AnalyticsService>().trackEvent(
        eventName: 'appointment_rescheduled',
        eventType: 'user_action',
        properties: {'appointmentId': widget.appointment.id},
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      if (e is DioException && e.response?.statusCode == 409) {
        await load();
        if (!mounted) return;
      }
      setState(() => error = RetentionRemoteDataSource.message(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Reprogramar cita')),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton(
            onPressed: time == null || saving || loading ? null : save,
            child: Text(saving ? 'Guardando…' : 'Confirmar nuevo horario'),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.appointment.barber?.name ?? 'Tu barbero',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Tu cita actual: ${widget.appointment.dateYmd} · ${widget.appointment.time}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Se conservan el servicio, los datos de pago y las preferencias. Los horarios corresponden a la zona del barbero.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            IgnorePointer(
              ignoring: saving,
              child: AvailabilitySelectionStep(
                selectedDate: date,
                selectedTime: time,
                availableSlots: slots,
                loadingSlots: loading,
                errorMessage: error,
                onRetry: load,
                onDateSelected: (value) {
                  setState(() => date = value);
                  load();
                },
                onTimeSelected: (value) => setState(() => time = value),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
