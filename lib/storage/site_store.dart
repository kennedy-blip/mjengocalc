import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/site_models.dart';
class SiteStore {
 SiteStore(this.prefs); final SharedPreferences prefs;
 final deliveries=<Delivery>[]; final workers=<WorkerEntry>[];
 String role='Project Owner / QS'; double wastage=5;
 final rates=<String,double>{'Cement bag':850,'Sand tonne':1800,'Ballast tonne':2200,'Quarry stone':35};
 Future<void> load() async {
  final d=prefs.getString('deliveries'),w=prefs.getString('workers'),s=prefs.getString('settings');
  if(d!=null) deliveries.addAll((jsonDecode(d) as List).map((e)=>Delivery.fromJson(e)));
  if(w!=null) workers.addAll((jsonDecode(w) as List).map((e)=>WorkerEntry.fromJson(e)));
  if(s!=null){final j=jsonDecode(s);role=j['role']??role;wastage=(j['wastage'] as num?)?.toDouble()??wastage; if(j['rates'] is Map){rates.addAll((j['rates'] as Map).map((k,v)=>MapEntry(k.toString(),(v as num).toDouble())));}}
 }
 Future<void> save() async {await prefs.setString('deliveries',jsonEncode(deliveries.map((e)=>e.toJson()).toList()));await prefs.setString('workers',jsonEncode(workers.map((e)=>e.toJson()).toList()));await prefs.setString('settings',jsonEncode({'role':role,'wastage':wastage,'rates':rates}));}
 Future<void> clear() async {deliveries.clear();workers.clear();await save();}
}
