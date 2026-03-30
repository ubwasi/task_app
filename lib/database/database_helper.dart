import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../databse_model/task_model.dart';

class DatabaseHelper {
  static const _dbName = "UserTasks.db";
  static const _dbVersion = 2;
  static const tableTasks = 'tasks_table';
  static const tableGroups = 'groups_table';
  static const colId = 'id';
  static const colTitle = 'title';
  static const colDesc = 'description';
  static const colTime = 'time';
  static const colGroupRef = 'task_group';
  static const colIsCompleted = 'is_completed';

  static const colGroupName = 'group_name';

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _database;

  Future<Database> get database async => _database ??= await _initDB();

  _initDB() async {
    return await openDatabase(
      join(await getDatabasesPath(), _dbName),
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableTasks (
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colTitle TEXT NOT NULL,
            $colDesc TEXT NOT NULL,
            $colTime TEXT NOT NULL,
            $colGroupRef TEXT NOT NULL,
            $colIsCompleted INTEGER DEFAULT 0 
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableGroups (
            $colId INTEGER PRIMARY KEY AUTOINCREMENT,
            $colGroupName TEXT NOT NULL UNIQUE
          )
        ''');

        await db.insert(tableGroups, {colGroupName: 'Default'});
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE $tableTasks ADD COLUMN $colIsCompleted INTEGER DEFAULT 0");
        }
      },
    );
  }
  Future<void> deleteTaskWithGroupCheck(int taskId, String groupName) async {
    Database db = await instance.database;

    await db.delete(tableTasks, where: '$colId = ?', whereArgs: [taskId]);
    final List<Map<String, dynamic>> remainingTasks = await db.query(
      tableTasks,
      where: '$colGroupRef = ?',
      whereArgs: [groupName],
    );

    if (remainingTasks.isEmpty && groupName != 'Default') {
      await db.delete(
        tableGroups,
        where: '$colGroupName = ?',
        whereArgs: [groupName],
      );
    }
  }

  Future<int> insertTask(TaskModel task) async {
    Database db = await instance.database;
    return await db.insert(tableTasks, task.toMap());
  }

  Future<List<TaskModel>> getAllTasks() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableTasks, orderBy: "$colId DESC");
    return List.generate(maps.length, (i) => TaskModel.fromMap(maps[i]));
  }

  Future<int> insertGroup(String name) async {
    Database db = await instance.database;
    return await db.insert(
      tableGroups,
      {colGroupName: name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<String>> getGroups() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(tableGroups);
    return List.generate(maps.length, (i) => maps[i][colGroupName] as String);
  }

  Future<void> deleteGroup(String name) async {
    Database db = await instance.database;
    await db.delete(tableGroups, where: '$colGroupName = ?', whereArgs: [name]);
    await db.delete(tableTasks, where: '$colGroupRef = ?', whereArgs: [name]);
  }

  Future<List<TaskModel>> getTasksByGroup(String groupName) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      tableTasks,
      where: '$colGroupRef = ?',
      whereArgs: [groupName],
      orderBy: "$colId DESC",
    );
    return List.generate(maps.length, (i) => TaskModel.fromMap(maps[i]));
  }

  Future<int> updateTaskStatus(int id, int status) async {
    Database db = await instance.database;
    return await db.update(
      tableTasks,
      {colIsCompleted: status},
      where: '$colId = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, dynamic>> getGroupTaskStats(String groupName) async {
    Database db = await instance.database;

    final totalTasks = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM $tableTasks WHERE $colGroupRef = ?', [groupName])) ?? 0;

    final completedTasks = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM $tableTasks WHERE $colGroupRef = ? AND $colIsCompleted = 1', [groupName])) ?? 0;
    double progress = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    return {
      'total': totalTasks,
      'completed': completedTasks,
      'progress': progress,
    };
  }
  Future<int> updateTask(TaskModel task) async {
    Database db = await instance.database;
    return await db.update(
      tableTasks,
      task.toMap(),
      where: '$colId = ?',
      whereArgs: [task.id],
    );
  }
}