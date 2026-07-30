import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/activity.dart';


class DatabaseHelper {


  DatabaseHelper._internal();


  static final DatabaseHelper instance =
      DatabaseHelper._internal();


  static Database? _database;



  Future<Database> get database async {

    if (_database != null) {
      return _database!;
    }


    _database =
        await _initDatabase();


    return _database!;

  }




  Future<Database> _initDatabase() async {


    final dbPath =
        await getDatabasesPath();


    final path =
        join(
          dbPath,
          'fitness_tracker.db',
        );



    return await openDatabase(

      path,

      version: 1,

      onCreate: _onCreate,

    );


  }





  Future<void> _onCreate(
      Database db,
      int version) async {


    await db.execute('''

      CREATE TABLE activities(

        id INTEGER PRIMARY KEY AUTOINCREMENT,

        title TEXT NOT NULL,

        category TEXT NOT NULL,

        duration INTEGER NOT NULL,

        calories INTEGER NOT NULL,

        date TEXT NOT NULL

      )

    ''');


  }





  Future<int> insertActivity(
      Activity activity) async {


    final db =
        await database;


    return await db.insert(

      'activities',

      activity.toMap(),

      conflictAlgorithm:
          ConflictAlgorithm.replace,

    );


  }






  Future<List<Activity>> getActivities() async {


    final db =
        await database;


    final result =
        await db.query(

      'activities',

      orderBy:
          'date DESC',

    );



    return result
        .map(
          (e) =>
              Activity.fromMap(e),
        )
        .toList();


  }







  Future<int> updateActivity(
      Activity activity) async {


    final db =
        await database;



    return await db.update(

      'activities',

      activity.toMap(),

      where:
          'id = ?',


      whereArgs:
          [
            activity.id
          ],

    );


  }






  Future<int> deleteActivity(
      int id) async {


    final db =
        await database;



    return await db.delete(

      'activities',

      where:
          'id = ?',


      whereArgs:
          [
            id
          ],

    );


  }






  Future<List<Activity>> getWeeklyActivities() async {


    final db =
        await database;



    final date =
        DateTime.now()
            .subtract(
              const Duration(days: 7),
            );



    final result =
        await db.query(

      'activities',

      where:
          'date >= ?',


      whereArgs:
          [
            date.toIso8601String()
          ],


      orderBy:
          'date ASC',

    );



    return result
        .map(
          (e) =>
              Activity.fromMap(e),
        )
        .toList();


  }







  Future<int> getTotalCalories() async {


    final activities =
        await getActivities();



    int total = 0;



    for (var item in activities) {

      total += item.calories;

    }



    return total;


  }






  Future<int> getTotalDuration() async {


    final activities =
        await getActivities();



    int total = 0;



    for (var item in activities) {

      total += item.duration;

    }



    return total;


  }






  Future<int> getWorkoutCount() async {


    final activities =
        await getActivities();


    return activities.length;


  }





  Future<void> close() async {


    final db =
        await database;


    await db.close();


  }


}