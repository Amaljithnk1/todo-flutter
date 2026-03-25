import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // ── Web fallback (SharedPreferences) ─────────────────────────────────────────
  static const _webKey = 'tasks_data_v2';

  Future<List<Task>> _webGetAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    final tasks = list
        .map((e) => Task.fromMap(Map<String, Object?>.from(e)))
        .toList();

    // simple consistent order (optional)
    tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return tasks;
  }

  Future<void> _webSaveAll(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _webKey,
      jsonEncode(tasks.map((t) => t.toMap()).toList()),
    );
  }

  // ── Native SQLite ───────────────────────────────────────────────────────────
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return openDatabase(
      path,
      version: 2, // bump version so old schema upgrades
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        // For take-home: simplest safe migration
        await db.execute('DROP TABLE IF EXISTS tasks');
        await _createDB(db, newVersion);
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        status TEXT NOT NULL,
        blockedById TEXT
      )
    ''');
  }

  // ── Public API ──────────────────────────────────────────────────────────────
  Future<List<Task>> getAllTasks() async {
    try {
      if (kIsWeb) return _webGetAll();
      final db = await database;
      final result = await db.query('tasks', orderBy: 'dueDate ASC');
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
    await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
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
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    return task;
  }

  Future<void> deleteTask(String id) async {
    if (kIsWeb) {
      final tasks = await _webGetAll();
      tasks.removeWhere((t) => t.id == id);

      // clear blockers referencing deleted task
      final updated = tasks
          .map((t) => t.blockedById == id ? t.copyWith(clearBlockedBy: true) : t)
          .toList();

      await _webSaveAll(updated);
      return;
    }

    final db = await database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    await db.update(
      'tasks',
      {'blockedById': null},
      where: 'blockedById = ?',
      whereArgs: [id],
    );
  }
}