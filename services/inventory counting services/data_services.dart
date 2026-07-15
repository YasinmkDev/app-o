//
// import '../../pages/inventories/models/history.dart';
// import 'db_service.dart';
// class DataServices extends DatabaseService{
//   Future<int> addHistory(ItemHistory history) async{
//     var dbc = await initiateDB();
//     print("inserted successfully");
//     return await dbc.insert("history", history.toMap());
//   }
//
//
//   // Future<int> updateAdmin(Admin admin) async{
//   //   var dbc = await initiateDB();
//   //   return await dbc.update(Table.admin.name, admin.toMap(),where: ' id = ? ',whereArgs: [admin.id]);
//   // }
//
//   Future<List<ItemHistory>> getHistories(int offset , String page) async{
//     var dbc = await initiateDB();
//     List<Map<String,dynamic>> maps = await dbc.query("history",orderBy: "name",offset: offset,limit: 20,where: 'page = ? ',whereArgs: [page]);
//     List<ItemHistory> histories  =  [];
//     maps.forEach((map) {
//       histories.add(ItemHistory.fromMap(map));
//     });
//     return histories;
//   }
//   // Future<List<Event>> getEventsByHostId(EventStatus status,int hostId) async{
//   //   var dbc = await initiateDB();
//   //   List<Map<String,dynamic>> maps = await dbc.query(
//   //       Table.event.name,where: ''' status = ? AND host_id = ? ''',
//   //       whereArgs: [EventStatus.values.indexOf(status),hostId]);
//   //   List<Event> events  =  [];
//   //   maps.forEach((map) {
//   //     events.add(Event.fromMap(map));
//   //   });
//   //   return events;
//   // }
//   Future<int> deleteHistory(String page) async{
//     var dbc = await initiateDB();
//     return await dbc.delete("history",where: 'page = ? ',whereArgs: [page]);
//   }
//   void updateDatabase() async {
//     var db = await initiateDB();
//
//     print("Database updated************************************");
//   }
// }
