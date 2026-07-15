// import 'package:path/path.dart';
// import 'package:sqflite/sqflite.dart';
// import 'package:sqflite/sqlite_api.dart';
//
//
// class DatabaseService {
//
//    String DB_NAME = 'jcs.db';
//    Future<Database> initiateDB() async {
//      String databasesPath = await getDatabasesPath();
//      String dbAddress = join(databasesPath, DB_NAME);
//      Database db = await openDatabase(
//          dbAddress,
//          version: 1,
//          onCreate: _onCreate
//      );
//
//      return db;
//    }
//
//    _onCreate(Database db, int version) async {
//      db.execute('''
//              CREATE TABLE history(
//                 id INTEGER PRIMARY KEY AUTOINCREMENT,
//                 item_id TEXT,
//                 name TEXT,
//                 barcode TEXT,
//                 price TEXT,
//                 page TEXT,
//                 inventory_lines TEXT,
//                 quantity Text
//                              );
//      ''');
//        // new Directory(rootDir.path + '/activityHosts/profiles').createSync();
//    }
//  }