enum ElementKind { slab, footing, column, wall }
class MixRatio {
 const MixRatio(this.label,this.cement,this.sand,this.ballast,{this.mortar=false});
 final String label; final double cement,sand,ballast; final bool mortar;
 double get total=>cement+sand+ballast;
 static const values=[MixRatio('M10 · 1:3:6',1,3,6),MixRatio('M15 · 1:2:4',1,2,4),MixRatio('M20 · 1:1.5:3',1,1.5,3),MixRatio('Mortar · 1:4',1,4,0,mortar:true)];
}
class TakeoffResult {
 const TakeoffResult(this.volume,this.dryVolume,this.bags,this.sandTonnes,this.ballastTonnes,this.stones,this.cost);
 final double volume,dryVolume,bags,sandTonnes,ballastTonnes,cost; final int stones;
}
class MixEngine {
 static TakeoffResult calculate({required ElementKind kind,required double length,required double width,required double height,required MixRatio ratio,required double wastage,required Map<String,double> rates}) {
  if([length,width,height].any((v)=>!v.isFinite||v<=0)) throw ArgumentError('Dimensions must be positive metres.');
  if(wastage<0||wastage>30) throw ArgumentError('Wastage must be 0–30%.');
  final volume=length*width*height, dry=volume*1.54*(1+wastage/100);
  final bags=dry*ratio.cement/ratio.total*1440/50;
  final sand=dry*ratio.sand/ratio.total*1600/1000;
  final ballast=dry*ratio.ballast/ratio.total*1500/1000;
  final stones=kind==ElementKind.wall?(length*height*50).ceil():0;
  final cost=bags*(rates['Cement bag']??850)+sand*(rates['Sand tonne']??1800)+ballast*(rates['Ballast tonne']??2200)+stones*(rates['Quarry stone']??35);
  return TakeoffResult(volume,dry,bags,sand,ballast,stones,cost);
 }
 static const assumptions='Indicative planning estimate: dry-volume factor 1.54; cement density 1,440 kg/m³; sand 1,600 kg/m³; ballast 1,500 kg/m³; cement bags 50 kg. Masonry count assumes 50 nominal units/m². Confirm drawings, actual block dimensions, specified grade, moisture/bulking and supplier payload before ordering. This is not structural design advice.';
}
