import 'package:flutter/material.dart';
enum SiteThemeMode { obsidian,blueprint,contrast }
ThemeData siteTheme(SiteThemeMode mode){
 final light=mode==SiteThemeMode.blueprint, bg=mode==SiteThemeMode.obsidian?const Color(0xff101820):mode==SiteThemeMode.blueprint?const Color(0xffedf3f7):const Color(0xff050505);
 final scheme=ColorScheme.fromSeed(seedColor:light?const Color(0xff087f5b):const Color(0xffffb21a),brightness:light?Brightness.light:Brightness.dark);
 return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:bg,cardTheme:CardThemeData(color:scheme.surface.withValues(alpha:.8),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:BorderSide(color:scheme.outline.withValues(alpha:.2)))),inputDecorationTheme:InputDecorationTheme(filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:BorderSide.none)));
}
