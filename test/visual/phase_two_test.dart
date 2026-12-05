import 'package:barber_app/core/theme/app_theme.dart';
import 'package:barber_app/core/constants/app_colors.dart';
import 'package:barber_app/data/models/barber_model.dart';
import 'package:barber_app/data/models/service_model.dart';
import 'package:barber_app/domain/entities/barber_entity.dart';
import 'package:barber_app/presentation/widgets/barber/barber_card_widget.dart';
import 'package:barber_app/presentation/widgets/home/home_header.dart';
import 'package:barber_app/presentation/widgets/common/refreshable_list.dart';
import 'package:barber_app/presentation/widgets/booking/service_card_widget.dart';
import 'package:barber_app/presentation/widgets/booking/step_indicator_widget.dart';
import 'package:barber_app/presentation/widgets/barber/barber_detail_header_widget.dart';
import 'package:barber_app/presentation/widgets/barber/barber_services_list_widget.dart';
import 'package:barber_app/presentation/widgets/workplace/workplace_card_widget.dart';
import 'package:barber_app/domain/entities/workplace_entity.dart';
import 'package:barber_app/domain/repositories/barber_repository.dart';
import 'package:barber_app/domain/usecases/barber/get_favorites_usecase.dart';
import 'package:barber_app/domain/usecases/barber/toggle_favorite_usecase.dart';
import 'package:barber_app/presentation/cubit/barber/favorites/favorites_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const barber = BarberEntity(
  id: 'preview',
  name: 'Gabriel Rodríguez',
  rating: 4.8,
  reviews: 32,
  price: 15,
  startingPrice: 12,
  priceCurrencySymbol: r'$',
  location: 'Caracas · La Candelaria',
  specialty: 'Degradados y corte clásico',
  experience: '5',
  distance: '',
);
const service = ServiceModel(
  id: 'cut',
  barberId: 'preview',
  name: 'Corte + barba',
  price: 20,
  description: 'Corte personalizado, perfilado y acabado de barba.',
);

class _UnusedBarberRepository implements BarberRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  test('presentation data survives model serialization and copies', () {
    final parsed = BarberModel.fromJson({
      'id': 'one',
      'name': 'Test',
      'coverImage': '/uploads/cut.jpg',
      'startingPrice': 12.5,
    });
    final copied = BarberModel.fromEntity(parsed);
    expect(copied.coverImage, '/uploads/cut.jpg');
    expect(BarberModel.fromJson(copied.toJson()).startingPrice, 12.5);
  });

  for (final spec in [
    (375.0, 812.0, 1.0, 'home'),
    (320.0, 700.0, 1.6, 'home_accessible'),
  ]) {
    testWidgets('home adapts to ${spec.$1}px at text scale ${spec.$3}', (
      tester,
    ) async {
      tester.view.physicalSize = Size(spec.$1, spec.$2);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var opened = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(spec.$1, spec.$2),
              textScaler: TextScaler.linear(spec.$3),
            ),
            child: Scaffold(
              body: RepaintBoundary(
                key: const Key('preview'),
                child: ColoredBox(
                  color: AppColors.backgroundDark,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        HomeIntro(
                          name: 'Gabriel',
                          searchController: controller,
                          onSearchChanged: (_) {},
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Profesionales',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Spacer(),
                              Icon(
                                Icons.tune_rounded,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: BarberCardWidget(
                            barber: barber,
                            onTap: () {},
                            onBook: () => opened = true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/logo.png'),
          tester.element(find.byType(HomeIntro)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(r'Desde $12.00'), findsOneWidget);
      await expectLater(
        find.byKey(const Key('preview')),
        matchesGoldenFile('../goldens/${spec.$4}.png'),
      );
      await tester.ensureVisible(find.text('Ver horarios'));
      await tester.tap(find.text('Ver horarios'));
      expect(opened, isTrue);
    });
  }

  testWidgets('new profiles show an honest empty rating and selectable service', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: RepaintBoundary(
            key: const Key('booking'),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const StepIndicatorWidget(
                      currentStep: 0,
                      steps: [
                        StepData(icon: Icons.cut, label: 'Servicio'),
                        StepData(icon: Icons.calendar_today, label: 'Fecha'),
                        StepData(icon: Icons.payment, label: 'Pago'),
                        StepData(icon: Icons.check, label: 'Confirmar'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ServiceCardWidget(
                      service: service,
                      isSelected: true,
                      onTap: () => selected = true,
                    ),
                    BarberCardWidget(
                      barber: const BarberEntity(
                        id: 'new',
                        name:
                            'Un nombre especialmente largo para comprobar el espacio',
                        rating: 0,
                        reviews: 0,
                        price: 0,
                        location: '',
                        specialty: 'Barbero profesional',
                        experience: '0',
                        distance: '',
                      ),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Nuevo · Sin reseñas todavía'), findsOneWidget);
    expect(find.text('Seleccionado'), findsOneWidget);
    await expectLater(
      find.byKey(const Key('booking')),
      matchesGoldenFile('../goldens/booking.png'),
    );
    await tester.tap(find.text('Corte + barba'));
    expect(selected, isTrue);
  });
  testWidgets('profile keeps services readable at a large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _UnusedBarberRepository();
    final favorites = FavoritesCubit(
      getFavoritesUseCase: GetFavoritesUseCase(repo),
      toggleFavoriteUseCase: ToggleFavoriteUseCase(repo),
    );
    addTearDown(favorites.close);
    var selected = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: BlocProvider.value(
          value: favorites,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 900),
              textScaler: TextScaler.linear(1.6),
            ),
            child: Scaffold(
              body: RepaintBoundary(
                key: const Key('profile'),
                child: CustomScrollView(
                  slivers: [
                    const BarberDetailHeaderWidget(barber: barber),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: BarberServicesListWidget(
                          services: const [service],
                          currencySymbol: r'$',
                          onServiceSelected: (_) => selected = true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byKey(const Key('profile')),
      matchesGoldenFile('../goldens/profile_accessible.png'),
    );
    await tester.ensureVisible(find.text('Elegir servicio'));
    await tester.tap(find.text('Elegir servicio'));
    expect(selected, isTrue);
  });

  testWidgets('workplace cards handle enlarged text without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 700),
            textScaler: TextScaler.linear(1.6),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: WorkplaceCardWidget(
                  workplace: const WorkplaceEntity(
                    id: 'shop',
                    name: 'Barbería Central de Caracas',
                    address: 'Bulevar de Sabana Grande',
                    city: 'Caracas',
                  ),
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'collapsing home header preserves pagination and switching lists',
    (tester) async {
      final tabs = TabController(length: 2, vsync: tester);
      addTearDown(tabs.dispose);
      var loadedMore = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NestedScrollView(
              headerSliverBuilder: (_, _) => [
                const SliverToBoxAdapter(
                  child: SizedBox(height: 180, child: Text('Header')),
                ),
              ],
              body: TabBarView(
                controller: tabs,
                children: [
                  RefreshableList<int>(
                    items: List.generate(30, (i) => i),
                    onRefresh: () async {},
                    onLoadMore: () => loadedMore++,
                    itemBuilder: (_, item, _) =>
                        SizedBox(height: 100, child: Text('Barbero $item')),
                  ),
                  RefreshableList<int>(
                    items: const [1, 2],
                    onRefresh: () async {},
                    itemBuilder: (_, item, _) =>
                        SizedBox(height: 100, child: Text('Barbería $item')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -3500));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 600));
      expect(loadedMore, greaterThan(0));
      tabs.animateTo(1);
      await tester.pumpAndSettle();
      expect(find.text('Barbería 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
