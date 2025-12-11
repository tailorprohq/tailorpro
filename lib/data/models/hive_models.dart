// lib/models/hive_models.dart
import 'package:hive_flutter/hive_flutter.dart';

/// NOTE: I provide manual TypeAdapters below so you don't need build_runner.
/// Keep the TypeId stable (don't reorder) across releases.

@HiveType(typeId: 0)
class Tailor extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String name;
  @HiveField(2)
  String phone;
  @HiveField(3)
  String? businessName;

  Tailor({
    required this.id,
    required this.name,
    required this.phone,
    this.businessName,
  });
}

@HiveType(typeId: 1)
class Customer extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String tailorId;
  @HiveField(2)
  String name;
  @HiveField(3)
  String? phone;
  @HiveField(4)
  DateTime createdAt;

  Customer({
    required this.id,
    required this.tailorId,
    required this.name,
    this.phone,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

@HiveType(typeId: 2)
class Measurement extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String customerId;
  @HiveField(2)
  String tailorId;
  // Simple fixed measurement fields for MVP
  @HiveField(3)
  double? bust;
  @HiveField(4)
  double? waist;
  @HiveField(5)
  double? hip;
  @HiveField(6)
  double? shoulder;
  @HiveField(7)
  double? arm;
  @HiveField(8)
  double? length;
  @HiveField(9)
  DateTime createdAt;

  Measurement({
    required this.id,
    required this.customerId,
    required this.tailorId,
    this.bust,
    this.waist,
    this.hip,
    this.shoulder,
    this.arm,
    this.length,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

@HiveType(typeId: 3)
class OrderModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String customerId;
  @HiveField(2)
  String tailorId;
  @HiveField(3)
  String description;
  @HiveField(4)
  DateTime deliveryDate;
  @HiveField(5)
  double? price;
  @HiveField(6)
  String status; // 'pending' | 'in_progress' | 'completed'
  @HiveField(7)
  DateTime createdAt;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.tailorId,
    required this.description,
    required this.deliveryDate,
    this.price,
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

@HiveType(typeId: 4)
class OrderStatusEntry extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String orderId;
  @HiveField(2)
  String status;
  @HiveField(3)
  DateTime updatedAt;

  OrderStatusEntry({
    required this.id,
    required this.orderId,
    required this.status,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();
}

/// ------------------------------
/// Manual TypeAdapters (no build_runner required)
/// ------------------------------
/// Paste these adapters into the same file or a separate file and register them
/// during Hive init (see main.dart snippet).
///

class TailorAdapter extends TypeAdapter<Tailor> {
  @override
  final int typeId = 0;

  @override
  Tailor read(BinaryReader reader) {
    final n = reader.readByte();
    final map = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      final key = reader.readByte();
      final dynamic value = reader.read();
      map[key] = value;
    }
    return Tailor(
      id: map[0] as String,
      name: map[1] as String,
      phone: map[2] as String,
      businessName: map[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Tailor obj) {
    writer.writeByte(4);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.name);
    writer.writeByte(2);
    writer.write(obj.phone);
    writer.writeByte(3);
    writer.write(obj.businessName);
  }
}

class CustomerAdapter extends TypeAdapter<Customer> {
  @override
  final int typeId = 1;

  @override
  Customer read(BinaryReader reader) {
    final n = reader.readByte();
    final map = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      final key = reader.readByte();
      final dynamic value = reader.read();
      map[key] = value;
    }
    return Customer(
      id: map[0] as String,
      tailorId: map[1] as String,
      name: map[2] as String,
      phone: map[3] as String?,
      createdAt: map[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Customer obj) {
    writer.writeByte(5);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.tailorId);
    writer.writeByte(2);
    writer.write(obj.name);
    writer.writeByte(3);
    writer.write(obj.phone);
    writer.writeByte(4);
    writer.write(obj.createdAt);
  }
}

class MeasurementAdapter extends TypeAdapter<Measurement> {
  @override
  final int typeId = 2;

  @override
  Measurement read(BinaryReader reader) {
    final n = reader.readByte();
    final map = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      final key = reader.readByte();
      final dynamic value = reader.read();
      map[key] = value;
    }
    return Measurement(
      id: map[0] as String,
      customerId: map[1] as String,
      tailorId: map[2] as String,
      bust: map[3] as double?,
      waist: map[4] as double?,
      hip: map[5] as double?,
      shoulder: map[6] as double?,
      arm: map[7] as double?,
      length: map[8] as double?,
      createdAt: map[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Measurement obj) {
    writer.writeByte(10);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.customerId);
    writer.writeByte(2);
    writer.write(obj.tailorId);
    writer.writeByte(3);
    writer.write(obj.bust);
    writer.writeByte(4);
    writer.write(obj.waist);
    writer.writeByte(5);
    writer.write(obj.hip);
    writer.writeByte(6);
    writer.write(obj.shoulder);
    writer.writeByte(7);
    writer.write(obj.arm);
    writer.writeByte(8);
    writer.write(obj.length);
    writer.writeByte(9);
    writer.write(obj.createdAt);
  }
}

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 3;

  @override
  OrderModel read(BinaryReader reader) {
    final n = reader.readByte();
    final map = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      final key = reader.readByte();
      final dynamic value = reader.read();
      map[key] = value;
    }
    return OrderModel(
      id: map[0] as String,
      customerId: map[1] as String,
      tailorId: map[2] as String,
      description: map[3] as String,
      deliveryDate: map[4] as DateTime,
      price: map[5] as double?,
      status: map[6] as String,
      createdAt: map[7] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer.writeByte(8);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.customerId);
    writer.writeByte(2);
    writer.write(obj.tailorId);
    writer.writeByte(3);
    writer.write(obj.description);
    writer.writeByte(4);
    writer.write(obj.deliveryDate);
    writer.writeByte(5);
    writer.write(obj.price);
    writer.writeByte(6);
    writer.write(obj.status);
    writer.writeByte(7);
    writer.write(obj.createdAt);
  }
}

class OrderStatusEntryAdapter extends TypeAdapter<OrderStatusEntry> {
  @override
  final int typeId = 4;

  @override
  OrderStatusEntry read(BinaryReader reader) {
    final n = reader.readByte();
    final map = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      final key = reader.readByte();
      final dynamic value = reader.read();
      map[key] = value;
    }
    return OrderStatusEntry(
      id: map[0] as String,
      orderId: map[1] as String,
      status: map[2] as String,
      updatedAt: map[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, OrderStatusEntry obj) {
    writer.writeByte(4);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.orderId);
    writer.writeByte(2);
    writer.write(obj.status);
    writer.writeByte(3);
    writer.write(obj.updatedAt);
  }
}
