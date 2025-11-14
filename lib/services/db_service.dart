import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact.dart';
import '../models/user.dart';
import 'auth_memory.dart';

class DbService {
  DbService._();
  static final DbService instance = DbService._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gestion_contacts.db');

    return await openDatabase(
      path,
      version: 4, // 🔴 مهم: نرفع الversion باش يطبق onUpgrade
      onCreate: (db, version) async {
        // جدول المستخدمين
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');

        // جدول الكونتاكت
        await db.execute('''
          CREATE TABLE contacts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            phone TEXT NOT NULL,
            email TEXT,
            owner TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // نغطي كل الحالات القديمة تقريبًا
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE contacts ADD COLUMN email TEXT;');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE contacts ADD COLUMN owner TEXT;');
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              password TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  // ================= USERS =================

  Future<int> createUser(User u) async {
    final db = await database;
    return await db.insert('users', u.toMap());
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  Future<User?> getUserByEmailAndPassword(
      String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return User.fromMap(rows.first);
  }

  // ================= CONTACTS =================

  Future<List<Contact>> getAllContacts() async {
    final db = await database;
    final userEmail = AuthMemory.email;
    if (userEmail == null) return [];

    final rows = await db.query(
      'contacts',
      where: 'owner = ?',
      whereArgs: [userEmail],
      orderBy: 'name ASC',
    );
    return rows.map((e) => Contact.fromMap(e)).toList();
  }

  Future<void> insertContact(Contact c) async {
    final db = await database;
    final userEmail = AuthMemory.email;
    if (userEmail == null) return;

    final data = c.toMap()..['owner'] = userEmail;
    await db.insert(
      'contacts',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateContact(Contact c) async {
    final db = await database;
    await db.update(
      'contacts',
      c.toMap(),
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  Future<void> deleteContact(String id) async {
    final db = await database;
    await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
