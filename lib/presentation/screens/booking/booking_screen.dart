import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../data/datasources/remote/retention_remote_datasource.dart';
import '../../../core/constants/app_constants.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/injection/injection.dart';
import '../../../core/utils/booking_utils.dart';
import '../../../domain/entities/barber_entity.dart';
import '../../../data/models/service_model.dart';
import '../../../data/models/promotion_model.dart';
import '../../../data/datasources/remote/service_remote_datasource.dart';
import '../../../data/datasources/remote/barber_availability_remote_datasource.dart';
import '../../../data/datasources/remote/promotion_remote_datasource.dart';
import '../../cubit/payment_method/payment_method_cubit.dart';
import '../../cubit/barber/barber_cubit.dart';
import '../../cubit/appointment/appointment_cubit.dart';
import '../../widgets/booking/booking_header_widget.dart';
import '../../widgets/booking/booking_footer_widget.dart';
import '../../widgets/booking/service_selection_step.dart';
import '../../widgets/booking/availability_selection_step.dart';
import '../../widgets/booking/payment_selection_step.dart';
import '../../widgets/booking/summary_step.dart';
import '../../widgets/booking/step_indicator_widget.dart';

bool isSameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

class BookingScreen extends StatefulWidget {
  final String barberId;
  final BarberEntity? barber;
  final String? initialServiceId;

