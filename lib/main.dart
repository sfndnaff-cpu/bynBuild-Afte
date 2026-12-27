
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NationGame());

const green = Color(0xFF16865B);
const bg = Color(0xFFF3F6F4);
const months = ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];

class NationGame extends StatelessWidget {
  const NationGame({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'محاكاة الدول',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: green), scaffoldBackgroundColor: bg,
      useMaterial3: true, fontFamily: 'Roboto'),
    home: const Directionality(textDirection: TextDirection.rtl, child: GameHome()));
}

class Building {
  final String type;
  Building(this.type);
  Map<String,dynamic> toJson()=>{'type':type};
  factory Building.fromJson(Map<String,dynamic> j)=>Building(j['type'] as String);
}
class City {
  String name; int population; String race; String owner; List<Building> buildings;
  City(this.name,this.population,this.race,this.owner,[List<Building>? b]):buildings=b??[];
  Map<String,dynamic> toJson()=>{'name':name,'population':population,'race':race,'owner':owner,'buildings':buildings.map((e)=>e.toJson()).toList()};
  factory City.fromJson(Map<String,dynamic> j)=>City(j['name'],j['population'],j['race'],j['owner'],(j['buildings'] as List).map((e)=>Building.fromJson(Map<String,dynamic>.from(e))).toList());
}
class Nation {
  String name, leader, party; int money, food, oil, cement, iron, wood, weapons, ammo, soldiers, quality, happiness, stability, unemployment, tax, corruption, support, oilProd, foodProd;
  int gdp; List<City> cities; Map<String,int> relations; Set<String> wars, trade; Map<String,int> warScore;
  Nation(this.name,this.leader,this.party,this.money,this.cities,{this.food=500,this.oil=100,this.cement=250,this.iron=180,this.wood=180,this.weapons=50,this.ammo=150,this.soldiers=25000,this.quality=5,this.happiness=60,this.stability=65,this.unemployment=18,this.tax=20,this.corruption=20,this.support=55,this.oilProd=20,this.foodProd=35,this.gdp=25000000000})
    : relations={},wars={},trade={},warScore={};
  int get population=>cities.fold(0,(a,c)=>a+c.population);
  int get armyPower=>soldiers+weapons*20+ammo*2+quality*500;
  Map<String,dynamic> toJson()=>{'name':name,'leader':leader,'party':party,'money':money,'food':food,'oil':oil,'cement':cement,'iron':iron,'wood':wood,'weapons':weapons,'ammo':ammo,'soldiers':soldiers,'quality':quality,'happiness':happiness,'stability':stability,'unemployment':unemployment,'tax':tax,'corruption':corruption,'support':support,'oilProd':oilProd,'foodProd':foodProd,'gdp':gdp,'cities':cities.map((e)=>e.toJson()).toList(),'relations':relations,'wars':wars.toList(),'trade':trade.toList(),'warScore':warScore};
  factory Nation.fromJson(Map<String,dynamic> j) {
    final n=Nation(j['name'],j['leader'],j['party'],j['money'],(j['cities'] as List).map((e)=>City.fromJson(Map<String,dynamic>.from(e))).toList(),
      food:j['food'],oil:j['oil'],cement:j['cement'],iron:j['iron'],wood:j['wood'],weapons:j['weapons'],ammo:j['ammo'],soldiers:j['soldiers'],quality:j['quality'],happiness:j['happiness'],stability:j['stability'],unemployment:j['unemployment'],tax:j['tax'],corruption:j['corruption'],support:j['support'],oilProd:j['oilProd'],foodProd:j['foodProd'],gdp:j['gdp']);
    n.relations=Map<String,int>.from(j['relations']); n.wars=Set<String>.from(j['wars']); n.trade=Set<String>.from(j['trade']); n.warScore=Map<String,int>.from(j['warScore']); return n;
  }
}
class GameState {
  int year=2026, month=0, oilPrice=70; String player=''; List<Nation> nations=[]; List<String> reports=[];
  Map<String,dynamic> toJson()=>{'year':year,'month':month,'oilPrice':oilPrice,'player':player,'nations':nations.map((e)=>e.toJson()).toList(),'reports':reports};
  factory GameState.fromJson(Map<String,dynamic> j){final s=GameState();s.year=j['year'];s.month=j['month'];s.oilPrice=j['oilPrice'];s.player=j['player'];s.nations=(j['nations'] as List).map((e)=>Nation.fromJson(Map<String,dynamic>.from(e))).toList();s.reports=List<String>.from(j['reports']);return s;}
  Nation get me=>nations.firstWhere((e)=>e.name==player);
  Nation? byName(String n){for(final x in nations){if(x.name==n)return x;}return null;}
}

