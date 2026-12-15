import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NourApp());
}

const lavender = Color(0xFF8966B5);
const paleLavender = Color(0xFFF0E9FA);

class NourApp extends StatefulWidget {
  const NourApp({super.key});
  @override
  State<NourApp> createState() => _NourAppState();
}

class _NourAppState extends State<NourApp> {
  ThemeMode themeMode = ThemeMode.light;
  String language = 'ar';

  void updateTheme(bool dark) =>
      setState(() => themeMode = dark ? ThemeMode.dark : ThemeMode.light);
  void updateLanguage(String value) => setState(() => language = value);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOUR',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: lavender,
            brightness: Brightness.light, surface: const Color(0xFFFBF9FE)),
        scaffoldBackgroundColor: const Color(0xFFFBF9FE),
        appBarTheme: const AppBarTheme(backgroundColor: paleLavender),
        cardTheme: CardThemeData(
          color: Colors.white, elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: lavender,
            brightness: Brightness.dark),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: NourHome(
        language: language,
        onLanguageChanged: updateLanguage,
        darkMode: themeMode == ThemeMode.dark,
        onThemeChanged: updateTheme,
      ),
    );
  }
}

class Habit {
  Habit({required this.id, required this.name, required this.category,
    this.done = false});
  final String id;
  String name;
  String category; // faith or daily
  bool done;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'category': category, 'done': done};

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
    id: json['id'], name: json['name'], category: json['category'],
    done: json['done'] ?? false,
  );
}

class Todo {
  Todo({required this.id, required this.title, this.done = false});
  final String id;
  String title;
  bool done;
  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'done': done};
  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'], title: json['title'], done: json['done'] ?? false);
}

class NourHome extends StatefulWidget {
  const NourHome({super.key, required this.language,
    required this.onLanguageChanged, required this.darkMode,
    required this.onThemeChanged});
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<NourHome> createState() => _NourHomeState();
}

class _NourHomeState extends State<NourHome> {
  int tab = 0;
  String filter = 'all';
  List<Habit> habits = [];
  List<Todo> todos = [];
  bool loading = true;

  static const Map<String, Map<String, String>> words = {
    'ar': {
      'hello':'مرحباً بكِ 🌷','subtitle':'خطوة صغيرة اليوم، إنجاز كبير غداً.',
      'today':'تقدم اليوم','habits':'عاداتي','tasks':'قائمة المهام',
      'all':'الكل','faith':'ديني','daily':'يومي','addHabit':'إضافة عادة',
      'addTask':'إضافة مهمة','nameHabit':'اسم العادة','nameTask':'اكتبي المهمة',
      'save':'حفظ','cancel':'إلغاء','home':'الرئيسية','stats':'إحصائياتي',
      'settings':'الإعدادات','completed':'مكتملة','remaining':'متبقية',
      'quote':'لا تبحثي عن الكمال، ابحثي عن الاستمرار.',
      'empty':'لا توجد عادات هنا بعد. أضيفي أول عادة!',
      'language':'اللغة','dark':'الوضع الليلي','delete':'حذف',
      'faithHint':'ديني','dailyHint':'يومي','total':'مجموع العادات',
      'taskProgress':'المهام المنجزة','reset':'إعادة تعيين إنجازات اليوم',
      'resetConfirm':'هل تريدين إعادة تعيين علامات الإنجاز؟',
      'yes':'نعم','no':'لا','chooseType':'نوع العادة',
      'saved':'يتم حفظ بياناتك على هذا الجهاز تلقائياً.',
    },
    'fr': {
      'hello':'Bonjour 🌷','subtitle':'Un petit pas aujourd’hui, un grand progrès demain.',
      'today':'Progrès du jour','habits':'Mes habitudes','tasks':'Mes tâches',
      'all':'Tout','faith':'Spirituel','daily':'Quotidien','addHabit':'Ajouter',
      'addTask':'Ajouter une tâche','nameHabit':"Nom de l’habitude",'nameTask':'Écrire une tâche',
      'save':'Enregistrer','cancel':'Annuler','home':'Accueil','stats':'Statistiques',
      'settings':'Paramètres','completed':'Terminées','remaining':'Restantes',
      'quote':'Ne cherche pas la perfection, cherche la constance.',
      'empty':'Aucune habitude. Ajoutez votre première habitude !',
      'language':'Langue','dark':'Mode sombre','delete':'Supprimer',
      'faithHint':'Spirituel','dailyHint':'Quotidien','total':'Total des habitudes',
      'taskProgress':'Tâches terminées','reset':'Réinitialiser les progrès du jour',
      'resetConfirm':'Réinitialiser les cases cochées ?','yes':'Oui','no':'Non',
      'chooseType':'Type d’habitude',
      'saved':'Vos données sont enregistrées sur cet appareil.',
    },
    'en': {
      'hello':'Welcome 🌷','subtitle':'A small step today, a big achievement tomorrow.',
      'today':"Today's progress",'habits':'My habits','tasks':'My tasks',
      'all':'All','faith':'Faith','daily':'Daily','addHabit':'Add habit',
      'addTask':'Add task','nameHabit':'Habit name','nameTask':'Write a task',
      'save':'Save','cancel':'Cancel','home':'Home','stats':'My stats',
      'settings':'Settings','completed':'Completed','remaining':'Remaining',
      'quote':"Don't seek perfection. Seek consistency.",
      'empty':'No habits yet. Add your first habit!',
      'language':'Language','dark':'Dark mode','delete':'Delete',
      'faithHint':'Faith','dailyHint':'Daily','total':'Total habits',
      'taskProgress':'Tasks completed','reset':'Reset today’s checkmarks',
      'resetConfirm':'Reset all completion marks?','yes':'Yes','no':'No',
      'chooseType':'Habit type',
      'saved':'Your data is saved on this device automatically.',
    },
  };

