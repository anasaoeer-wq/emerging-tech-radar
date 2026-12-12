// The current stable Flutter SDK reports these compatibility notices for the
// Material library and its const-style suggestions; keep the app compatible
// with the standard Flutter SDK while the UI is being migrated.
// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:emerging_tech_radar/data/local_database.dart';
import 'package:emerging_tech_radar/data/technology_repository.dart';

void main() {
  runApp(const EmergingTechRadarApp());
}

class EmergingTechRadarApp extends StatelessWidget {
  const EmergingTechRadarApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF176B63);
    return MaterialApp(
      title: 'مرصد التقنية',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF5F7F6),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF5F7F6), centerTitle: false),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      home: const RadarHomePage(),
    );
  }
}

class TechItem {
  const TechItem(this.name, this.category, this.stage, this.summary, this.score, this.icon, {this.id});
  final int? id;
  final String name, category, stage, summary;
  final double score;
  final IconData icon;
}

const technologies = <TechItem>[
  TechItem('الحوسبة الكمية', 'الحوسبة', 'تجريبي', 'معالجة مسائل متخصصة باستخدام مبادئ ميكانيكا الكم.', .91, Icons.memory),
  TechItem('الذكاء الاصطناعي الوكيل', 'الذكاء الاصطناعي', 'ناشئ', 'أنظمة تنفذ مهام متعددة الخطوات مع إشراف بشري.', .96, Icons.smart_toy_outlined),
  TechItem('واجهات الدماغ والحاسوب', 'الصحة والتقنية', 'بحثي', 'ربط الإشارات العصبية بالأنظمة الرقمية.', .78, Icons.psychology_alt_outlined),
  TechItem('التوائم الرقمية', 'الصناعة', 'تجاري', 'نماذج افتراضية تحاكي أصولاً وعمليات واقعية.', .83, Icons.hub_outlined),
  TechItem('شبكات الجيل السادس', 'الاتصالات', 'بحثي', 'أبحاث الاتصالات اللاسلكية لما بعد الجيل الخامس.', .72, Icons.cell_tower),
  TechItem('البطاريات الصلبة', 'الطاقة', 'ناشئ', 'تقنيات تخزين تستخدم إلكتروليتاً صلباً.', .86, Icons.battery_charging_full),
];

class RadarHomePage extends StatefulWidget {
  const RadarHomePage({super.key});
  @override
  State<RadarHomePage> createState() => _RadarHomePageState();
}

class _RadarHomePageState extends State<RadarHomePage> {
  final LocalDatabase _database = LocalDatabase();
  late final TechnologyRepository _repository = TechnologyRepository(_database);
  List<TechItem> _items = technologies;
  int selectedTab = 0;
  String query = '';
  String category = 'الكل';
  final Set<String> saved = <String>{};

  @override
  void initState() {
    super.initState();
    _loadSavedTechnologies();
  }

  Future<void> _loadSavedTechnologies() async {
    final preferences = await SharedPreferences.getInstance();
    final legacySaved = preferences.getStringList('saved_technologies') ?? <String>[];
    await _repository.initialize(legacySavedNames: legacySaved);
    final records = await _repository.watchTechnologies().first;
    if (!mounted) return;
    setState(() {
      _items = records.map(_fromDatabase).toList();
      saved
        ..clear()
        ..addAll(records.where((item) => item.isSaved).map((item) => item.name));
    });
  }

  TechItem _fromDatabase(Technology item) {
    final icon = switch (item.iconKey) {
      'smart_toy' => Icons.smart_toy_outlined,
      'psychology' => Icons.psychology_alt_outlined,
      'hub' => Icons.hub_outlined,
      'cell_tower' => Icons.cell_tower,
      'battery' => Icons.battery_charging_full,
      _ => Icons.memory,
    };
    return TechItem(item.name, item.category, item.stage, item.summary,
        item.interestScore, icon, id: item.id);
  }

  Future<void> _toggleSaved(TechItem item) async {
    final isSaved = !saved.contains(item.name);
    setState(() {
      if (isSaved) {
        saved.add(item.name);
      } else {
        saved.remove(item.name);
      }
    });
    if (item.id != null) {
      await _repository.setSaved(item.id!, isSaved);
    }
    // Keep the legacy preference until the migration has been verified in a
    // released build; this also provides a backwards-compatible fallback.
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('saved_technologies', saved.toList());
  }

