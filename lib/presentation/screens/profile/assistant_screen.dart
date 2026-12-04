import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/injection/injection.dart';
import '../../widgets/common/app_card.dart';

const _titles = {
  'bookings': 'Reservas por chat',
  'payments': 'Verificación de pagos',
  'reminders': 'Recordatorios',
  'summaries': 'Resumen mensual',
};

const _descriptions = {
  'bookings': 'Tus clientes consultan horarios y reservan desde el chat.',
  'payments': 'Cuando un cobro se acredita, la cita se actualiza sola.',
  'reminders': 'Avisos para quien reservó y, si lo activas, también para ti.',
  'summaries': 'Cierre del mes con citas atendidas y dinero recibido.',
};

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  late Future<List<dynamic>> _features = _load();

  Future<List<dynamic>> _load() async {
    final response = await sl<Dio>().get<List<dynamic>>('/api/pilot/me');
    return response.data ?? [];
  }

  String _status(Map<String, dynamic> feature) {
    if (feature['allowed'] == true) return 'Habilitada';
    if (feature['reason'] == 'Piloto pausado') return 'Pausada';
    return 'No habilitada';
  }

  Future<void> _requestAccess(String support) async {
    final uri = Uri.parse(support);
    final opened = await launchUrl(uri);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Correo de soporte: ${uri.path}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: AppColors.backgroundCard,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Asistente',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A1A), Color(0xFF0F0F0F)],
          ),
        ),
        child: FutureBuilder<List<dynamic>>(
          future: _features,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _features = _load()),
                  child: const Text('Reintentar consulta'),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGold),
              );
            }
            final items = snapshot.requireData;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                const Text(
                  'Estas funciones atienden a tus clientes. Si una aparece como no habilitada, todavía no está activa en tu cuenta: puedes pedir que soporte la active.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ...items.map((raw) {
                  final feature = Map<String, dynamic>.from(raw as Map);
                  final allowed = feature['allowed'] == true;
                  final support = feature['support'] as String?;
                  final key = feature['key'] as String? ?? '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _titles[key] ?? feature['label'] as String? ?? key,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _descriptions[key] ?? '',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              if (allowed) ...[
                                const Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: AppColors.primaryGold,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                _status(feature),
                                style: TextStyle(
                                  color: allowed
                                      ? AppColors.primaryGold
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          if (support != null)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () => _requestAccess(support),
                                icon: const Icon(Icons.mail_outline, size: 16),
                                label: const Text('Solicitar acceso'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
