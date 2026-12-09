import 'package:app_admin_staff/app/operational_fullscreen.dart';
import 'package:app_admin_staff/core/api/api_client.dart';
import 'package:app_admin_staff/core/api/api_error.dart';
import 'package:app_admin_staff/core/auth/session_controller.dart';
import 'package:app_admin_staff/core/auth/session_models.dart';
import 'package:app_admin_staff/core/auth/token_store.dart';
import 'package:app_admin_staff/core/offline/sync_queue.dart';
import 'package:app_admin_staff/features/establishments/data/establishment_repository.dart';
import 'package:app_admin_staff/features/kitchen/data/kds_models.dart';
import 'package:app_admin_staff/features/kitchen/data/kds_repository.dart';
import 'package:app_admin_staff/features/orders/data/orders_repository.dart';
import 'package:app_admin_staff/features/orders/presentation/orders_board_page.dart';
import 'package:app_admin_staff/features/payments/data/payments_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  testWidgets('service detail does not expose KDS prepared action', (
    tester,
  ) async {
    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(
        detail: _detail(
          stationSummary: const [
            OrderStationSummary(
              station: 'kitchen',
              totalItems: 2,
              readyItems: 2,
              allReady: true,
            ),
          ],
        ),
      ),
      orders: [_summary()],
    );

    await tester.tap(find.text('Commande #1'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Commande preparee'), findsNothing);
    expect(find.text('Preparation terminee'), findsOneWidget);
    expect(find.text('Imprimer'), findsNothing);
    expect(find.byTooltip('Imprimer'), findsOneWidget);
  });

  testWidgets('network failure queues service status action offline', (
    tester,
  ) async {
    final repository = _FakeOrdersRepository(
      updateError: const NetworkException(message: 'offline'),
    );

    await _pumpService(
      tester,
      repository: repository,
      orders: [_summary(orderType: 'delivery')],
      overrides: [syncQueueProvider.overrideWith(_TestSyncQueue.new)],
    );

    await tester.tap(find.text('DEPART LIVRAISON'));
    await tester.pump();
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(OrdersBoardPage)),
      listen: false,
    );
    final queued = container.read(syncQueueProvider);

    expect(repository.statusUpdates, isEmpty);
    expect(queued, hasLength(1));
    expect(queued.single.feature, 'orders');
    expect(queued.single.payload['status'], 'out_for_delivery');
    expect(find.text('Action mise en file offline'), findsOneWidget);
  });

  group('livraison avec empreinte bancaire', () {
    testWidgets('livrer ouvre le reglement avant tout changement de statut', (
      tester,
    ) async {
      final repository = _FakeOrdersRepository();
      await _pumpService(
        tester,
        repository: repository,
        orders: [
          _summary(
            orderType: 'delivery',
            status: 'out_for_delivery',
            paymentStatus: 'guaranteed',
          ),
        ],
      );

      await tester.tap(find.text('MARQUER LIVREE'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Regler l'), findsOneWidget);
      expect(repository.statusUpdates, isEmpty);

      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(repository.statusUpdates, isEmpty);
    });

    testWidgets('apres reglement de la garantie la commande passe livree', (
      tester,
    ) async {
      final repository = _FakeOrdersRepository();
      final payments = _MockPaymentsRepository();
      when(() => payments.releaseGuarantee(any(), reason: any(named: 'reason')))
          .thenAnswer((_) async {});
      await _pumpService(
        tester,
        repository: repository,
        orders: [
          _summary(
            orderType: 'delivery',
            status: 'out_for_delivery',
            paymentStatus: 'guaranteed',
          ),
        ],
        overrides: [paymentsRepositoryProvider.overrideWithValue(payments)],
      );

      await tester.tap(find.text('MARQUER LIVREE'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Liberer sans debit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmer'));
      await tester.pumpAndSettle();

      verify(() => payments.releaseGuarantee(1, reason: 'released_by_staff'))
          .called(1);
      expect(repository.statusUpdates, ['delivered']);
    });

    testWidgets('une livraison deja payee ne demande aucun reglement', (
      tester,
    ) async {
      final repository = _FakeOrdersRepository();
      await _pumpService(
        tester,
        repository: repository,
        orders: [
          _summary(orderType: 'delivery', status: 'out_for_delivery'),
        ],
      );

      await tester.tap(find.text('MARQUER LIVREE'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Regler l'), findsNothing);
      expect(repository.statusUpdates, ['delivered']);
    });
  });

  testWidgets('service board has no layout exceptions across target widths', (
    tester,
  ) async {
    for (final width in [390.0, 768.0, 1024.0, 1280.0, 1440.0, 1920.0]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;

      await _pumpService(
        tester,
        repository: _FakeOrdersRepository(),
        orders: [
          _summary(id: 1, orderType: 'dine_in'),
          _summary(id: 2, orderType: 'pickup'),
          _summary(id: 3, orderType: 'delivery'),
          _summary(
            id: 4,
            orderType: 'delivery',
            status: 'out_for_delivery',
          ),
        ],
      );

      expect(
        tester.takeException(),
        isNull,
        reason: 'No overflow or layout exception at ${width.toInt()} px.',
      );
    }
  });

  testWidgets('service masque le QR remote sans permission preparation', (
    tester,
  ) async {
    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [_summary()],
    );

    expect(
        find.byKey(const Key('service-remote-pairing-action')), findsNothing);
  });

  testWidgets('service genere un QR remote pour un ecran service', (
    tester,
  ) async {
    final kdsRepository = _FakeKdsRepository()
      ..screens = [
        _kdsScreen(id: 1, name: 'Cuisine principale'),
        _kdsScreen(
          id: 4,
          name: 'Service salle',
          mode: 'service',
          station: 'service',
        ),
      ]
      ..pairingCode = KdsPairingCode(
        screenId: 4,
        code: '618204',
        pairingPayload: 'encrypted-service-payload',
        expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      );

    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [_summary()],
      canPrepare: true,
      overrides: [kdsRepositoryProvider.overrideWithValue(kdsRepository)],
    );

    await tester.tap(find.byKey(const Key('service-remote-pairing-action')));
    await tester.pump(const Duration(milliseconds: 300));

    expect(kdsRepository.generatedScreenId, 4);
    expect(find.byKey(const Key('kds-pairing-qr')), findsOneWidget);
    expect(find.text('618 204'), findsOneWidget);
  });

  testWidgets('service affiche un message si aucun ecran service remote', (
    tester,
  ) async {
    final kdsRepository = _FakeKdsRepository()
      ..screens = [
        _kdsScreen(id: 1, name: 'Cuisine principale'),
        _kdsScreen(
          id: 2,
          name: 'Comptoir terrasse',
          mode: 'counter',
          station: 'counter',
        ),
      ];

    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [_summary()],
      canPrepare: true,
      overrides: [kdsRepositoryProvider.overrideWithValue(kdsRepository)],
    );

    await tester.tap(find.byKey(const Key('service-remote-pairing-action')));
    await tester.pump();

    expect(kdsRepository.generateCalls, 0);
    expect(
      find.text('AUCUN ÉCRAN SERVICE REMOTE DISPONIBLE'),
      findsOneWidget,
    );
  });

  testWidgets('service affiche le scanner remote seulement sur mobile', (
    tester,
  ) async {
    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [_summary()],
      canPrepare: true,
      size: const Size(390, 844),
    );

    expect(find.byKey(const Key('service-remote-scan-action')), findsOneWidget);

    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [_summary()],
      canPrepare: true,
      size: const Size(1024, 768),
    );

    expect(find.byKey(const Key('service-remote-scan-action')), findsNothing);
  });

  testWidgets('service expose un bouton plein ecran reversible', (
    tester,
  ) async {
    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [_summary()],
      canPrepare: true,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(OrdersBoardPage)),
      listen: false,
    );

    expect(find.byKey(const Key('service-fullscreen-action')), findsOneWidget);
    expect(container.read(operationalFullscreenProvider), isFalse);

    await tester.tap(find.byKey(const Key('service-fullscreen-action')));
    await tester.pump();

    expect(container.read(operationalFullscreenProvider), isTrue);
    expect(find.byIcon(Icons.fullscreen_exit_outlined), findsOneWidget);

    await tester.tap(find.byKey(const Key('service-fullscreen-action')));
    await tester.pump();

    expect(container.read(operationalFullscreenProvider), isFalse);
  });

  testWidgets('menu: echec de livraison propose seulement en livraison', (
    tester,
  ) async {
    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [
        _summary(id: 1, orderType: 'delivery', status: 'ready'),
        _summary(id: 2, orderType: 'delivery', status: 'out_for_delivery'),
      ],
    );

    await tester.tap(find.byTooltip('Actions secondaires').first);
    await tester.pumpAndSettle();
    expect(find.text('Echec de livraison'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Actions secondaires').last);
    await tester.pumpAndSettle();
    expect(find.text('Echec de livraison'), findsOneWidget);
  });

  testWidgets('echec de livraison envoie le motif et rafraichit', (
    tester,
  ) async {
    final repository = _FakeOrdersRepository();
    await _pumpService(
      tester,
      repository: repository,
      orders: [_summary(orderType: 'delivery', status: 'out_for_delivery')],
    );

    await tester.tap(find.byTooltip('Actions secondaires'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Echec de livraison'));
    await tester.pumpAndSettle();

    // Sans motif, la confirmation reste desactivee : l'API exige un motif.
    final confirm = find.byKey(const ValueKey('delivery-failure-confirm'));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    await tester.tap(
      find.byKey(const ValueKey('delivery-failure-reason-Client absent')),
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(repository.statusUpdates, ['delivery_failed']);
    expect(repository.statusNotes['delivery_failed'], 'Client absent');
  });

  testWidgets('echec de livraison hors ligne garde le motif en file', (
    tester,
  ) async {
    final repository = _FakeOrdersRepository(
      updateError: const NetworkException(message: 'offline'),
    );
    await _pumpService(
      tester,
      repository: repository,
      orders: [_summary(orderType: 'delivery', status: 'out_for_delivery')],
      overrides: [syncQueueProvider.overrideWith(_TestSyncQueue.new)],
    );

    await tester.tap(find.byTooltip('Actions secondaires'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Echec de livraison'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('delivery-failure-reason-Client injoignable')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('delivery-failure-confirm')));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(OrdersBoardPage)),
      listen: false,
    );
    final queued = container.read(syncQueueProvider).single;
    expect(queued.payload['status'], 'delivery_failed');
    expect(queued.payload['note'], 'Client injoignable');
  });

  testWidgets('la carte livraison affiche les instructions du client', (
    tester,
  ) async {
    await _pumpService(
      tester,
      repository: _FakeOrdersRepository(),
      orders: [
        OrderSummary(
          id: 3,
          orderType: 'delivery',
          status: 'ready',
          paymentStatus: 'paid',
          source: 'customer',
          total: 24,
          deliveryFee: 4,
          deliveryAddress: '1 rue de la Paix',
          deliveryInstructions: '3e etage, code 4521',
          customerName: 'Malik B.',
          establishmentId: 1,
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      ],
    );

    expect(find.text('1 rue de la Paix'), findsOneWidget);
    expect(find.text('3e etage, code 4521'), findsOneWidget);
  });
}

Future<void> _pumpService(
  WidgetTester tester, {
  required _FakeOrdersRepository repository,
  required List<OrderSummary> orders,
  List<Override> overrides = const [],
  bool canPrepare = false,
  Size size = const Size(1024, 768),
}) async {
  addTearDown(tester.view.reset);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionControllerProvider.overrideWith(
          () => _TestSessionController(canPrepare: canPrepare),
        ),
        availableEstablishmentsProvider.overrideWith(
          (ref) async => const [
            Establishment(
              id: 1,
              name: 'KOD MOME',
              timezone: 'Europe/Paris',
              isActive: true,
            ),
          ],
        ),
        activeOrdersProvider.overrideWith((ref) async => orders),
        ordersRepositoryProvider.overrideWith((ref) => repository),
        ...overrides,
      ],
      child: const MaterialApp(home: Scaffold(body: OrdersBoardPage())),
    ),
  );
  await tester.pump();
  await tester.pump();
}

OrderSummary _summary({
  int id = 1,
  String orderType = 'dine_in',
  String status = 'ready',
  String paymentStatus = 'paid',
  DateTime? createdAt,
  String? deliveryInstructions,
}) {
  return OrderSummary(
    id: id,
    deliveryInstructions: deliveryInstructions,
    orderType: orderType,
    status: status,
    paymentStatus: paymentStatus,
    source: 'customer',
    total: 24,
    deliveryFee: orderType == 'delivery' ? 4 : 0,
    tableNumber: orderType == 'dine_in' ? '12' : null,
    customerName: 'Malik B.',
    establishmentId: 1,
    createdAt: createdAt ?? DateTime.now().subtract(const Duration(minutes: 8)),
  );
}

OrderDetail _detail({
  List<OrderStationSummary> stationSummary = const [],
}) {
  final summary = _summary();
  return OrderDetail(
    id: summary.id,
    orderType: summary.orderType,
    status: summary.status,
    paymentStatus: summary.paymentStatus,
    source: summary.source,
    total: summary.total,
    deliveryFee: summary.deliveryFee,
    customerName: summary.customerName,
    establishmentId: summary.establishmentId,
    tableNumber: summary.tableNumber,
    createdAt: summary.createdAt,
    stationSummary: stationSummary,
    statusHistory: [
      OrderStatusHistory(
        status: 'ready',
        authority: 'system',
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
    ],
    items: const [
      OrderItem(
        id: 11,
        productId: 101,
        quantity: 2,
        unitPrice: 12,
        total: 24,
        extras: [],
        preparationStatus: 'ready',
        preparationStation: 'kitchen',
        productName: 'Margherita',
      ),
    ],
  );
}

class _MockPaymentsRepository extends Mock implements PaymentsRepository {}

class _FakeOrdersRepository implements OrdersRepository {
  _FakeOrdersRepository({
    OrderDetail? detail,
    this.updateError,
  }) : detail = detail ?? _detail();

  final OrderDetail detail;
  final Object? updateError;
  final statusUpdates = <String>[];
  final statusNotes = <String, String?>{};

  @override
  Future<List<OrderSummary>> listActiveOrders({int? establishmentId}) async {
    return const [];
  }

  @override
  Future<List<OrderSummary>> listOrders({
    String? status,
    int? establishmentId,
    int page = 1,
    int pageSize = 50,
  }) async {
    return const [];
  }

  @override
  Future<OrderDetail> getOrder(int orderId) async => detail;

  @override
  Future<OrderSummary> updateStatus(
    int orderId,
    String status, {
    String? note,
  }) async {
    final error = updateError;
    if (error != null) {
      throw error;
    }
    statusUpdates.add(status);
    statusNotes[status] = note;
    return _summary(id: orderId, status: status);
  }

  @override
  Future<void> confirmLocalTestPayment(int orderId) async {}

  @override
  Future<OrderItem> updateItemPreparation({
    required int orderId,
    required int itemId,
    required String status,
    String? note,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<OrderDetail> updateStationPreparation({
    required int orderId,
    required String station,
    required String status,
    String? note,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ManualOrderResult> createManualOrder(ManualOrderDraft draft) {
    throw UnimplementedError();
  }

  @override
  Future<String> exportCsv({
    String? status,
    String? paymentStatus,
    String? orderType,
  }) async {
    return 'id,status\n1,ready';
  }
}

class _TestSyncQueue extends SyncQueue {
  @override
  List<QueuedAction> build() => const [];

  @override
  void add({
    required String feature,
    required String label,
    required String endpoint,
    required String method,
    required Map<String, dynamic> payload,
    String? idempotencyKey,
    String? lastError,
  }) {
    state = [
      QueuedAction(
        id: 'queued-${state.length + 1}',
        feature: feature,
        label: label,
        endpoint: endpoint,
        method: method,
        payload: payload,
        createdAt: DateTime(2026, 9, 23, 12),
        tenantSlug: 'pizza',
        userId: 1,
        sessionId: 1,
        idempotencyKey: idempotencyKey,
        lastError: lastError,
      ),
      ...state,
    ];
  }
}

class _TestSessionController extends SessionController {
  _TestSessionController({required this.canPrepare});

  final bool canPrepare;

  @override
  Future<SessionState> build() async {
    return SessionState.authenticated(
      user: StaffUser(
        id: 1,
        email: 'staff@test.local',
        role: 'staff',
        tenantSlug: 'pizza',
        permissions: {
          'orders:read',
          if (canPrepare) 'orders:preparation',
        },
        mustChangePassword: false,
      ),
      tenantSlug: 'pizza',
      sessionId: 1,
    );
  }
}

KdsScreen _kdsScreen({
  required int id,
  required String name,
  String mode = 'kitchen',
  String station = 'kitchen',
  String interactionMode = 'wall',
  int ticketsPerPage = 4,
  bool isActive = true,
  bool remoteEnabled = true,
}) {
  return KdsScreen(
    id: id,
    name: name,
    screenKey: 'screen-$id',
    mode: mode,
    station: station,
    interactionMode: interactionMode,
    ticketsPerPage: ticketsPerPage,
    isActive: isActive,
    remoteEnabled: remoteEnabled,
  );
}

class _FakeKdsRepository extends KdsRepository {
  _FakeKdsRepository() : super(_unusedClient());

  List<KdsScreen> screens = const [];
  KdsPairingCode? pairingCode;
  KdsPairingPayloadResolution? resolveResult;
  int generateCalls = 0;
  int? generatedScreenId;
  final resolvedPayloads = <String>[];

  @override
  Future<List<KdsScreen>> listScreens({bool includeInactive = false}) async {
    if (includeInactive) {
      return screens;
    }
    return [
      for (final screen in screens)
        if (screen.isActive) screen,
    ];
  }

  @override
  Future<KdsPairingCode> generatePairingCode({required int screenId}) async {
    generateCalls += 1;
    generatedScreenId = screenId;
    final code = pairingCode;
    if (code == null) {
      throw StateError('missing pairing code');
    }
    return code;
  }

  @override
  Future<KdsPairingPayloadResolution> resolvePairingPayload({
    required String pairingPayload,
  }) async {
    resolvedPayloads.add(pairingPayload);
    return resolveResult ??
        KdsPairingPayloadResolution(
          screenId: 4,
          code: '618204',
          expiresAt: DateTime.now().add(const Duration(minutes: 5)),
          screen: _kdsScreen(
            id: 4,
            name: 'Service salle',
            mode: 'service',
            station: 'service',
          ),
        );
  }
}

ApiClient _unusedClient() {
  return ApiClient(
    Dio(BaseOptions(baseUrl: 'http://api.test')),
    _MemoryTokenStore(),
  );
}

class _MemoryTokenStore extends TokenStore {
  _MemoryTokenStore() : super(const FlutterSecureStorage());
}