  const BookingScreen({
    super.key,
    required this.barberId,
    this.barber,
    this.initialServiceId,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  String? _selectedPayment;
  String? _selectedService;
  final _notesController = TextEditingController();
  String? _referenceImage;
  String? _preferencesError;
  bool _preferencesEdited = false;
  String? _paymentProof; // URL del comprobante de pago
  int _currentStep =
      0; // 0 = service, 1 = availability, 2 = payment, 3 = summary
  List<ServiceModel> _services = [];
  bool _loadingServices = true;
  List<String> _availableSlots = [];
  bool _loadingSlots = false;
  int _slotsRequestId = 0;
  String? _slotsError;
  List<PromotionModel> _promotions = [];
  BarberEntity? _selectedBarber;
  bool _isLoadingBarber = true;
  String? _errorMessage;

  final BarberAvailabilityRemoteDataSource _availabilityDataSource =
      sl<BarberAvailabilityRemoteDataSource>();
  final PromotionRemoteDataSource _promotionDataSource =
      sl<PromotionRemoteDataSource>();

  // Cache para cálculos de precios
  Map<String, double>? _priceBreakdownCache;
  String? _lastCacheKey;

  @override
  void initState() {
    super.initState();
    _initBarber();
    context.read<PaymentMethodCubit>().loadPaymentMethods(
      barberId: widget.barberId,
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    try {
      final data = await RetentionRemoteDataSource(
        sl<Dio>(),
      ).preferences(widget.barberId);
      if (!mounted || _preferencesEdited) return;
      setState(() {
        _notesController.text = data['notes'] as String? ?? '';
        _referenceImage = data['referenceImageUrl'] as String?;
        _preferencesError = null;
      });
    } catch (_) {
      if (mounted)
        setState(
          () => _preferencesError =
              'No pudimos cargar tus preferencias. Puedes escribir notas para esta visita.',
        );
    }
  }

  Future<void> _initBarber() async {
    if (widget.barber != null) {
      setState(() {
        _selectedBarber = widget.barber;
        _isLoadingBarber = false;
      });
      _loadDependencies();
    } else {
      await _fetchBarber();
    }
  }

  Future<void> _fetchBarber() async {
    try {
      final barberCubit = context.read<BarberCubit>();
      // Accessing Cubit to fetch by ID.
      // Note: Assuming BarberCubit has a method to fetch by ID returning Future<BarberEntity?>
      // If not, we might need to use the repository directly or add the method.
      // Based on previous context, `fetchBarberById` exists.

      final barber = await barberCubit.fetchBarberById(widget.barberId);

      if (mounted) {
        if (barber != null) {
          setState(() {
            _selectedBarber = barber;
            _isLoadingBarber = false;
          });
          _loadDependencies();
        } else {
          setState(() {
            _isLoadingBarber = false;
            _errorMessage = 'Barbero no encontrado';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingBarber = false;
          _errorMessage = 'Error al cargar barbero';
        });
      }
    }
  }

  void _loadDependencies() {
    if (_selectedBarber == null) return;
    _loadServices();
    _loadPromotions();
    _loadAvailableSlots();
    _loadPreferences();
  }

  Future<void> _loadPromotions() async {
    try {
      final promotions = await _promotionDataSource.getPromotionsByBarber(
        _selectedBarber!.id,
      );
      if (mounted) {
        setState(() {
          _promotions = promotions;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _promotions = [];
        });
      }
    }
  }

  Future<void> _loadAvailableSlots() async {
    final requestId = ++_slotsRequestId;
    setState(() {
      _loadingSlots = true;
      _selectedTime = null;
      _availableSlots = [];
      _slotsError = null;
    });

    try {
      final dateStr = _selectedDate.toIso8601String().split(
        'T',
      )[0]; // Format: YYYY-MM-DD
      final slots = await _availabilityDataSource.getAvailableSlots(
        _selectedBarber!.id,
        dateStr,
      );

      if (mounted && requestId == _slotsRequestId) {
        setState(() {
          _availableSlots = slots;
          _loadingSlots = false;
        });
      }
    } catch (e) {
      if (mounted && requestId == _slotsRequestId) {
        setState(() {
          _availableSlots = [];
          _loadingSlots = false;
          _slotsError = 'No pudimos cargar los horarios. Revisa tu conexión.';
        });
      }
    }
  }

  Future<void> _loadServices() async {
    setState(() {
      _loadingServices = true;
    });

    try {
      final services = await sl<ServiceRemoteDataSource>().getBarberServices(
        _selectedBarber!.id,
      );
      if (!mounted) return;
      setState(() {
        _services = services;
        _loadingServices = false;
        if (widget.initialServiceId != null &&
            services.any((service) => service.id == widget.initialServiceId)) {
          _selectedService = widget.initialServiceId;
          _currentStep = 1;
        }
      });
      if (widget.initialServiceId != null &&
          !services.any((service) => service.id == widget.initialServiceId) &&
          mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'El servicio anterior ya no está disponible. Elige uno de los servicios actuales.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingServices = false;
      });
    }
  }

  Future<void> _handleNext() async {
    if (_currentStep == 0) {
      if (_selectedService == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona un servicio'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona una hora'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      if (_selectedPayment == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona un método de pago'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      // Instrucciones del barbero se muestran en el paso de pago (solo lectura).
      // La pantalla de detalle/comprobante se activará cuando el barbero configure datos estructurados.
      setState(() => _currentStep = 3);
    } else {
      // Confirm booking
      _confirmBooking();
    }
  }

  Future<void> _confirmBooking() async {
    if (context.read<AppointmentCubit>().state is AppointmentCreating) return;
    if (_selectedTime == null || _selectedPayment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final appointmentCubit = context.read<AppointmentCubit>();

    final success = await appointmentCubit.createAppointment(
      barberId: _selectedBarber!.id,
      serviceId: _selectedService,
      date: _selectedDate,
      time: _selectedTime!,
      paymentMethod: _selectedPayment!,
      paymentProof: _paymentProof,
      notes: _notesController.text.trim(),
      referenceImageUrl: _referenceImage,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Reserva creada con ${_selectedBarber!.name}. Pendiente de confirmación.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    } else {
      final state = appointmentCubit.state;
      if (state is AppointmentError) {
        if (state.message.contains('no está disponible') ||
            state.message.contains('ya está reservado')) {
          setState(() => _currentStep = 1);
          _loadAvailableSlots();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  PromotionModel? get _activePromotion {
    return BookingUtils.findActivePromotion(_promotions);
  }

  ServiceModel? get _selectedServiceModel {
    if (_selectedService == null) return null;
    try {
      return _services.firstWhere((s) => s.id == _selectedService);
    } catch (e) {
      return null;
    }
  }

  Map<String, double> get _priceBreakdown {
    // Crear una clave única para el cache basada en los parámetros relevantes
    final cacheKey =
        '${_selectedService}_${_activePromotion?.id ?? 'none'}_${_selectedBarber!.price}';

    // Si la clave cambió, limpiar el cache
    if (_lastCacheKey != cacheKey) {
      _priceBreakdownCache = null;
      _lastCacheKey = cacheKey;
    }

    // Si hay cache, retornarlo
    if (_priceBreakdownCache != null) {
      return _priceBreakdownCache!;
    }

    // Calcular y cachear
    final breakdown = BookingUtils.calculatePriceBreakdown(
      service: _selectedServiceModel,
      barberPrice: _selectedBarber!.price,
      promotion: _activePromotion,
    );

    _priceBreakdownCache = breakdown;
    return breakdown;
  }

  double get _basePrice => _priceBreakdown['basePrice']!;
  double get _discountAmount => _priceBreakdown['discountAmount']!;
  double get _totalPrice => _priceBreakdown['totalPrice']!;

  @override
  Widget build(BuildContext context) {
    if (_isLoadingBarber) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primaryGold),
        ),
      );
    }

    if (_selectedBarber == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.backgroundDark,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                _errorMessage ?? 'Error desconocido',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0F0F), Color(0xFF1A1A1A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              RepaintBoundary(
                child: BookingHeaderWidget(barber: _selectedBarber!),
              ),
              // Step Indicator
              RepaintBoundary(
                child: StepIndicatorWidget(
                  currentStep: _currentStep,
                  steps: const [
                    StepData(icon: Icons.cut, label: 'Servicio'),
                    StepData(icon: Icons.calendar_today, label: 'Fecha'),
                    StepData(icon: Icons.payment, label: 'Pago'),
                    StepData(icon: Icons.check_circle, label: 'Confirmar'),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_currentStep == 0)
                        RepaintBoundary(
                              child: ServiceSelectionStep(
                                services: _services,
                                loadingServices: _loadingServices,
                                selectedServiceId: _selectedService,
                                activePromotion: _activePromotion,
                                currencySymbol:
                                    _selectedBarber?.priceCurrencySymbol,
                                onServiceSelected: (serviceId) {
                                  setState(() {
                                    _selectedService = serviceId;
                                    // Limpiar cache cuando cambia el servicio
                                    _priceBreakdownCache = null;
                                    _lastCacheKey = null;
                                  });
                                },
                              ),
                            )
                            .animate(key: ValueKey('step_0'))
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: 0.1, end: 0, duration: 300.ms),
                      if (_currentStep == 1)
                        RepaintBoundary(
                              child: AvailabilitySelectionStep(
                                selectedDate: _selectedDate,
                                selectedTime: _selectedTime,
                                availableSlots: _availableSlots,
                                loadingSlots: _loadingSlots,
                                errorMessage: _slotsError,
                                onRetry: _loadAvailableSlots,
                                onDateSelected: (date) {
                                  setState(() {
                                    _selectedDate = date;
                                    _selectedTime = null;
                                    // Limpiar cache de precios cuando cambia la fecha
                                    _priceBreakdownCache = null;
                                    _lastCacheKey = null;
                                  });
                                  _loadAvailableSlots();
                                },
                                onTimeSelected: (time) {
                                  setState(() => _selectedTime = time);
                                },
                              ),
                            )
                            .animate(key: ValueKey('step_1'))
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: 0.1, end: 0, duration: 300.ms),
                      if (_currentStep == 2)
                        RepaintBoundary(
                              child: PaymentSelectionStep(
                                selectedPaymentId: _selectedPayment,
                                onPaymentSelected: (paymentId) {
                                  setState(() => _selectedPayment = paymentId);
                                },
                              ),
                            )
                            .animate(key: ValueKey('step_2'))
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: 0.1, end: 0, duration: 300.ms),
                      if (_currentStep == 3) ...[
                        const Text(
                          'Detalles de tu corte',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_preferencesError != null)
                          Text(
                            _preferencesError!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        TextField(
                          controller: _notesController,
                          maxLength: 1000,
                          minLines: 2,
                          maxLines: 5,
                          onChanged: (_) => _preferencesEdited = true,
                          decoration: const InputDecoration(
                            labelText: 'Notas para esta visita',
                            hintText:
                                'Largo, laterales, acabado u otros detalles',
                          ),
                        ),
                        if (_referenceImage != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              AppConstants.buildImageUrl(_referenceImage),
                              height: 140,
                              width: double.infinity,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) =>
                                  const Text('Imagen de referencia guardada'),
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _referenceImage = null;
                              _preferencesEdited = true;
                            }),
                            child: const Text(
                              'No usar esta referencia en la visita',
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                      ],
                      if (_currentStep == 3)
                        RepaintBoundary(
                              child: SummaryStep(
                                selectedService: _selectedServiceModel!,
                                selectedDate: _selectedDate,
                                selectedTime: _selectedTime!,
                                selectedPaymentId: _selectedPayment,
                                activePromotion: _activePromotion,
                                basePrice: _basePrice,
                                discountAmount: _discountAmount,
                                totalPrice: _totalPrice,
                                currencySymbol:
                                    _selectedBarber?.priceCurrencySymbol,
                              ),
                            )
                            .animate(key: ValueKey('step_3'))
                            .fadeIn(duration: 300.ms)
                            .slideX(begin: 0.1, end: 0, duration: 300.ms),
                    ],
                  ),
                ),
              ),
              // Footer
              RepaintBoundary(
                child: BookingFooterWidget(
                  currentStep: _currentStep,
                  serviceName: _selectedServiceModel?.name,
                  totalPrice: _selectedServiceModel == null
                      ? null
                      : _totalPrice,
                  currencySymbol: _selectedBarber?.priceCurrencySymbol,
                  onBack: _currentStep > 0
                      ? () => setState(() => _currentStep--)
                      : null,
                  onNext: _handleNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Métodos _build* eliminados - ahora se usan widgets extraídos
}