final specs = <Map<String,dynamic>>[
 {'n':'ليبيا','l':'محمد المنفي','p':'المجلس الرئاسي','m':8000,'c':[ ['طرابلس',1200000,'عرب'],['بنغازي',800000,'عرب'],['مصراتة',600000,'عرب'],['سبها',150000,'عرب وطوارق وتبو'] ],'oil':260,'op':65,'food':450,'fp':30,'army':30000},
 {'n':'مصر','l':'عبد الفتاح السيسي','p':'مستقبل وطن','m':20000,'c':[['القاهرة',10000000,'عرب'],['الجيزة',9000000,'عرب'],['الإسكندرية',5500000,'عرب'],['أسوان',1500000,'عرب']],'oil':180,'op':35,'food':1800,'fp':250,'army':180000},
 {'n':'الجزائر','l':'عبد المجيد تبون','p':'جبهة التحرير الوطني','m':12000,'c':[['الجزائر العاصمة',3000000,'عرب وأمازيغ'],['وهران',1500000,'عرب وأمازيغ'],['قسنطينة',1000000,'عرب وأمازيغ']],'oil':320,'op':80,'food':650,'fp':80,'army':90000},
 {'n':'المغرب','l':'محمد السادس','p':'ملكية دستورية','m':9000,'c':[['الدار البيضاء',3700000,'عرب وأمازيغ'],['الرباط',1800000,'عرب وأمازيغ'],['مراكش',1500000,'عرب وأمازيغ']],'oil':90,'op':10,'food':550,'fp':75,'army':60000},
 {'n':'تونس','l':'قيس سعيد','p':'مستقل','m':4000,'c':[['تونس العاصمة',2400000,'عرب'],['صفاقس',1000000,'عرب']],'oil':65,'op':8,'food':300,'fp':35,'army':35000},
 {'n':'السودان','l':'عبد الفتاح البرهان','p':'مجلس السيادة','m':2500,'c':[['الخرطوم',6000000,'عرب'],['أم درمان',2500000,'عرب'],['بورتسودان',500000,'عرب']],'oil':100,'op':15,'food':550,'fp':90,'army':50000},
 {'n':'السعودية','l':'سلمان بن عبد العزيز','p':'آل سعود','m':50000,'c':[['الرياض',7600000,'عرب'],['جدة',4700000,'عرب'],['الدمام',1400000,'عرب']],'oil':900,'op':220,'food':1300,'fp':130,'army':150000},
 {'n':'العراق','l':'عبد اللطيف رشيد','p':'مستقل','m':10000,'c':[['بغداد',8000000,'عرب'],['الموصل',1700000,'عرب'],['أربيل',1600000,'كرد وعرب'],['البصرة',1500000,'عرب']],'oil':300,'op':70,'food':850,'fp':100,'army':120000},
 {'n':'سوريا','l':'أحمد الشرع','p':'الحكومة الانتقالية','m':3000,'c':[['دمشق',2100000,'عرب'],['حلب',2100000,'عرب'],['حمص',800000,'عرب']],'oil':45,'op':5,'food':250,'fp':25,'army':45000},
 {'n':'الأردن','l':'عبد الله الثاني','p':'ملكية هاشمية','m':3500,'c':[['عمان',4000000,'عرب'],['إربد',2000000,'عرب']],'oil':30,'op':2,'food':300,'fp':30,'army':45000},
];
Nation makeNation(Map<String,dynamic> x)=>Nation(x['n'],x['l'],x['p'],x['m'],(x['c'] as List).map((c)=>City(c[0],c[1],c[2],x['n'])).toList(),oil:x['oil'],oilProd:x['op'],food:x['food'],foodProd:x['fp'],soldiers:x['army'],cement:180,iron:160,wood:160,weapons:45,ammo:130,quality:5,happiness:58,stability:62,unemployment:18,tax:20,corruption:22,support:54,gdp:x['m']*10000000+1000000000);
const buildings=<String,Map<String,int>>{
 'مصنع الأسلحة':{'money':800,'cement':60,'wood':20,'iron':80,'weapons':8,'ironUse':10},
 'مصنع الذخيرة':{'money':500,'cement':40,'wood':15,'iron':50,'ammo':30,'ironUse':5},
 'منجم الحديد':{'money':400,'cement':30,'wood':40,'iron':10,'ironProd':30},
 'مصنع الإسمنت':{'money':450,'cement':20,'wood':25,'iron':30,'cementProd':40},
 'منشرة الخشب':{'money':300,'cement':20,'wood':10,'iron':15,'woodProd':30},
 'المزرعة':{'money':350,'cement':25,'wood':35,'iron':10,'foodProd':80},
 'بئر النفط':{'money':900,'cement':50,'wood':20,'iron':60,'oilProd':30},
 'المستشفى':{'money':600,'cement':70,'wood':25,'iron':30,'happy':1},
 'المدرسة':{'money':300,'cement':50,'wood':30,'iron':10,'support':1},
 'الثكنة العسكرية':{'money':550,'cement':60,'wood':30,'iron':40,'barracks':1},
 'الميناء التجاري':{'money':1000,'cement':90,'wood':40,'iron':70,'income':80},
 'محطة الكهرباء':{'money':700,'cement':65,'wood':20,'iron':55,'stability':1},
};
int clamp(int v)=>v.clamp(0,100).toInt();
class GameHome extends StatefulWidget { const GameHome({super.key}); @override State<GameHome> createState()=>_GameHomeState(); }
class _GameHomeState extends State<GameHome> {
 GameState? game; int tab=0; String? selectedCity, selectedNation; String search=''; bool dark=false; bool busy=false; String? eventTitle,eventA,eventB; int eventKind=0; final rng=Random();
 @override void initState(){super.initState();_load();}
 Future<void> _load() async {final p=await SharedPreferences.getInstance();final raw=p.getString('save');if(raw!=null){try{game=GameState.fromJson(Map<String,dynamic>.from((const JsonDecoder()).convert(raw)));}catch(_){game=null;}}if(mounted)setState((){});}
 Future<void> save() async {if(game==null)return;final p=await SharedPreferences.getInstance();await p.setString('save',const JsonEncoder().convert(game!.toJson()));_msg('تم حفظ اللعبة');}
 void _msg(String s){if(!mounted)return;ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(s)));}
 void start(String name){final s=GameState();s.player=name;s.nations=specs.map(makeNation).toList();for(final n in s.nations){if(n.name!=name){n.relations[name]=((n.name.hashCode+name.hashCode)%81)-40; n.relations[name]=n.relations[name]!.clamp(-50,50).toInt();}}for(final n in s.nations){if(n.name!=name)n.relations[name]=((n.name.length*7+name.length*3)%61)-30;}game=s;tab=0;selectedNation=null;selectedCity=null;save();setState((){});}
 Nation get me=>game!.me;
 void change(Nation n,String key,int delta){switch(key){case'money':n.money+=delta;break;case'food':n.food+=delta;break;case'oil':n.oil+=delta;break;case'cement':n.cement+=delta;break;case'iron':n.iron+=delta;break;case'wood':n.wood+=delta;break;case'weapons':n.weapons=max(0,n.weapons+delta);break;case'ammo':n.ammo=max(0,n.ammo+delta);break;}}
 bool pay(int amount){if(me.money<amount){_msg('المال غير كافٍ: تحتاج $amount');return false;}me.money-=amount;return true;}
 void action(String id,{String? arg}){if(game==null)return;final n=me;setState((){switch(id){
 'sell':if(n.oil<20){_msg('تحتاج إلى 20 نفطًا');return;}n.oil-=20;n.money+=game!.oilPrice*10;break;
 'food':if(pay(300))n.food+=150;break;
 'cement':if(pay(250))n.cement+=80;break;
 'iron':if(pay(250))n.iron+=80;break;
 'wood':if(pay(250))n.wood+=80;break;
  'jobs':if(pay(500)){n.unemployment=max(2,n.unemployment-3);n.happiness=clamp(n.happiness+3);}break;
 'farm':if(pay(600))n.foodProd+=10;break;
 'loan':n.money+=2000;n.corruption=clamp(n.corruption+2);n.stability=clamp(n.stability-2);break;
  'recruit':if(n.food<50){_msg('الغذاء غير كافٍ');return;}if(pay(300)){n.food-=50;n.soldiers+=5000;}break;
 'train':if(n.quality>=10){_msg('جودة الجيش وصلت إلى الحد الأعلى');return;}if(pay(250))n.quality++;break;
  'buyarms':if(pay(400)){n.weapons+=30;n.ammo+=60;}break;
 'makeweapons':if(!hasBuilding('مصنع الأسلحة')){_msg('ابنِ مصنع أسلحة أولًا');return;}if(n.iron<30){_msg('الحديد غير كافٍ');return;}n.iron-=30;n.weapons+=25;break;
 'makeammo':if(!hasBuilding('مصنع الذخيرة')){_msg('ابنِ مصنع ذخيرة أولًا');return;}if(n.iron<15){_msg('الحديد غير كافٍ');return;}n.iron-=15;n.ammo+=80;break;
 'disband':n.soldiers=max(0,n.soldiers-5000);n.money+=100;n.unemployment=min(45,n.unemployment+1);break;
  'media':if(pay(300)){n.support=clamp(n.support+6);n.happiness=clamp(n.happiness+3);}break;
  'anticorruption':if(pay(200)){n.corruption=clamp(n.corruption-8);n.stability=clamp(n.stability+3);n.support=clamp(n.support+2);}break;
  'election':if(pay(300)){if(n.support>=45){n.support=clamp(n.support+5);n.stability=clamp(n.stability+4);}else{n.party='حكومة جديدة';n.support=50;n.happiness=clamp(n.happiness-3);}}break;
 'diplomacy':_diplomacy(arg??'','improve');break;
 'trade':_diplomacy(arg??'','trade');break;
 'opposition':_diplomacy(arg??'','opposition');break;
 'war':_diplomacy(arg??'','war');break;
 'peace':_diplomacy(arg??'','peace');break;
 'recoverArmy':_recover(arg??'',true);break;
  'recoverTalk':_recover(arg??'',false);break;
 }});save();}
 bool hasBuilding(String type)=>me.cities.any((c)=>c.owner==me.name&&c.buildings.any((b)=>b.type==type));
 void _diplomacy(String name,String op){final e=game!.byName(name);if(e==null)return;final rel=e.relations[me.name]??0;
 if(op=='improve'){if(pay(250))e.relations[me.name]=(rel+12).clamp(-100,100).toInt();}
 if(op=='trade'){if(e.trade.contains(me.name)){_msg('الاتفاق التجاري موجود بالفعل');return;}if(rel<0){_msg('تحتاج إلى علاقة صفر أو أكثر');return;}if(pay(200))e.trade.add(me.name);}
 if(op=='opposition'){if(pay(400)){e.stability=clamp(e.stability-8);e.happiness=clamp(e.happiness-4);e.relations[me.name]=(rel-15).clamp(-100,100).toInt();}}
 if(op=='war'){if(e.wars.contains(me.name))return;e.wars.add(me.name);e.warScore[me.name]=0;e.trade.remove(me.name);e.relations[me.name]=-60;me.wars.add(e.name);me.warScore[e.name]=0;me.trade.remove(e.name);}
 if(op=='peace'){if(!e.wars.contains(me.name))return;final score=e.warScore[me.name]??0;if(score<0&&!pay(500))return;e.wars.remove(me.name);me.wars.remove(e.name);e.warScore.remove(me.name);me.warScore.remove(e.name);e.relations[me.name]=-20;}
 }
 void _recover(String cityName,bool military){final c=me.cities.where((x)=>x.name==cityName).firstOrNull;if(c==null)return;if(military){if(me.soldiers<3000||me.weapons<20||me.ammo<50){_msg('تحتاج 3000 جندي و20 سلاحًا و50 ذخيرة');return;}me.soldiers=max(0,me.soldiers-1500);me.weapons-=20;me.ammo-=50;if(rng.nextInt(100)<70){c.owner=me.name;me.stability=clamp(me.stability+4);_msg('نجحت الحملة العسكرية واستعدت المدينة');}else{me.stability=clamp(me.stability-4);_msg('فشلت الحملة العسكرية');}}else{if(!pay(600))return;if(rng.nextInt(100)<60){c.owner=me.name;me.happiness=clamp(me.happiness+3);_msg('نجح التفاوض واستعدت المدينة');}else{me.stability=clamp(me.stability-2);_msg('فشل التفاوض');}}}
 void build(String cityName,String type){final c=me.cities.firstWhere((x)=>x.name==cityName);final cost=buildings[type]!;if(c.owner!=me.name){_msg('لا يمكنك البناء في مدينة خارج سيطرتك');return;}if(me.money<cost['money']!||me.cement<cost['cement']!||me.wood<cost['wood']!||me.iron<cost['iron']!){_msg('الموارد غير كافية لبناء $type');return;}setState((){me.money-=cost['money']!;me.cement-=cost['cement']!;me.wood-=cost['wood']!;me.iron-=cost['iron']!;c.buildings.add(Building(type));me.unemployment=max(2,me.unemployment-1);});save();}
 void demolish(String cityName,int index){final c=me.cities.firstWhere((x)=>x.name==cityName);final b=c.buildings[index];me.money+=(buildings[b.type]!['money']!/2).floor();c.buildings.removeAt(index);save();setState((){});}
 void nextMonth(){final n=me;final populationUnits=n.population~/100000;final taxIncome=populationUnits*n.tax~/4;final tradeIncome=n.nationsTradeIncome(game!);final portIncome=n.cities.where((c)=>c.owner==n.name).fold(0,(a,c)=>a+c.buildings.where((b)=>b.type=='الميناء التجاري').length*80);
 final maintenance=n.population~/100000*2+n.soldiers~/200+n.cities.fold(0,(a,c)=>a+c.buildings.length*15)+n.corruption*2;
 final income=taxIncome+tradeIncome+portIncome;n.money+=income-maintenance;addReport('دخل الشهر $income ومصاريفه $maintenance.');
 int ironProd=0,cementProd=0,woodProd=0,foodProd=n.foodProd,oilProd=n.oilProd;
 for(final c in n.cities.where((c)=>c.owner==n.name)){for(final b in c.buildings){final x=buildings[b.type]!;ironProd+=x['ironProd']??0;cementProd+=x['cementProd']??0;woodProd+=x['woodProd']??0;foodProd+=x['foodProd']??0;oilProd+=x['oilProd']??0;n.happiness=clamp(n.happiness+(x['happy']??0));n.support=clamp(n.support+(x['support']??0));n.stability=clamp(n.stability+(x['stability']??0));if((x['barracks']??0)>0&&n.quality<10&&rng.nextBool())n.quality++;if((x['ironUse']??0)>0&&n.iron>=x['ironUse']!){n.iron-=x['ironUse']!;if(b.type=='مصنع الأسلحة')n.weapons+=8;else n.ammo+=30;}}}
 n.iron+=ironProd;n.cement+=cementProd;n.wood+=woodProd;n.oil+=oilProd;n.food+=foodProd;
 final consumption=n.population~/200000+10;n.food-=consumption;if(n.food<0){n.food=0;n.happiness=clamp(n.happiness-6);n.stability=clamp(n.stability-5);addReport('حدث نقص في الغذاء وتراجعت السعادة والاستقرار.');}
 final target=(22-n.cities.fold(0,(a,c)=>a+c.buildings.length)-(n.money>0?2:0)).clamp(3,40).toInt();if(n.unemployment<target)n.unemployment++;else if(n.unemployment>target)n.unemployment--;if(n.tax>25)n.unemployment++;n.unemployment=n.unemployment.clamp(2,45).toInt();
 if(n.unemployment>20)n.happiness=clamp(n.happiness-2);if(n.unemployment<10)n.happiness=clamp(n.happiness+1);if(n.tax>28)n.happiness=clamp(n.happiness-2);
 if(n.happiness<40)n.stability=clamp(n.stability-2);if(n.happiness>65)n.stability=clamp(n.stability+1);if(n.wars.isNotEmpty)n.stability=clamp(n.stability-1);
 n.support=clamp(n.support+(n.happiness>=55?1:-1));n.corruption=clamp(n.corruption+rng.nextInt(3)-1);
 final growth=((n.happiness-50)/5000+(n.stability-50)/10000);n.gdp=max(1000000000,(n.gdp*(1+growth)).round());
 for(final e in game!.nations.where((e)=>e.name!=n.name)){e.money+=rng.nextInt(400)-100;e.soldiers=max(5000,e.soldiers+rng.nextInt(2000)-500);e.stability=clamp(e.stability+rng.nextInt(3)-1);e.food=max(0,e.food+e.foodProd-30);e.oil+=e.oilProd;}
 for(final enemyName in n.wars.toList()){final e=game!.byName(enemyName);if(e==null)continue;n.soldiers=max(0,n.soldiers-(500+rng.nextInt(2000)));e.soldiers=max(0,e.soldiers-(500+rng.nextInt(2000)));n.weapons=max(0,n.weapons-5);n.ammo=max(0,n.ammo-40);final luck=rng.nextInt(100);final score=n.armyPower+(luck-50)*1000>=e.armyPower?12:-12;n.warScore[enemyName]=(n.warScore[enemyName]??0)+score;e.warScore[n.name]=n.warScore[enemyName]!;if(n.warScore[enemyName]!>=100){n.money+=3000;n.wars.remove(enemyName);e.wars.remove(n.name);n.warScore.remove(enemyName);e.warScore.remove(n.name);e.relations[n.name]=-60;addReport('انتصرت في الحرب ضد $enemyName وكسبت 3000 مال.');}else if(n.warScore[enemyName]!<=-100){n.money-=3000;n.wars.remove(enemyName);e.wars.remove(n.name);n.warScore.remove(enemyName);e.warScore.remove(n.name);e.relations[n.name]=-60;addReport('خسرت الحرب ضد $enemyName ودفعت 3000 مال.');}}
 if(n.stability<35&&n.cities.where((c)=>c.owner==n.name).length>1&&rng.nextInt(100)<35){final choices=n.cities.where((c)=>c.owner==n.name).skip(1).toList();if(choices.isNotEmpty){choices[rng.nextInt(choices.length)].owner='انفصاليون';n.stability=clamp(n.stability-5);addReport('سيطر الانفصاليون على إحدى المدن.');}}
 game!.month++;if(game!.month>=12){game!.month=0;game!.year++;}game!.oilPrice=(game!.oilPrice+rng.nextInt(17)-8).clamp(40,120).toInt();
 if(game!.month==0&&game!.year%4==0){if(n.support>=45)n.stability=clamp(n.stability+4);else{n.party='حكومة جديدة';n.support=50;n.happiness=clamp(n.happiness-3);}addReport('أُجريت الانتخابات الدورية.');}
 if(rng.nextInt(100)<65)_showEvent();save();setState((){});
 }
 void addReport(String s){game!.reports.insert(0,'${months[game!.month]} ${game!.year}: $s');if(game!.reports.length>100)game!.reports.removeLast();}
 void _showEvent(){eventKind=rng.nextInt(6);const names=['ارتفاع سعر النفط','احتجاجات في الشوارع','اكتشاف معادن','أزمة غذاء','مبادرة دبلوماسية','عاصفة تؤثر في الإنتاج'];const a=['بيع الاحتياطي','دعم الشعب','استثمار الاكتشاف','شراء الغذاء','تمويل المبادرة','إصلاح الأضرار'];const b=['الاحتفاظ بالنفط','عدم التدخل','ترك المعادن','ترشيد الاستهلاك','رفض المبادرة','تجاوز العاصفة'];eventTitle=names[eventKind];eventA=a[eventKind];eventB=b[eventKind];showDialog(context:context,barrierDismissible:false,builder:(ctx)=>AlertDialog(title:Text(eventTitle!),content:Text(_eventDescription()),actions:[TextButton(onPressed:(){_applyEvent(true);Navigator.pop(ctx);},child:Text(eventA!)),FilledButton(onPressed:(){_applyEvent(false);Navigator.pop(ctx);},child:Text(eventB!))]));}
 String _eventDescription()=>['ارتفع سعر النفط العالمي. اختر التصرف المناسب.','خرجت احتجاجات في الشوارع. اختر طريقة التعامل معها.','ظهرت مؤشرات على اكتشاف موارد معدنية.','تراجع مخزون الغذاء وأصبحت الإمدادات تحت الضغط.','ظهرت فرصة لفتح قناة تعاون مع دولة أخرى.','تسببت عاصفة في اضطراب بعض الأنشطة الاقتصادية.'][eventKind];
 void _applyEvent(bool first){final n=me;switch(eventKind){case 0:if(first){if(n.oil>=20){n.oil-=20;n.money+=900;}else n.money+=200;}else n.stability=clamp(n.stability+2);break;
 case 1:if(first){n.money-=400;n.happiness=clamp(n.happiness+8);n.stability=clamp(n.stability+5);}else{n.stability=clamp(n.stability-3);n.money+=150;}break;
 case 2:if(first){n.iron+=100;n.money-=200;}else{n.stability=clamp(n.stability+2);}break;
 case 3:if(first){n.money-=300;n.food+=100;}else{n.happiness=clamp(n.happiness-3);n.food+=30;}break;
 case 4:if(first){n.money-=250;n.relations.updateAll((k,v)=>(v+3).clamp(-100,100).toInt());}else{n.stability=clamp(n.stability+1);}break;
 case 5:if(first){n.money-=250;n.oilProd=max(0,n.oilProd-2);}else{n.food-=40;n.stability=clamp(n.stability-1);}break;}addReport('حدث: $eventTitle — ${first?eventA:eventB}.');save();setState((){});}
 Widget _card(Widget child)=>Card(elevation:0,color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:BorderSide(color:Colors.black.withOpacity(.05))),child:Padding(padding:const EdgeInsets.all(14),child:child));
 Widget _metric(String title,String value,{IconData icon=Icons.circle_outlined})=>_card(Row(children:[Icon(icon,color:green),const SizedBox(width:9),Expanded(child:Text(title)),Text(value,style:const TextStyle(fontWeight:FontWeight.bold))]));
 Widget _button(String title,VoidCallback fn,{IconData? icon})=>FilledButton.tonalIcon(onPressed:fn,icon:Icon(icon??Icons.bolt),label:Text(title),style:FilledButton.styleFrom(padding:const EdgeInsets.symmetric(horizontal:12,vertical:12)));
 Widget _bar(String title,int value,Color color){return Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(title)),Text('$value%')]),const SizedBox(height:5),ClipRRect(borderRadius:BorderRadius.circular(8),child:LinearProgressIndicator(value:value/100,minHeight:8,color:color,backgroundColor:color.withOpacity(.12)))]));}
 @override Widget build(BuildContext context){if(game==null)return _selection();final n=me;final pages=[_home(),_map(),_economy(),_army(),_politics()];return Scaffold(appBar:AppBar(title:Text('${n.name} • ${months[game!.month]} ${game!.year}'),actions:[const Padding(padding:EdgeInsets.only(top:18),child:Text('1.0  ')),IconButton(onPressed:save,icon:const Icon(Icons.save_outlined),tooltip:'حفظ سريع')]),body:Column(children:[SizedBox(height:65,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:8),children:[_resource('المال',n.money,'money'),_resource('الغذاء',n.food,'food'),_resource('النفط',n.oil,'oil'),_resource('الإسمنت',n.cement,'cement'),_resource('الحديد',n.iron,'iron'),_resource('الخشب',n.wood,'wood'),_resource('الأسلحة',n.weapons,'weapons'),_resource('الذخيرة',n.ammo,'ammo') ])),Expanded(child:IndexedStack(index:tab,children:pages))]),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),label:'الرئيسية'),NavigationDestination(icon:Icon(Icons.map_outlined),label:'الخريطة'),NavigationDestination(icon:Icon(Icons.account_balance_outlined),label:'الاقتصاد'),NavigationDestination(icon:Icon(Icons.shield_outlined),label:'الجيش'),NavigationDestination(icon:Icon(Icons.policy_outlined),label:'السياسة') ]));}
 Widget _resource(String title,int value,String key)=>Padding(padding:const EdgeInsets.symmetric(horizontal:4,vertical:8),child:ActionChip(label:Text('$title: $value'),onPressed:()=>showDialog(context:context,builder:(c)=>AlertDialog(title:Text(title),content:Text('الكمية الحالية: $value\\nتتغير هذه الموارد بالإنتاج والبناء والتجارة والحرب.'),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('حسنًا'))]))));
 Widget _selection(){return Scaffold(body:SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[const SizedBox(height:18),const Icon(Icons.public,color:green,size:58),const SizedBox(height:12),const Text('اختر دولتك',textAlign:TextAlign.center,style:TextStyle(fontSize:27,fontWeight:FontWeight.bold)),const Text('احكم دولتك شهرًا بعد شهر بلا نهاية',textAlign:TextAlign.center,style:TextStyle(color:Colors.black54)),const SizedBox(height:18),FutureBuilder<SharedPreferences>(future:SharedPreferences.getInstance(),builder:(c,s){if(s.data?.getString('save')==null)return const SizedBox.shrink();return Padding(padding:const EdgeInsets.only(bottom:12),child:FilledButton.icon(onPressed:()=>_load(),icon:const Icon(Icons.play_arrow),label:const Text('متابعة الحفظة')));}),...specs.map((x)=>_card(Row(children:[CircleAvatar(backgroundColor:green,child:Text((x['n'] as String).substring(0,1),style:const TextStyle(color:Colors.white))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(x['n'],style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17)),Text('${x['l']} • ${x['p']}'),Text('السكان: ${_fmt((x['c'] as List).fold<int>(0,(a,c)=>a+c[1] as int))} • المال: ${x['m']}') ])),FilledButton(onPressed:()=>start(x['n']),child:const Text('العب'))])) ,const SizedBox(height:16),const Center(child:Text('الإصدار 1.0'))])));}
 String _fmt(int v)=>v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'),(m)=>'${m[1]},');
 Widget _home(){final n=me;return ListView(padding:const EdgeInsets.all(12),children:[_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(n.name,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),Text('الحاكم: ${n.leader} • ${n.party} • الإسلام'),Text('السكان: ${_fmt(n.population)}'),Text('الناتج المحلي: ${_fmt(n.gdp)}'),const SizedBox(height:10),_bar('السعادة',n.happiness,Colors.orange),_bar('الاستقرار',n.stability,green),_bar('دعم الحزب',n.support,Colors.blue),_bar('الفساد',n.corruption,Colors.red),Text('البطالة: ${n.unemployment}%') ])),if(n.food<100)_card(const Text('⚠️ الغذاء منخفض، راجع الإنتاج أو اشترِ الغذاء.',style:TextStyle(color:Colors.deepOrange))),if(n.stability<35)_card(const Text('🚨 خطر الانفصاليين مرتفع.',style:TextStyle(color:Colors.red))),if(n.money<0)_button('قرض طارئ +2000',()=>action('loan'),icon:Icons.account_balance),SizedBox(height:8),SizedBox(height:54,child:FilledButton.icon(onPressed:nextMonth,icon:const Icon(Icons.skip_next),label:const Text('الشهر التالي',style:TextStyle(fontSize:18)))),const SizedBox(height:12),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:3,childAspectRatio:1.55,children:[('الخريطة',Icons.map,1),('المدن',Icons.location_city,5),('الدبلوماسية',Icons.handshake,6),('التقارير',Icons.article,7),('الحفظ',Icons.save,8),('الإعدادات',Icons.settings,9)].map((e)=>Padding(padding:const EdgeInsets.all(3),child:OutlinedButton(onPressed:()=>_openExtra(e.$3),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(e.$2),Text(e.$1)])))).toList()),const Text('أحدث التقارير',style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),...game!.reports.take(5).map((r)=>_card(Text(r))) ]);}
 void _openExtra(int index){if(index==1){setState(()=>tab=1);return;}Navigator.push(context,MaterialPageRoute(builder:(_)=>Directionality(textDirection:TextDirection.rtl,child:Scaffold(appBar:AppBar(title:Text(['','','','','','المدن','','التقارير','الحفظ','الإعدادات'][index]),leading:IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.arrow_back))),body:index==5?_cities():index==6?_diplomacyPage():index==7?_reports():index==8?_savePage():_settings()))));}
 Widget _map(){final names=['المغرب','الجزائر','تونس','ليبيا','مصر','السودان','السعودية','الأردن','سوريا','العراق'];final coords=[Offset(.12,.48),Offset(.29,.48),Offset(.40,.30),Offset(.51,.48),Offset(.67,.48),Offset(.65,.76),Offset(.80,.65),Offset(.79,.38),Offset(.78,.25),Offset(.94,.36)];return ListView(padding:const EdgeInsets.all(12),children:[_card(Column(children:[Container(height:300,decoration:BoxDecoration(color:dark?const Color(0xFF12354A):const Color(0xFFB9E4F0),borderRadius:BorderRadius.circular(16)),child:LayoutBuilder(builder:(ctx,box)=>Stack(children:[Positioned.fill(child:CustomPaint(painter:MapPainter(dark))),...List.generate(names.length,(i){final x=game!.byName(names[i]);final active=selectedNation==names[i];final color=active?Colors.orange:x?.wars.contains(me.name)==true?Colors.red:x?.name==me.name?green:Colors.blueGrey;return Positioned(left:coords[i].dx*box.maxWidth-27,top:coords[i].dy*box.maxHeight-18,child:GestureDetector(onTap:()=>setState(()=>selectedNation=names[i]),child:Column(children:[CircleAvatar(radius:14,backgroundColor:color),Text(names[i],style:TextStyle(fontSize:11,color:dark?Colors.white:Colors.black,fontWeight:FontWeight.bold))])));})]))),const SizedBox(height:10),SwitchListTile(title:const Text('الوضع الليلي'),value:dark,onChanged:(v)=>setState(()=>dark=v))])),if(selectedNation!=null&&selectedNation!=me.name)_nationCard(selectedNation!),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('مدنك',style:TextStyle(fontWeight:FontWeight.bold)),...me.cities.map((c)=>ListTile(title:Text(c.name),trailing:Icon(Icons.circle,size:12,color:c.owner==me.name?green:Colors.red),subtitle:Text(c.owner==me.name?'تحت السيطرة':'خارج السيطرة')))]))]);}
 Widget _nationCard(String name){final e=game!.byName(name)!;final rel=e.relations[me.name]??0;return _card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.name,style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text('${e.leader} • ${e.party}'),Text('الجيش: ${e.soldiers} • الاستقرار: ${e.stability}% • العلاقة: $rel'),if(e.wars.contains(me.name))Text('نتيجة الحرب: ${e.warScore[me.name]??0}'),Wrap(spacing:6,children:[_button('تحسين العلاقات',()=>action('diplomacy',arg:name)),_button('اتفاق تجاري',()=>action('trade',arg:name)),_button('دعم المعارضة',()=>action('opposition',arg:name)),if(!e.wars.contains(me.name))_button('إعلان الحرب',()=>action('war',arg:name))else _button('طلب السلام',()=>action('peace',arg:name))]) ]));}
 Widget _economy()=>ListView(padding:const EdgeInsets.all(12),children:[_metric('المال','${me.money}',icon:Icons.payments),_metric('سعر النفط العالمي','${game!.oilPrice}'),_metric('إنتاج النفط الشهري','${me.oilProd}'),_metric('إنتاج الغذاء الشهري','${me.foodProd}'),_metric('البطالة','${me.unemployment}%'),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('الضريبة: ${me.tax}%'),Slider(value:me.tax.toDouble(),min:0,max:40,divisions:40,label:'${me.tax}%',onChanged:(v)=>setState(()=>me.tax=v.round()))])),Wrap(children:[_button('بيع 20 نفطًا',()=>action('sell')),_button('شراء غذاء',()=>action('food')),_button('شراء إسمنت',()=>action('cement')),_button('شراء حديد',()=>action('iron')),_button('شراء خشب',()=>action('wood')),_button('برنامج التشغيل',()=>action('jobs')),_button('استثمار زراعي',()=>action('farm'))])]);
 Widget _army()=>ListView(padding:const EdgeInsets.all(12),children:[_metric('عدد الجنود','${me.soldiers}',icon:Icons.groups),_metric('جودة الجيش','${me.quality}/10'),_metric('قوة الجيش','${me.armyPower}'),_metric('الأسلحة والذخيرة','${me.weapons} / ${me.ammo}'),Wrap(children:[_button('تجنيد 5000',()=>action('recruit')),_button('تدريب',()=>action('train')),_button('شراء أسلحة',()=>action('buyarms')),_button('تصنيع أسلحة',()=>action('makeweapons')),_button('تصنيع ذخيرة',()=>action('makeammo')),_button('تسريح 5000',()=>action('disband'))]),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('الحروب الحالية',style:TextStyle(fontWeight:FontWeight.bold)),if(me.wars.isEmpty)const Text('لا توجد حروب') else ...me.wars.map((w)=>Text('$w • النتيجة ${me.warScore[w]??0}'))]))]);
 Widget _politics()=>ListView(padding:const EdgeInsets.all(12),children:[_metric('الحاكم',me.leader),_metric('الحزب / النظام',me.party),_bar('دعم الحزب',me.support,Colors.blue),_bar('السعادة',me.happiness,Colors.orange),_bar('الاستقرار',me.stability,green),_bar('الفساد',me.corruption,Colors.red),Wrap(children:[_button('حملة إعلامية',()=>action('media')),_button('مكافحة الفساد',()=>action('anticorruption')),_button('انتخابات مبكرة',()=>action('election')),_button('برنامج التشغيل',()=>action('jobs'))])]);
 Widget _cities()=>ListView(padding:const EdgeInsets.all(12),children:me.cities.map((c)=>_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(c.name,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18)),Text('السكان: ${_fmt(c.population)} • الدين: الإسلام • العرق: ${c.race}'),Text('السيطرة: ${c.owner} • المباني: ${c.buildings.length}'),if(c.owner!=me.name)...[_button('حملة عسكرية',()=>action('recoverArmy',arg:c.name)),_button('التفاوض',()=>action('recoverTalk',arg:c.name))],Wrap(children:c.buildings.asMap().entries.map((e)=>InputChip(label:Text(e.value.type),onDeleted:()=>demolish(c.name,e.key))).toList()),if(c.owner==me.name)ExpansionTile(title:const Text('بناء مبنى'),children:buildings.keys.map((b)=>ListTile(title:Text('$b (${buildings[b]!['money']})'),subtitle:Text('إسمنت ${buildings[b]!['cement']} • خشب ${buildings[b]!['wood']} • حديد ${buildings[b]!['iron']}'),trailing:IconButton(icon:const Icon(Icons.add_circle,color:green),onPressed:()=>build(c.name,b)))).toList())]))).toList());
 Widget _diplomacyPage()=>StatefulBuilder(builder:(ctx,setLocal)=>ListView(padding:const EdgeInsets.all(12),children:[TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ابحث عن دولة',border:OutlineInputBorder()),onChanged:(v)=>setLocal(()=>search=v)),...game!.nations.where((e)=>e.name!=me.name&&e.name.contains(search)).map((e)=>_nationCard(e.name))]));
 Widget _reports()=>ListView(padding:const EdgeInsets.all(12),children:game!.reports.map((r)=>_card(Text(r))).toList());
 Widget _savePage()=>ListView(padding:const EdgeInsets.all(12),children:[_button('حفظ الآن',save),_button('حذف الحفظة والبدء من جديد',()async{final p=await SharedPreferences.getInstance();await p.remove('save');setState(()=>game=null);if(mounted)Navigator.pop(context);})]);
 Widget _settings()=>ListView(padding:const EdgeInsets.all(12),children:[SwitchListTile(title:const Text('الوضع الليلي للخريطة'),value:dark,onChanged:(v)=>setState(()=>dark=v)),const ListTile(title:Text('لعبة محاكاة الدول'),subtitle:Text('الإصدار 1.0 • تعمل دون اتصال'))]);
}
extension on Nation {int nationsTradeIncome(GameState s)=>s.nations.where((e)=>e.name!=name&&e.trade.contains(name)).length*120;}
class MapPainter extends CustomPainter {final bool dark;MapPainter(this.dark);@override void paint(Canvas canvas,Size s){final land=Paint()..color=dark?const Color(0xFF315B43):const Color(0xFFE5CF91);final edge=Paint()..color=(dark?Colors.white70:const Color(0xFF94794E))..style=PaintingStyle.stroke..strokeWidth=2;final p=Path()..moveTo(s.width*.05,s.height*.25)..lineTo(s.width*.35,s.height*.10)..lineTo(s.width*.55,s.height*.20)..lineTo(s.width*.75,s.height*.18)..lineTo(s.width*.95,s.height*.38)..lineTo(s.width*.82,s.height*.65)..lineTo(s.width*.63,s.height*.78)..lineTo(s.width*.45,s.height*.72)..lineTo(s.width*.28,s.height*.88)..lineTo(s.width*.12,s.height*.62)..close();canvas.drawPath(p,land);canvas.drawPath(p,edge);final grid=Paint()..color=(dark?Colors.white:Colors.blueGrey).withOpacity(.16)..strokeWidth=1;for(int i=1;i<6;i++){canvas.drawLine(Offset(0,s.height*i/6),Offset(s.width,s.height*i/6),grid);canvas.drawLine(Offset(s.width*i/6,0),Offset(s.width*i/6,s.height),grid);}}@override bool shouldRepaint(covariant MapPainter old)=>old.dark!=dark;}

extension FirstOrNullExt<E> on Iterable<E> { E? get firstOrNull => isEmpty ? null : first; }
