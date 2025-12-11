// lib/services/database_service.dart
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailorpro/data/models/hive_models.dart';

/// DatabaseService: Hive wrapper for local-first MVP.
/// - init() must be called in main() before running the app.
/// - Provides simple CRUD functions used by UI screens.

class DatabaseService {
  static const String _tailorBox = 'tailors';
  static const String _customerBox = 'customers';
  static const String _measurementBox = 'measurements';
  static const String _orderBox = 'orders';
  static const String _orderStatusBox = 'order_status';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters (manual adapters provided in hive_models.dart)
    Hive.registerAdapter(TailorAdapter());
    Hive.registerAdapter(CustomerAdapter());
    Hive.registerAdapter(MeasurementAdapter());
    Hive.registerAdapter(OrderModelAdapter());
    Hive.registerAdapter(OrderStatusEntryAdapter());

    // Open boxes (keep them open for app lifecycle)
    await Future.wait([
      Hive.openBox<Tailor>(_tailorBox),
      Hive.openBox<Customer>(_customerBox),
      Hive.openBox<Measurement>(_measurementBox),
      Hive.openBox<OrderModel>(_orderBox),
      Hive.openBox<OrderStatusEntry>(_orderStatusBox),
    ]);
  }

  // -------------------------
  // Tailors
  // -------------------------
  static Box<Tailor> get _tailor => Hive.box<Tailor>(_tailorBox);
  static Future<void> addTailor(Tailor t) async => await _tailor.put(t.id, t);
  static Tailor? getTailor(String id) => _tailor.get(id);
  static List<Tailor> getAllTailors() => _tailor.values.toList();
  static Future<void> deleteTailor(String id) async => await _tailor.delete(id);

  // -------------------------
  // Customers
  // -------------------------
  static Box<Customer> get _customers => Hive.box<Customer>(_customerBox);
  static Future<void> addCustomer(Customer c) async =>
      await _customers.put(c.id, c);
  static Customer? getCustomer(String id) => _customers.get(id);
  static List<Customer> getAllCustomers({String? tailorId}) {
    final list = _customers.values.toList();
    return tailorId == null
        ? list
        : list.where((c) => c.tailorId == tailorId).toList();
  }

  static Future<void> deleteCustomer(String id) async {
    // delete related measurements and orders optionally — keep minimal for MVP
    await _customers.delete(id);
  }

  // -------------------------
  // Measurements
  // -------------------------
  static Box<Measurement> get _measurements =>
      Hive.box<Measurement>(_measurementBox);
  static Future<void> addMeasurement(Measurement m) async =>
      await _measurements.put(m.id, m);
  static List<Measurement> getMeasurementsForCustomer(String customerId) =>
      _measurements.values.where((m) => m.customerId == customerId).toList();

  // -------------------------
  // Orders
  // -------------------------
  static Box<OrderModel> get _orders => Hive.box<OrderModel>(_orderBox);
  static Future<void> addOrder(OrderModel o) async =>
      await _orders.put(o.id, o);
  static List<OrderModel> getOrdersForTailor(String tailorId) =>
      _orders.values.where((o) => o.tailorId == tailorId).toList();
  static Future<void> updateOrder(OrderModel o) async =>
      await _orders.put(o.id, o);
  static Future<void> deleteOrder(String id) async => await _orders.delete(id);

  // -------------------------
  // Order status
  // -------------------------
  static Box<OrderStatusEntry> get _orderStatus =>
      Hive.box<OrderStatusEntry>(_orderStatusBox);
  static Future<void> addOrderStatus(OrderStatusEntry s) async =>
      await _orderStatus.put(s.id, s);
  static List<OrderStatusEntry> getStatusForOrder(String orderId) =>
      _orderStatus.values.where((e) => e.orderId == orderId).toList();

  // -------------------------
  // Sync stub (to implement Firebase sync later)
  // -------------------------
  static Future<void> syncToRemote() async {
    // TODO: implement sync logic to Firebase / server
    // - read local boxes, push new or updated records
    // - pull remote changes and merge (conflict resolution)
    // For MVP, this remains a stub.
  }
}