  String get t => '';
  String tr(String key) => words[widget.language]?[key] ?? words['en']![key]!;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final h = prefs.getString('nour_habits');
    final tasks = prefs.getString('nour_tasks');
    if (h != null) {
      habits = (jsonDecode(h) as List)
          .map((e) => Habit.fromJson(Map<String, dynamic>.from(e))).toList();
    } else {
      habits = [
        Habit(id:'h1', name:'صلاة الفجر', category:'faith', done:false),
        Habit(id:'h2', name:'أذكار الصباح', category:'faith'),
        Habit(id:'h3', name:'قراءة القرآن', category:'faith'),
        Habit(id:'h4', name:'شرب الماء', category:'daily'),
        Habit(id:'h5', name:'مراجعة الدروس', category:'daily'),
      ];
    }
    if (tasks != null) {
      todos = (jsonDecode(tasks) as List)
          .map((e) => Todo.fromJson(Map<String, dynamic>.from(e))).toList();
    } else {
      todos = [Todo(id:'t1', title:'ترتيب المكتب')];
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nour_habits',
        jsonEncode(habits.map((e) => e.toJson()).toList()));
    await prefs.setString('nour_tasks',
        jsonEncode(todos.map((e) => e.toJson()).toList()));
  }

  void refreshSave() {
    setState(() {});
    saveData();
  }

  Future<void> addHabit() async {
    final controller = TextEditingController();
    String category = 'daily';
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialog) =>
        AlertDialog(
          title: Text(tr('addHabit')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: controller, autofocus: true,
              decoration: InputDecoration(labelText: tr('nameHabit'))),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: category,
              decoration: InputDecoration(labelText: tr('chooseType')),
              items: [
                DropdownMenuItem(value:'faith', child:Text(tr('faith'))),
                DropdownMenuItem(value:'daily', child:Text(tr('daily'))),
              ],
              onChanged: (v) => setDialog(() => category = v ?? 'daily'),
            ),
          ]),
          actions: [
            TextButton(onPressed:()=>Navigator.pop(ctx),
              child:Text(tr('cancel'))),
            FilledButton(onPressed:(){
              if(controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx,(controller.text.trim(),category));
              }
            }, child:Text(tr('save'))),
          ],
        ),
      ),
    );
    if (result != null) {
      habits.add(Habit(id:DateTime.now().microsecondsSinceEpoch.toString(),
        name:result.$1, category:result.$2));
      refreshSave();
    }
  }

  Future<void> addTodo() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title:Text(tr('addTask')),
        content:TextField(controller:controller, autofocus:true,
          decoration:InputDecoration(labelText:tr('nameTask'))),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(ctx),
            child:Text(tr('cancel'))),
          FilledButton(onPressed:(){
            if(controller.text.trim().isNotEmpty) {
              Navigator.pop(ctx,controller.text.trim());
            }
          }, child:Text(tr('save'))),
        ],
      ),
    );
    if (result != null) {
      todos.add(Todo(id:DateTime.now().microsecondsSinceEpoch.toString(),
        title:result));
      refreshSave();
    }
  }

  Future<void> resetDay() async {
    final ok = await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:Text(tr('resetConfirm')),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:Text(tr('no'))),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:Text(tr('yes'))),
      ],
    ));
    if (ok == true) {
      for (final h in habits) { h.done = false; }
      for (final task in todos) { task.done = false; }
      refreshSave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = habits.where((h)=>h.done).length;
    final percent = habits.isEmpty ? 0.0 : done / habits.length;
    final shown = habits.where((h)=>filter=='all'||h.category==filter).toList();
    final rtl = widget.language == 'ar';

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('NOUR', style:TextStyle(fontWeight:FontWeight.w800,
            letterSpacing:2, color:Color(0xFF65478F))),
          actions: [
            IconButton(
              tooltip:tr('settings'),
              onPressed:()=>setState(()=>tab=2),
              icon:const Icon(Icons.settings_outlined)),
          ],
        ),
        body: loading ? const Center(child:CircularProgressIndicator())
          : SafeArea(child: IndexedStack(index:tab, children:[
            homePage(done, percent, shown),
            statsPage(done, percent),
            settingsPage(),
          ])),
        bottomNavigationBar: NavigationBar(
          selectedIndex:tab,
          onDestinationSelected:(v)=>setState(()=>tab=v),
          destinations:[
            NavigationDestination(icon:const Icon(Icons.home_outlined),
              selectedIcon:const Icon(Icons.home), label:tr('home')),
            NavigationDestination(icon:const Icon(Icons.insights_outlined),
              selectedIcon:const Icon(Icons.insights), label:tr('stats')),
            NavigationDestination(icon:const Icon(Icons.tune),
              selectedIcon:const Icon(Icons.tune), label:tr('settings')),
          ],
        ),
      ),
    );
  }

  Widget homePage(int done, double percent, List<Habit> shown) {
    return ListView(padding:const EdgeInsets.all(16), children:[
      Text(tr('hello'),style:Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:4),
      Text(tr('subtitle'),style:TextStyle(color:Colors.grey.shade600)),
      const SizedBox(height:18),
      Card(color:Theme.of(context).colorScheme.primaryContainer,
        child:Padding(padding:const EdgeInsets.all(18),child:Column(
          crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              Text(tr('today'),style:const TextStyle(fontWeight:FontWeight.w600)),
              Text('${(percent*100).round()}%',
                style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),
            ]),
            const SizedBox(height:12),
            ClipRRect(borderRadius:BorderRadius.circular(20),
              child:LinearProgressIndicator(value:percent,minHeight:10)),
            const SizedBox(height:8),
            Text('$done ${tr('completed')} · ${habits.length-done} ${tr('remaining')}'),
          ]))),
      const SizedBox(height:18),
      Row(children:[
        Expanded(child:Text(tr('habits'),style:Theme.of(context)
          .textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold))),
        FilledButton.tonalIcon(onPressed:addHabit,
          icon:const Icon(Icons.add),label:Text(tr('addHabit'))),
      ]),
      const SizedBox(height:8),
      SegmentedButton<String>(
        segments:[
          ButtonSegment(value:'all',label:Text(tr('all'))),
          ButtonSegment(value:'faith',label:Text(tr('faith'))),
          ButtonSegment(value:'daily',label:Text(tr('daily'))),
        ],
        selected:{filter},
        onSelectionChanged:(s)=>setState(()=>filter=s.first),
      ),
      const SizedBox(height:8),
      if(shown.isEmpty) Padding(padding:const EdgeInsets.all(24),
        child:Text(tr('empty'),textAlign:TextAlign.center))
      else ...shown.map((h)=>Card(child:CheckboxListTile(
        value:h.done,
        onChanged:(v){h.done=v??false;refreshSave();},
        title:Text(h.name,style:TextStyle(
          decoration:h.done?TextDecoration.lineThrough:null)),
        subtitle:Text(h.category=='faith'?tr('faith'):tr('daily')),
        secondary:Icon(h.category=='faith'?Icons.favorite_outline:
          Icons.self_improvement,color:lavender),
        controlAffinity:ListTileControlAffinity.leading,
      ))),
      const SizedBox(height:18),
      Row(children:[
        Expanded(child:Text(tr('tasks'),style:Theme.of(context)
          .textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold))),
        FilledButton.tonalIcon(onPressed:addTodo,
          icon:const Icon(Icons.add),label:Text(tr('addTask'))),
      ]),
      const SizedBox(height:8),
      ...todos.map((task)=>Card(child:CheckboxListTile(
        value:task.done,
        onChanged:(v){task.done=v??false;refreshSave();},
        title:Text(task.title,style:TextStyle(
          decoration:task.done?TextDecoration.lineThrough:null)),
        secondary:const Icon(Icons.checklist,color:lavender),
        controlAffinity:ListTileControlAffinity.leading,
      ))),
      const SizedBox(height:12),
      Card(color:paleLavender,child:Padding(
        padding:const EdgeInsets.all(16),
        child:Text(tr('quote'),style:const TextStyle(color:Color(0xFF65478F),
          fontWeight:FontWeight.w600)))),
    ]);
  }

  Widget statsPage(int done,double percent) {
    final taskDone=todos.where((t)=>t.done).length;
    return ListView(padding:const EdgeInsets.all(16),children:[
      Text(tr('stats'),style:Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:16),
      Row(children:[
        Expanded(child:statCard(Icons.check_circle_outline,'$done',
          tr('completed'))),
        const SizedBox(width:10),
        Expanded(child:statCard(Icons.track_changes,'${habits.length}',
          tr('total'))),
      ]),
      const SizedBox(height:12),
      statCard(Icons.task_alt,'$taskDone / ${todos.length}',tr('taskProgress')),
      const SizedBox(height:18),
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(
        crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(tr('today'),style:const TextStyle(fontWeight:FontWeight.bold)),
          const SizedBox(height:12),
          LinearProgressIndicator(value:percent,minHeight:10),
          const SizedBox(height:8),
          Text('${(percent*100).round()}%'),
        ]))),
    ]);
  }

  Widget statCard(IconData icon,String value,String label) => Card(
    child:Padding(padding:const EdgeInsets.all(18),child:Column(
      crossAxisAlignment:CrossAxisAlignment.start,children:[
        Icon(icon,color:lavender,size:28),
        const SizedBox(height:12),
        Text(value,style:const TextStyle(fontSize:27,fontWeight:FontWeight.bold)),
        Text(label,style:TextStyle(color:Colors.grey.shade600)),
      ])));

  Widget settingsPage() {
    return ListView(padding:const EdgeInsets.all(16),children:[
      Text(tr('settings'),style:Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      Card(child:Column(children:[
        ListTile(title:Text(tr('language')),
          leading:const Icon(Icons.language,color:lavender),
          trailing:DropdownButton<String>(
            value:widget.language,
            items:const [
              DropdownMenuItem(value:'ar',child:Text('العربية')),
              DropdownMenuItem(value:'fr',child:Text('Français')),
              DropdownMenuItem(value:'en',child:Text('English')),
            ],
            onChanged:(v){if(v!=null)widget.onLanguageChanged(v);},
          )),
        SwitchListTile(
          secondary:const Icon(Icons.dark_mode_outlined,color:lavender),
          title:Text(tr('dark')),value:widget.darkMode,
          onChanged:widget.onThemeChanged),
      ])),
      Card(child:ListTile(
        leading:const Icon(Icons.phone_android,color:lavender),
        title:Text(tr('saved')),
      )),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:resetDay,
        icon:const Icon(Icons.restart_alt),label:Text(tr('reset'))),
      const SizedBox(height:12),
      const Center(child:Text('NOUR • v1.0.0',
        style:TextStyle(color:Colors.grey))),
    ]);
  }
}