  List<TechItem> get filtered => _items.where((item) {
    final matchesQuery = ('${item.name} ${item.category} ${item.summary}').contains(query.trim());
    final matchesCategory = category == 'الكل' || item.category == category;
    final matchesSaved = selectedTab != 2 || saved.contains(item.name);
    return matchesQuery && matchesCategory && matchesSaved;
  }).toList();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.radar, size: 23),
            ),
            const SizedBox(width: 11),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('مرصد التقنية', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19)),
              Text('اكتشف. حلّل. تابع.', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            ]),
          ]),
          actions: [
            IconButton(tooltip: 'الإشعارات', onPressed: () => _notice('لا توجد إشعارات جديدة'), icon: const Icon(Icons.notifications_none)),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(child: selectedTab == 4 ? _settings() : selectedTab == 3 ? _sourcesPage() : selectedTab == 0 ? _dashboard() : _technologyList()),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (value) => setState(() => selectedTab = value),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.radar_outlined), selectedIcon: Icon(Icons.radar), label: 'التقنيات'),
            NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'المحفوظات'),
            NavigationDestination(icon: Icon(Icons.rss_feed), selectedIcon: Icon(Icons.rss_feed), label: 'المصادر'),\n            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
          ],
        ),
      ),
    );
  }

  Widget _dashboard() {
    return ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF124E4A), Color(0xFF218477)], begin: Alignment.topRight, end: Alignment.bottomLeft),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('مستقبلك يبدأ من هنا', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          const Text('ارصد التقنيات التي\nتصنع الغد', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.35, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          const Text('منصة عربية لتنظيم المعرفة التقنية ومتابعة نضج الابتكارات.', style: TextStyle(color: Colors.white, height: 1.6)),
          const SizedBox(height: 18),
          FilledButton.tonal(onPressed: () => setState(() => selectedTab = 1), child: const Text('استكشف التقنيات')),
        ]),
      ),
      const SizedBox(height: 18),
      Row(children: [
        _stat('التقنيات', '${_items.length}', Icons.memory),
        const SizedBox(width: 10),
        _stat('المجالات', '6', Icons.category_outlined),
        const SizedBox(width: 10),
        _stat('المحفوظة', '${saved.length}', Icons.bookmark_outline),
      ]),
      const SizedBox(height: 24),
      _sectionTitle('تقنيات تحت الرصد', 'عرض الكل', () => setState(() => selectedTab = 1)),
      const SizedBox(height: 8),
      ..._items.take(3).map(_techCard),
      const SizedBox(height: 10),
      Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        const Icon(Icons.info_outline, color: Color(0xFF176B63)),
        const SizedBox(width: 12),
        const Expanded(child: Text('هذه نسخة أولية ببيانات محلية تجريبية. لا توجد مصادر خارجية متصلة.', style: TextStyle(height: 1.5, fontSize: 12))),
      ]))),
    ]);
  }

  Widget _technologyList() {
    final categories = ['الكل', ..._items.map((e) => e.category).toSet()];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 20), children: [
      Text(selectedTab == 2 ? 'تقنياتك المحفوظة' : 'مكتبة التقنيات', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      Text('استعرض المجالات ومستويات النضج وصنّف ما يهمك.', style: TextStyle(color: Colors.grey.shade600)),
      const SizedBox(height: 16),
      TextField(
        onChanged: (value) => setState(() => query = value),
        decoration: InputDecoration(hintText: 'ابحث عن تقنية أو مجال...', prefixIcon: const Icon(Icons.search), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)),
      ),
      const SizedBox(height: 12),
      SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, children: categories.map((item) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: ChoiceChip(label: Text(item), selected: category == item, onSelected: (_) => setState(() => category = item)),
      )).toList())),
      const SizedBox(height: 8),
      if (filtered.isEmpty) const Padding(padding: EdgeInsets.all(28), child: Center(child: Text('لا توجد نتائج مطابقة.'))),
      ...filtered.map(_techCard),
    ]);
  }

  Widget _techCard(TechItem item) {
    final isSaved = saved.contains(item.name);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 43, height: 43, decoration: BoxDecoration(color: const Color(0xFFE5F2EF), borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: const Color(0xFF176B63))),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text(item.category, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ])),
          IconButton(onPressed: () => _toggleSaved(item), icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: const Color(0xFF176B63))),
        ]),
        const SizedBox(height: 10),
        Text(item.summary, style: TextStyle(color: Colors.grey.shade700, height: 1.5, fontSize: 12)),
        const SizedBox(height: 12),
        Row(children: [
          _tag(item.stage),
          const Spacer(),
          Text('مؤشر الاهتمام', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          const SizedBox(width: 7),
          Text('${(item.score * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF176B63))),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: item.score, minHeight: 6, backgroundColor: const Color(0xFFE8EEEC), color: const Color(0xFF2A8A7D))),
      ])),
    );
  }


  Widget _sourcesPage() {
    return StreamBuilder<List<TechSource>>(
      stream: _repository.watchSources(),
      builder: (context, snapshot) {
        final sources = snapshot.data ?? <TechSource>[];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('مصادر الأخبار', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                SizedBox(height: 5),
                Text('إدارة المواقع وخلاصات RSS/Atom على هذا الجهاز.'),
              ])),
              IconButton.filled(
                tooltip: 'إضافة مصدر',
                onPressed: _showAddSourceDialog,
                icon: const Icon(Icons.add),
              ),
            ]),
            const SizedBox(height: 14),
            if (snapshot.hasError)
              const Text('تعذر تحميل قائمة المصادر.'),
            if (sources.isEmpty)
              const Card(child: Padding(
                padding: EdgeInsets.all(22),
                child: Column(children: [
                  Icon(Icons.rss_feed, size: 36, color: Color(0xFF176B63)),
                  SizedBox(height: 10),
                  Text('لم تتم إضافة مصادر بعد', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 5),
                  Text('أضف موقعاً ورابط RSS الخاص به لبدء تجميع الأخبار.'),
                ]),
              )),
            ...sources.map((source) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE5F2EF),
                  child: Icon(source.feedUrl == null ? Icons.language : Icons.rss_feed, color: const Color(0xFF176B63)),
                ),
                title: Text(source.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(source.feedUrl ?? source.url, maxLines: 2, overflow: TextOverflow.ellipsis),
                isThreeLine: source.feedUrl != null,
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'toggle') {
                      await _repository.setSourceActive(source.id, !source.isActive);
                    } else if (value == 'delete') {
                      await _repository.deleteSource(source.id);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'toggle', child: Text(source.isActive ? 'تعطيل المصدر' : 'تفعيل المصدر')),
                    const PopupMenuItem(value: 'delete', child: Text('حذف المصدر')),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 12),
            const Text('جمع الأخبار التلقائي سيُفعّل بعد استكمال خدمة قراءة الخلاصات والتحقق من الروابط.'),
          ],
        );
      },
    );
  }

  Future<void> _showAddSourceDialog() async {
    final name = TextEditingController();
    final website = TextEditingController();
    final feed = TextEditingController();
    final category = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة مصدر جديد'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextFormField(controller: name, decoration: const InputDecoration(labelText: 'اسم المصدر'), validator: (v) => v == null || v.trim().isEmpty ? 'أدخل اسم المصدر' : null),
              TextFormField(controller: website, decoration: const InputDecoration(labelText: 'رابط الموقع'), keyboardType: TextInputType.url, validator: (v) => v == null || Uri.tryParse(v.trim())?.hasAbsolutePath != true || !v.trim().startsWith('http') ? 'أدخل رابطاً يبدأ بـ https://' : null),
              TextFormField(controller: feed, decoration: const InputDecoration(labelText: 'رابط RSS/Atom (اختياري)'), keyboardType: TextInputType.url),
              TextFormField(controller: category, decoration: const InputDecoration(labelText: 'المجال (اختياري)')),
            ])),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                try {
                  await _repository.addSource(
                    name: name.text,
                    websiteUrl: website.text,
                    feedUrl: feed.text,
                    category: category.text,
                  );
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                } catch (_) {
                  if (mounted) _notice('تعذر إضافة المصدر. تحقق من عدم تكرار رابط الموقع.');
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
    website.dispose();
    feed.dispose();
    category.dispose();
  }

  Widget _settings() => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('الإعدادات', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 16),
    _settingTile(Icons.language, 'اللغة', 'العربية'),
    _settingTile(Icons.palette_outlined, 'المظهر', 'فاتح'),
    _settingTile(Icons.storage_outlined, 'مصدر البيانات', 'بيانات محلية تجريبية'),
    _settingTile(Icons.bookmark_outline, 'حفظ المفضلة', 'تُحفظ على هذا الجهاز'),
    _settingTile(Icons.sync, 'المزامنة', 'غير مفعّلة'),
    _settingTile(Icons.info_outline, 'حول التطبيق', 'مرصد التقنية · الإصدار 1.0.0'),
    const SizedBox(height: 18),
    const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('الخصوصية أولاً: لا يرسل هذا النموذج بياناتك إلى أي خدمة خارجية.', style: TextStyle(height: 1.6)))),
  ]);

  Widget _settingTile(IconData icon, String title, String value) => Card(child: ListTile(leading: Icon(icon, color: const Color(0xFF176B63)), title: Text(title), subtitle: Text(value), trailing: const Icon(Icons.chevron_left)));
  Widget _stat(String label, String value, IconData icon) => Expanded(child: Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 7), child: Column(children: [Icon(icon, color: const Color(0xFF176B63)), const SizedBox(height: 7), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)), Text(label, style: const TextStyle(fontSize: 11))]))));
  Widget _tag(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFE8F3F0), borderRadius: BorderRadius.circular(20)), child: Text(text, style: const TextStyle(color: Color(0xFF176B63), fontSize: 11, fontWeight: FontWeight.w600)));
  Widget _sectionTitle(String title, String action, VoidCallback onTap) => Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), TextButton(onPressed: onTap, child: Text(action))]);
  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
