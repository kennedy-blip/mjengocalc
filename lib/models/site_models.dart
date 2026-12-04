class Delivery {
 Delivery({required this.item,required this.quantity,required this.unit,required this.supplier,required this.note,required this.phase,required this.date});
 final String item,unit,supplier,note,phase,date; final double quantity;
 Map<String,dynamic> toJson()=>{'item':item,'quantity':quantity,'unit':unit,'supplier':supplier,'note':note,'phase':phase,'date':date};
 factory Delivery.fromJson(Map<String,dynamic> j)=>Delivery(item:j['item'],quantity:(j['quantity'] as num).toDouble(),unit:j['unit'],supplier:j['supplier'],note:j['note'],phase:j['phase'],date:j['date']);
}
class WorkerEntry {
 WorkerEntry({required this.name,required this.role,required this.days,required this.rate,required this.paid,required this.method,required this.date});
 final String name,role,method,date; final double days,rate,paid;
 double get earned=>days*rate; double get balance=>(earned-paid).clamp(0,double.infinity).toDouble();
 String get status=>paid==0?'Due':balance>0?'Partial':'Paid';
 Map<String,dynamic> toJson()=>{'name':name,'role':role,'days':days,'rate':rate,'paid':paid,'method':method,'date':date};
 factory WorkerEntry.fromJson(Map<String,dynamic> j)=>WorkerEntry(name:j['name'],role:j['role'],days:(j['days'] as num).toDouble(),rate:(j['rate'] as num).toDouble(),paid:(j['paid'] as num).toDouble(),method:j['method'],date:j['date']);
}
