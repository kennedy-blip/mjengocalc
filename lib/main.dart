import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage/site_store.dart';
import 'theme/site_theme.dart';
import 'screens/home_screen.dart';
Future<void> main() async {WidgetsFlutterBinding.ensureInitialized();final store=SiteStore(await SharedPreferences.getInstance());await store.load();runApp(MjengoCalc(store:store));}
class MjengoCalc extends StatefulWidget {const MjengoCalc({super.key,required this.store});final SiteStore store;@override State<MjengoCalc> createState()=>_MjengoCalcState();}
class _MjengoCalcState extends State<MjengoCalc>{SiteThemeMode mode=SiteThemeMode.obsidian;@override Widget build(BuildContext context)=>MaterialApp(title:'MjengoCalc',debugShowCheckedModeBanner:false,theme:siteTheme(mode),home:HomeScreen(store:widget.store,onTheme:(v)=>setState(()=>mode=v),mode:mode));}
