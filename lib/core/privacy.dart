import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecordStore {
  static const secure=FlutterSecureStorage();
  static const key='nainom_records_v1';
  static Future<String> load(SharedPreferences old)async{
    final existing=await secure.read(key:key);
    if(existing!=null){validate(existing);await removeLegacy(old);return existing;}
    final raw=jsonEncode({'meds':jsonDecode(old.getString('meds')??'[]'),'taken':old.getStringList('taken')??[]});
    validate(raw);
    await write(raw);
    if(await secure.read(key:key)!=raw)throw StateError('Secure migration verification failed');
    await removeLegacy(old);
    return raw;
  }
  static Future<void> removeLegacy(SharedPreferences old)async{
    for(final k in ['meds','taken']){if(old.containsKey(k)&&!await old.remove(k))throw StateError('Legacy removal failed');}
  }
  static Map<String,dynamic> validate(String raw){
    final j=jsonDecode(raw) as Map<String,dynamic>;
    if(j['meds'] is! List || j['taken'] is! List || (j['taken'] as List).any((e)=>e is! String))throw const FormatException('Invalid record store');
    return j;
  }
  static Future<void> write(String raw)async{validate(raw);await secure.write(key:key,value:raw);}
  static Future<String> readTool(SharedPreferences old,String key)async{
    final existing=await secure.read(key:key);
    if(existing!=null){if(jsonDecode(existing) is! List)throw const FormatException('Invalid tool records');if(old.containsKey(key)&&!await old.remove(key))throw StateError('Legacy removal failed');return existing;}
    final raw=old.getString(key)??'[]';
    if(jsonDecode(raw) is! List)throw const FormatException('Invalid tool records');
    await writeTool(key,raw);
    if(await secure.read(key:key)!=raw)throw StateError('Tool migration failed');
    if(old.containsKey(key)&&!await old.remove(key))throw StateError('Legacy removal failed');
    return raw;
  }
  static Future<void> writeTool(String key,String raw)async{if(jsonDecode(raw) is! List)throw const FormatException('Invalid tool records');await secure.write(key:key,value:raw);}
}
