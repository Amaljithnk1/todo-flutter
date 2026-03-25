import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // ── Web: SharedPreferences ──────────────────────────────────────────────────

  static const _webKey = 'tasks_data';

  Future<List<Task>> _webGetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => Task.fromMap(Map<String, dynamic>.from(e))).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<void> _webSaveAll(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webKey, jsonEncode(tasks.map((t) => t.toMap()).toList()));
  }

  // ── Native: SQLite ──────────────────────────────────────────────────────────

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        status TEXT NOT NULL,
        blockedById TEXT,
        isRecurring INTEGER NOT NULL DEFAULT 0,
        recurringType TEXT,
        sortOrder INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ── Public API ──────────────────────────────────────────────────────────────

  Future<List<Task>> getAllTasks() async {
    try {
      if (kIsWeb) return await _webGetAll();
      final db = await database;
      final result = await db.query('tasks', orderBy: 'sortOrder ASC');
      return result.map((map) => Task.fromMap(map)).toList();
    } catch (e) {
      debugPrint('Error getting tasks: $e');
      return [];
    }
  }

  Future<Task> createTask(Task task) async {
    if (kIsWeb) {
      final tasks = await _webGetAll();
      tasks.add(task);
      await _webSaveAll(tasks);
      return task;
    }
    final db = await database;
    await db.insert('tasks', task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    return task;
  }

  Future<Task> updateTask(Task task) async {
    if (kIsWeb) {
      final tasks = await _webGetAll();
      final idx = tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) tasks[idx] = task;
      await _webSaveAll(tasks);
      return task;
    }
    final db = await database;
    await db.update('tasks', task.toMap(),
        where: 'id = ?', whereArgs: [task.id]);
    return task;
  }

  Future<void> deleteTask(String id) async {
    if (kIsWeb) {
      final tasks = await _webGetAll();
      tasks.removeWhere((t) => t.id == id);
      for (final t in tasks) {
        if (t.blockedById == id) {
          tasks[tasks.indexOf(t)] = t.copyWith(clearBlockedBy: true);
        }
      }
      await _webSaveAll(tasks);
      return;
    }
    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    await db.update('tasks', {'blockedById': null},
        where: 'blockedById = ?', whereArgs: [id]);
  }

  Future<void> updateSortOrder(List<Task> tasks) async {
    if (kIsWeb) {
      await _webSaveAll(tasks);
      return;
    }
    final db = await database;
    final batch = db.batch();
    for (int i = 0; i < tasks.length; i++) {
      batch.update('tasks', {'sortOrder': i},
          where: 'id = ?', whereArgs: [tasks[i].id]);
    }
    await batch.commit();
  }
}
