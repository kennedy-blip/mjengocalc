import 'package:flutter_test/flutter_test.dart';
import 'package:mjengocalc/qs/mix_engine.dart';
void main(){
 test('M15 slab yields positive quantities',(){
  final r=MixEngine.calculate(kind:ElementKind.slab,length:6,width:4,height:.15,ratio:MixRatio.values[1],wastage:5,rates:{});
  expect(r.volume,closeTo(3.6,.0001));expect(r.bags,greaterThan(0));expect(r.sandTonnes,greaterThan(0));expect(r.ballastTonnes,greaterThan(0));
 });
 test('rejects zero dimensions',()=>expect(()=>MixEngine.calculate(kind:ElementKind.slab,length:0,width:2,height:.1,ratio:MixRatio.values[1],wastage:5,rates:{}),throwsArgumentError));
}
