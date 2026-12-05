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

class _AssistantScreenState extends State<AssistantScreen>
    with WidgetsBindingObserver {
  late Future<Map<String, dynamic>> _assistant = _load();
  String _notice = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() => _assistant = _load());
    }
  }

  Future<Map<String, dynamic>> _load() async {
    final response = await sl<Dio>().get<Map<String, dynamic>>(
      '/api/assistant',
    );
    return response.data ?? {};
  }

  Future<void> _change(String key, bool enabled) async {
    try {
      await sl<Dio>().put(
        '/api/assistant/features/$key',
        data: {'enabled': enabled},
      );
      setState(() {
        _notice = '';
        _assistant = _load();
      });
    } catch (_) {
      setState(() => _notice = 'No se pudo cambiar esta función.');
    }
  }

  Future<void> _connect() async {
    try {
      final response = await sl<Dio>().post<Map<String, dynamic>>(
        '/api/assistant/whatsapp',
        data: {'client': 'app'},
      );
      final url = response.data?['authorizeUrl'] as String?;
      if (url == null) return;
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      setState(
        () => _notice =
            'Activa reservas o recordatorios antes de conectar WhatsApp.',
      );
    }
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
        child: FutureBuilder<Map<String, dynamic>>(
          future: _assistant,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _assistant = _load()),
                  child: const Text('Reintentar consulta'),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGold),
              );
            }
            final channel = Map<String, dynamic>.from(
              snapshot.requireData['channel'] as Map? ?? {},
            );
            final items = (snapshot.requireData['features'] as List? ?? [])
                .map((item) => Map<String, dynamic>.from(item as Map))
                .toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                const Text(
                  'Enciende lo que quieras usar. Si algo no está habilitado, lo pides a soporte.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                if (_notice.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _notice,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
                const SizedBox(height: 16),
                ...items.map((feature) {
                  final key = feature['key'] as String? ?? '';
                  final allowed = feature['allowed'] == true;
                  final paused = feature['reason'] == 'Piloto pausado';
                  final support = feature['support'] as String?;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _titles[key] ??
                                          feature['label'] as String? ??
                                          key,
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
                                  ],
                                ),
                              ),
                              if (allowed)
                                Switch(
                                  value: feature['chosen'] == true,
                                  activeThumbColor: AppColors.primaryGold,
                                  onChanged: (value) => _change(key, value),
                                ),
                            ],
                          ),
                          if (paused)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'En pausa',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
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
                          if (feature['chosen'] == true &&
                              feature['needsChannel'] == true)
                            _WhatsappNotice(
                              connected: channel['connected'] == true,
                              name: channel['name'] as String?,
                              onConnect: _connect,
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

class _WhatsappNotice extends StatelessWidget {
  const _WhatsappNotice({
    required this.connected,
    required this.name,
    required this.onConnect,
  });

  final bool connected;
  final String? name;
  final VoidCallback onConnect;

  @override
  Widget build(BuildContext context) {
    if (connected) {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          children: [
            const Icon(Icons.check_circle, size: 16, color: AppColors.success),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name ?? 'WhatsApp conectado',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            TextButton(onPressed: onConnect, child: const Text('Cambiar')),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: AppColors.warning,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Falta conectar WhatsApp',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Sin el número de atención, esta función todavía no puede responder a tus clientes.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.35,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onConnect,
              child: const Text('Conectar WhatsApp'),
            ),
          ),
        ],
      ),
    );
  }
}
