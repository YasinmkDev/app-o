import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';

import '../constants.dart';
import '../models/campaign.dart';
import 'dio_services/dio_client.dart';

http.Client client = http.Client();
DioClient dio = DioClient();
Future getLeadStatuses() async {
  var url = Uri.parse(
      "$baseUrl/Messages/GetByLanguageAndName/40340257-d33e-4684-82e2-e926202310ed/LeadStatuses");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  print("this is leads");
  print(response.body);
  print(response.statusCode);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  Map leadsMap = result;
  return leadsMap;
}

Future getReminders(String employeeID, int offset) async {
  var url = Uri.parse("$baseUrl/reminder/getReminders/$employeeID/$offset");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  print(response.body);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  List remindersMap = result as List;
  return remindersMap;
}

Future getMyReminders(String employeeID, int offset) async {
  var url = Uri.parse("$baseUrl/reminder/getMyReminders/$employeeID/$offset");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  print(response.body);
  print(response.statusCode);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  List remindersMap = result as List;
  return remindersMap;
}

Future getTodos(String id, int offset) async {
  var url = Uri.parse("$baseUrl/todo/getAll/$offset");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  print(response.statusCode);
  print("all todos called");
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  List leadsMap = result as List;
  return leadsMap;
}

Future getApiAuthKey() async {
  var url = ('$baseUrl/security/createtokenByKey/APIKey123');
  try {
    final response = await dio.get(url);
    final result = (response.data);
    return result;
  } on ServerException {
    rethrow;
  }
}

Future getCampaignsByDate(String todayDate) async {
  print(todayDate);
  var url = Uri.parse("$baseUrl/campaign/getbydate/?date=$todayDate");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  print("Getting campains");
  print(response.body);
  print(response.statusCode);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  List campaignsMap = result as List;
  return campaignsMap;
}

Future getCampaigns(String employeeId) async {
  var url = Uri.parse("$baseUrl/campaign/get/0");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  print(response.body);
  List campaignsMap = result as List;
  return campaignsMap;
}

Future getCampaignById(String campaignId) async {
  var url = Uri.parse("$baseUrl/campaign/getbyid/$campaignId");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.body);
  var result = jsonDecode(response.body);
  List campaignsMap = result as List;
  return Campaign.fromMap(campaignsMap[0]);
}

Future getTodoValue(String todoId) async {
  var url = Uri.parse("$baseUrl/todo/getById/$todoId");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.statusCode);
  print("todo called");
  var result = jsonDecode(response.body);
  List todoValues = result as List;
  return todoValues[0];
}

Future getReminderById(String reminderId) async {
  var url = Uri.parse("$baseUrl/reminder/getReminderById/$reminderId");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.body);
  var result = jsonDecode(response.body);
  List todoValues = result as List;
  return todoValues[0];
}

Future deleteLead(String id) async {
  var url = Uri.parse('$baseUrl/delete_lead');
  http.Response response;
  response = await client.post(url, body: {"lead_id": id});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.body);
}

Future deleteTodo(String id) async {
  var url = Uri.parse('$baseUrl/todo/deleteTodo/$id');
  http.Response response;
  response =
  await client.delete(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.statusCode);
}

Future deleteMyReminder(String id) async {
  var url = Uri.parse('$baseUrl/reminder/deleteMyReminder/$id');
  http.Response response;
  response =
  await client.delete(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.statusCode);
}

Future markTodoAsRead(String todoId) async {
  var url = Uri.parse('$baseUrl/todo/markTodoAsRead/$todoId');
  http.Response response;
  response = await client.put(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.body);
  print(response.statusCode);
}

Future markReminderAsRead(String reminderId) async {
  var url = Uri.parse('$baseUrl/reminder/markReminderAsRead/$reminderId');
  http.Response response;
  response = await client.put(url, headers: {"Authorization": "Bearer $token"});
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  print(response.statusCode);
}

Future markReminderAsDone(String reminderId) async {
  var url = Uri.parse('$baseUrl/reminder/markReminderAsDone/$reminderId');
  http.Response response;
  response = await client.put(url, headers: {"Authorization": "Bearer $token"});
  print(response.statusCode);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
}

Future addLead(Map<String, dynamic> lead) async {
  print("is the lead");
  print(lead);
  var url = Uri.parse('$baseUrl/lead/create');
  http.Response response;
  response = await client.post(url, body: jsonEncode(lead), headers: {
    "Authorization": "Bearer $token",
    "Content-Type": "application/json"
  });
  print(response.statusCode);
  print("is the status code ********************");
  return response.statusCode;
}

Future addReminder(Map<String, String> reminder) async {
  print("is the reminder");
  print(jsonEncode(reminder));
  var url = Uri.parse('$baseUrl/reminder/add');
  http.Response response;
  response = await client.post(url, body: jsonEncode(reminder), headers: {
    "Authorization": "Bearer $token",
    "Content-Type": "application/json"
  });
  print(response.statusCode);
  print(response.body);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  return response;
}

Future updateLead(Map<String, dynamic> lead) async {
  print(lead);
  var url = Uri.parse('$baseUrl/lead/update');
  http.Response response;
  response = await client.post(url, body: jsonEncode(lead), headers: {
    "Authorization": "Bearer $token",
    "Content-Type": "application/json"
  });
  print(response.statusCode);
  return response.statusCode;
}

Future getLeads(String id) async {
  print(id);
  var url = Uri.parse("$baseUrl/lead/GetByEmployee/$id");
  http.Response response;
  response = await client.get(url, headers: {"Authorization": "Bearer $token"});
  print(response.body);
  print(response.statusCode);
  if (response.statusCode == 500 || response.statusCode == 503) {
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    showErrorToast(
        "${response.statusCode} -> Server Error: please contact the Administrator");
    return;
  }
  var result = jsonDecode(response.body);
  List leadsMap = result as List;
  return leadsMap;
}

