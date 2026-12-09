class ApiEndpoints {
  static const authLogin = '/auth/login';
  static const authRefresh = '/auth/refresh';
  static const authLogout = '/auth/logout';
  static const authMe = '/auth/me';
  static const authChangePassword = '/auth/change-password';
  static const authSessions = '/auth/sessions';
  static String authSession(int sessionId) => '/auth/sessions/$sessionId';

  static const orders = '/orders';
  static const manualOrder = '/orders/manual';
  static const ordersExportCsv = '/orders/export/csv';
  static String orderDetail(int orderId) => '/orders/$orderId';
  static String orderStatus(int orderId) => '/orders/$orderId/status';
  static String orderCancel(int orderId) => '/orders/$orderId/cancel';
  static String orderReceipt(int orderId) => '/orders/$orderId/receipt';
  static String orderItemPreparation(int orderId, int itemId) {
    return '/orders/$orderId/items/$itemId/preparation';
  }

  static String orderStationPreparation(int orderId, String station) {
    return '/orders/$orderId/stations/${Uri.encodeComponent(station)}/preparation';
  }

  static const kdsScreens = '/kds/screens';
  static String kdsScreen(int screenId) => '/kds/screens/$screenId';
  static const kdsPair = '/kds/pair';
  static const kdsPairingPayloadResolve = '/kds/pairing-payload/resolve';
  static const kdsRemoteSession = '/kds/remote/session';
  static const kdsRemoteSessionRevoke = '/kds/remote/session/revoke';
  static String kdsScreenPairingCode(int screenId) {
    return '/kds/screens/$screenId/pairing-code';
  }

  static String kdsScreenRevokeSessions(int screenId) {
    return '/kds/screens/$screenId/revoke-sessions';
  }

  static const catalogProducts = '/catalog/products';
  static const catalogAdminMenus = '/catalog/admin/menus';
  static String catalogAdminMenu(int menuId) => '/catalog/admin/menus/$menuId';
  static String catalogAdminMenuGroups(int menuId) =>
      '/catalog/admin/menus/$menuId/groups';
  static String catalogAdminMenuGroup(int menuId, int groupId) =>
      '/catalog/admin/menus/$menuId/groups/$groupId';
  static String catalogAdminMenuGroupItems(int menuId, int groupId) =>
      '/catalog/admin/menus/$menuId/groups/$groupId/items';
  static String catalogAdminMenuGroupItem(
    int menuId,
    int groupId,
    int itemId,
  ) =>
      '/catalog/admin/menus/$menuId/groups/$groupId/items/$itemId';
  static const catalogCategories = '/catalog/categories';
  static const catalogExtras = '/catalog/extras';
  static const catalogExportCsv = '/catalog/exports/csv';
  static const catalogImportDryRun = '/catalog/imports/csv/dry-run';
  static const catalogCompleteness = '/catalog/admin/completeness';
  static String catalogProduct(int productId) => '/catalog/products/$productId';
  static String catalogProductVariants(int productId) {
    return '/catalog/products/$productId/variants';
  }

  static String catalogProductVariant(int productId, int variantId) {
    return '/catalog/products/$productId/variants/$variantId';
  }

  static String catalogProductExtras(int productId) {
    return '/catalog/products/$productId/extras';
  }

  static String catalogProductExtra(int productId, int extraId) {
    return '/catalog/products/$productId/extras/$extraId';
  }

  static String catalogProductRecommendations(int productId) {
    return '/catalog/products/$productId/recommendations';
  }

  static String catalogProductRecommendation(
    int productId,
    int recommendationId,
  ) {
    return '/catalog/products/$productId/recommendations/$recommendationId';
  }

  static String catalogEntityImages(String entityType, int entityId) {
    return '/catalog/$entityType/$entityId/images';
  }

  static String catalogEntityImagesReorder(String entityType, int entityId) {
    return '/catalog/$entityType/$entityId/images/reorder';
  }

  static String catalogImage(int imageId) => '/catalog/images/$imageId';
  static String catalogImagePrimary(int imageId) {
    return '/catalog/images/$imageId/primary';
  }

  static const catalogAllergens = '/catalog/allergens';
  static const catalogDietaryTags = '/catalog/dietary-tags';
  static String catalogProductAllergens(int productId) {
    return '/catalog/products/$productId/allergens';
  }

  static String catalogProductAllergen(int productId, int allergenId) {
    return '/catalog/products/$productId/allergens/$allergenId';
  }

  static String catalogProductAllergensRecompute(int productId) {
    return '/catalog/products/$productId/allergens/recompute';
  }

  static String catalogProductDietaryTags(int productId) {
    return '/catalog/products/$productId/dietary-tags';
  }

  static String catalogExtra(int extraId) => '/catalog/extras/$extraId';

  static String catalogPriceAudit(String entityType, int entityId) {
    return '/catalog/price-audit/$entityType/$entityId';
  }

  static String catalogImportConfirm(String token) {
    return '/catalog/imports/csv/$token/confirm';
  }

  static String productAvailabilityOverride(int productId) {
    return '/catalog/products/$productId/availability-override';
  }

  static String productAvailabilityHistory(int productId) {
    return '/catalog/products/$productId/availability-history';
  }

  static const stockIngredients = '/stock/ingredients';
  static const stockSupply = '/stock/supply';
  static const stockAdjustmentRequests = '/stock/adjustment-requests';
  static const stockAlerts = '/stock/alerts';
  static const stockDlcOverview = '/stock/dlc/overview';
  static const stockMovements = '/stock/movements';
  static const stockRecipeProduct = '/stock/recipes';
  static const stockRecipeVariant = '/stock/recipes/variant';
  static const stockRecipeExtra = '/stock/recipes/extra';
  static const stockRecipesMissing = '/stock/recipes/missing';
  static String stockProductRecipe(int productId) {
    return '/stock/recipes/products/$productId';
  }

  static String stockVariantRecipe(int variantId) {
    return '/stock/recipes/variants/$variantId';
  }

  static String stockExtraRecipe(int extraId) {
    return '/stock/recipes/extras/$extraId';
  }

  static String stockRecipeLine(String recipeType, int recipeLineId) {
    return '/stock/recipes/$recipeType/$recipeLineId';
  }

  static String stockIngredientBatches(int ingredientId) {
    return '/stock/ingredients/$ingredientId/batches';
  }

  static String stockBatchOpen(int batchId) => '/stock/batches/$batchId/open';
  static String stockBatchStartUse(int batchId) {
    return '/stock/batches/$batchId/start-use';
  }

  static String stockBatchDiscard(int batchId) {
    return '/stock/batches/$batchId/discard';
  }

  static String stockAdjustmentApprove(int requestId) {
    return '/stock/adjustment-requests/$requestId/approve';
  }

  static String stockAdjustmentReject(int requestId) {
    return '/stock/adjustment-requests/$requestId/reject';
  }

  static const payments = '/payments';
  static const paymentSummary = '/payments/summary';
  static const paymentsExportCsv = '/payments/export/csv';
  static const connectOnboarding = '/payments/connect/onboarding';
  static const connectStatus = '/payments/connect/status';
  static const connectDashboard = '/payments/connect/dashboard';
  static const terminalConnectionToken = '/payments/terminal/connection-token';
  static const terminalIntent = '/payments/terminal/intent';
  static const terminalReaders = '/payments/terminal/readers';
  static const localTestPaymentConfirm = '/payments/local-test/confirm';
  static String paymentDetail(int orderId) => '/payments/$orderId';
  static String paymentRefund(int orderId) => '/payments/$orderId/refund';
  static String guaranteeRelease(int orderId) =>
      '/payments/$orderId/guarantee/release';
  static String guaranteeCapture(int orderId) =>
      '/payments/$orderId/guarantee/capture';
  static String guaranteeCashCollected(int orderId) =>
      '/payments/$orderId/guarantee/cash-collected';
  static String paymentLink(int orderId) => '/payments/$orderId/link';
  static String terminalReaderProcess(String readerId) {
    return '/payments/terminal/readers/$readerId/process';
  }

  static String terminalReaderCancel(String readerId) {
    return '/payments/terminal/readers/$readerId/cancel';
  }

  static const tenantStatus = '/tenant/status';
  static const tenantBranding = '/tenant/branding';
  static const tenantConfig = '/tenant/config';
  static const tenantHours = '/tenant/hours';
  static const tenantClosures = '/tenant/closures';
  static const tenantAudit = '/tenant/audit';
  static const tenantPrintConfig = '/tenant/print-config';
  static const tenantToggleClosure = '/tenant/toggle-closure';
  static const tenantEstablishments = '/tenant/establishments';
  static String tenantHoursDay(int day) => '/tenant/hours/$day';
  static String tenantClosure(int closureId) => '/tenant/closures/$closureId';

  static const deliveryZones = '/delivery/zones';
  static const deliveryZonesManage = '/delivery/zones/manage';
  static const deliveryZonePreview = '/delivery/zones/preview';
  static const deliveryCheck = '/delivery/check';
  static const deliveryGeocode = '/delivery/geocode';
  static const deliveryReverseGeocode = '/delivery/reverse-geocode';
  static const deliverySettings = '/delivery/settings';
  static const deliveryDrivers = '/delivery/drivers';
  static String deliveryDriver(int id) => '/delivery/drivers/$id';
  static const dispatchBoard = '/delivery/dispatch/board';
  static const dispatchAssign = '/delivery/dispatch/assign';
  static const dispatchUnassign = '/delivery/dispatch/unassign';
  static const driverDeliveries = '/delivery/driver/deliveries';
  static const driverDepart = '/delivery/driver/depart';
  static const driverRecap = '/delivery/driver/recap';
  static const driverMe = '/delivery/driver/me';
  static const driverAvailable = '/delivery/driver/available';
  static const driverClaim = '/delivery/driver/claim';
  static const driverLocation = '/delivery/driver/location';
  static const driverLocationConsent = '/delivery/driver/location-consent';
  static const deliveryLive = '/delivery/live';
  static String driverRelease(int id) =>
      '/delivery/driver/deliveries/$id/release';
  static String dispatchSettings(int establishmentId) =>
      '/delivery/establishments/$establishmentId/dispatch-settings';
  static String driverFailed(int id) =>
      '/delivery/driver/deliveries/$id/failed';
  static const deliveryFailures = '/delivery/failures';
  static String deliveryFailureResolve(int id) =>
      '/delivery/failures/$id/resolve';
  static String deliverWithoutCode(int orderId) =>
      '/delivery/dispatch/orders/$orderId/deliver-without-code';
  static String driverArrived(int id) =>
      '/delivery/driver/deliveries/$id/arrived';
  static String driverDelivered(int id) =>
      '/delivery/driver/deliveries/$id/delivered';
  static String deliveryZone(int zoneId) => '/delivery/zones/$zoneId';
  static String deliveryEstablishmentLocation(int establishmentId) =>
      '/delivery/establishments/$establishmentId/location';

  static const loyaltyConfig = '/loyalty/config';
  static const loyaltyRules = '/loyalty/rules';
  static const loyaltyRewards = '/loyalty/rewards';
  static const loyaltyStats = '/loyalty/stats';
  static const loyaltyStaffCustomerSearch = '/loyalty/staff/customers/search';
  static const loyaltyStaffCustomers = '/loyalty/staff/customers';
  static const loyaltyStaffIdentifyQr = '/loyalty/staff/identify-qr';
  static String loyaltyRule(int ruleId) => '/loyalty/rules/$ruleId';
  static String loyaltyReward(int rewardId) => '/loyalty/rewards/$rewardId';
  static String loyaltyUser(int userId) => '/loyalty/users/$userId';
  static String loyaltyStaffCustomerWallet(int customerId) {
    return '/loyalty/staff/customers/$customerId/wallet';
  }

  static String loyaltyUserTransactions(int userId) {
    return '/loyalty/users/$userId/transactions';
  }

  static const promotions = '/promotions';
  static const promotionsAdmin = '/promotions/admin';
  static const promotionsBulkGenerate = '/promotions/bulk-generate';
  static const promotionsCleanupExpired = '/promotions/cleanup-expired';
  static String promotion(int promoId) => '/promotions/$promoId';
  static String promotionToggle(int promoId) => '/promotions/$promoId/toggle';
  static String promotionUsages(int promoId) => '/promotions/$promoId/usages';

  static const adminStatsLive = '/admin/stats/live';
  static const adminStatsStock = '/admin/stats/stock';
  static const adminStatsSummary = '/admin/stats/summary';
  static const adminStatsDaily = '/admin/stats/daily';
  static const adminStatsMonthly = '/admin/stats/monthly';
  static const adminStatsTopProducts = '/admin/stats/top-products';
  static const adminStatsGroupOverview = '/admin/stats/group-overview';

  static const adminUsers = '/admin/users';
  static String adminUserPermissions(int userId) {
    return '/admin/users/$userId/permissions';
  }

  static String adminUserDeactivate(int userId) {
    return '/admin/users/$userId/deactivate';
  }

  static String adminUserReactivate(int userId) {
    return '/admin/users/$userId/reactivate';
  }

  static String adminUserResetPassword(int userId) {
    return '/admin/users/$userId/reset-password';
  }

  static const adminCustomers = '/admin/customers';
  static const adminCustomerAudit = '/admin/customers/audit';
  static const adminCustomersExportCsv = '/admin/customers/export/csv';
  static const adminCustomerMessageTemplates =
      '/admin/customers/message-templates';
  static const adminCustomersBulkMessages = '/admin/customers/messages/bulk';
  static String adminCustomer(int customerId) {
    return '/admin/customers/$customerId';
  }

  static String adminCustomerOrder(int customerId, int orderId) {
    return '/admin/customers/$customerId/orders/$orderId';
  }

  static String adminCustomerCommunications(int customerId) {
    return '/admin/customers/$customerId/communications';
  }

  static const hrEmployees = '/hr/employees';
  static const hrEmployeeMe = '/hr/employees/me';
  static String hrEmployee(int employeeId) => '/hr/employees/$employeeId';

  static const hrShifts = '/hr/shifts';
  static const hrShiftsMe = '/hr/shifts/me';
  static String hrShift(int shiftId) => '/hr/shifts/$shiftId';

  static const hrClockIn = '/hr/timeclock/clock-in';
  static const hrClockOut = '/hr/timeclock/clock-out';
  static const hrBreakStart = '/hr/timeclock/break/start';
  static const hrBreakEnd = '/hr/timeclock/break/end';
  static const hrTimeClockEntries = '/hr/timeclock/entries';
  static const hrTimeClockEntriesMe = '/hr/timeclock/entries/me';
  static String hrTimeClockEntry(int entryId) {
    return '/hr/timeclock/entries/$entryId';
  }

  static const hrAlerts = '/hr/alerts';
  static const hrLateReport = '/hr/alerts/late-report';
  static String hrAlertResolve(int alertId) => '/hr/alerts/$alertId/resolve';

  static const notificationsWs = '/ws/notifications';

  // ── HACCP ──────────────────────────────────────────────────────────────────
  static const haccpStatusToday = '/haccp/status/today';
  static String haccpStrictStatus(int establishmentId) =>
      '/haccp/strict/establishments/$establishmentId/status';
  static const haccpSessions = '/haccp/sessions';
  static const haccpSessionsToday = '/haccp/sessions/today';
  static String haccpSessionComplete(int id) => '/haccp/sessions/$id/complete';
  static String haccpSessionTemperatures(int id) =>
      '/haccp/sessions/$id/temperatures';
  static String haccpSessionDlc(int id) => '/haccp/sessions/$id/dlc';
  static const haccpDlc = '/haccp/dlc';
  static String haccpDlcItem(int id) => '/haccp/dlc/$id';
  static String haccpSessionCleaning(int id) => '/haccp/sessions/$id/cleaning';
  static String haccpSessionOil(int id) => '/haccp/sessions/$id/oil';
  static const haccpEquipment = '/haccp/equipment';
  static String haccpEquipmentItem(int id) => '/haccp/equipment/$id';
  static const haccpCleaningTasks = '/haccp/cleaning-tasks';
  static String haccpCleaningTask(int id) => '/haccp/cleaning-tasks/$id';
  static const haccpNonConformities = '/haccp/non-conformities';
  static String haccpNonConformity(int id) => '/haccp/non-conformities/$id';
  static const haccpReceptionControls = '/haccp/reception-controls';
  static const haccpCooling = '/haccp/cooling';
  static String haccpCoolingItem(int id) => '/haccp/cooling/$id';
  static const haccpTraining = '/haccp/training';
  static const haccpExportPdf = '/haccp/export/pdf';
  static const haccpExportCsv = '/haccp/export/csv';
  static const haccpStats = '/haccp/stats';
}
