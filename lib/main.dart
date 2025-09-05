import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // เปิด database
  final database = openDatabase(
    join(await getDatabasesPath(), 'customer_database.db'),
    onCreate: (db, version) async {
      // สร้างตาราง Customers
      await db.execute('''
        CREATE TABLE Customers (
          customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          phone TEXT UNIQUE,
          points INTEGER DEFAULT 0
        )
        ''');

      // ใส่ข้อมูลเริ่มต้น
      await db.insert('Customers', {
        'name': 'สมชาย กาแฟสด',
        'phone': '0811111111',
        'points': 10,
      });
      await db.insert('Customers', {
        'name': 'สุนีย์ หอมหวาน',
        'phone': '0822222222',
        'points': 25,
      });
      await db.insert('Customers', {
        'name': 'วิชัย คาปู',
        'phone': '0833333333',
        'points': 5,
      });
      await db.insert('Customers', {
        'name': 'อภิสิทธิ์ ลาเต้',
        'phone': '0844444444',
        'points': 12,
      });
      await db.insert('Customers', {
        'name': 'กาญจนา มอคค่า',
        'phone': '0855555555',
        'points': 30,
      });
    },
    version: 1,
  );

  // CRUD -------------------------

  Future<void> insertCustomer(Customer customer) async {
    final db = await database;
    await db.insert(
      'Customers',
      customer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Customer>> customers() async {
    final db = await database;
    final List<Map<String, Object?>> customerMaps = await db.query('Customers');

    return [
      for (final {
            'customer_id': id as int,
            'name': name as String,
            'phone': phone as String,
            'points': points as int,
          }
          in customerMaps)
        Customer(customer_id: id, name: name, phone: phone, points: points),
    ];
  }

  Future<void> updateCustomer(Customer customer) async {
    final db = await database;
    await db.update(
      'Customers',
      customer.toMap(),
      where: 'customer_id = ?',
      whereArgs: [customer.customer_id],
    );
  }

  Future<void> deleteCustomer(int id) async {
    final db = await database;
    await db.delete('Customers', where: 'customer_id = ?', whereArgs: [id]);
  }

  // ตัวอย่างใช้งาน -------------------------
  var newCustomer = Customer(
    customer_id: 0,
    name: 'ทดสอบ ลูกค้าใหม่',
    phone: '0866666666',
    points: 50,
  );

  await insertCustomer(newCustomer);
  print(await customers());

  newCustomer = Customer(
    customer_id: newCustomer.customer_id,
    name: newCustomer.name,
    phone: newCustomer.phone,
    points: newCustomer.points + 20,
  );

  await updateCustomer(newCustomer);
  print(await customers());

  await deleteCustomer(newCustomer.customer_id);
  print(await customers());
}

// -------------------------
// Model
class Customer {
  final int customer_id;
  final String name;
  final String phone;
  final int points;

  Customer({
    required this.customer_id,
    required this.name,
    required this.phone,
    required this.points,
  });

  Map<String, Object?> toMap() {
    return {
      'customer_id': customer_id,
      'name': name,
      'phone': phone,
      'points': points,
    };
  }

  @override
  String toString() {
    return 'Customer{id: $customer_id, name: $name, phone: $phone, points: $points}';
  }
}
