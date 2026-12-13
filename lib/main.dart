import 'package:flutter/material.dart';
import 'models/exchange_rate.dart';
import 'services/exchange_rate_service.dart';

void main() => runApp(const IraqiExchangeApp());

const navy = Color(0xFF10243A);
const green = Color(0xFF15966A);
const page = Color(0xFFF4F7FA);

class IraqiExchangeApp extends StatelessWidget {
  const IraqiExchangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'البورصة العراقية',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: page,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
        ),
        fontFamily: 'Arial',
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  String city = 'بغداد';

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        city: city,
        onCityChanged: (v) => setState(() => city = v),
      ),
      const ConverterPage(),
      const MarketsPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_exchange),
            label: 'تحويل',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'الأسواق',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String city;
  final ValueChanged<String> onCityChanged;

  const HomePage({
    super.key,
    required this.city,
    required this.onCityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final usd = ExchangeRateService.usdByCity[city]!;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.currency_exchange,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'البورصة العراقية',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  Text(
                    'أسعار العملات في السوق العراقي',
                    style: TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.notifications_none,
              color: navy,
              size: 27,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF2D7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE9C879)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: Color(0xFF956300)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'نسخة تجريبية: الأسعار المعروضة افتراضية وليست أسعار السوق الفعلية.',
                  style: TextStyle(
                    color: Color(0xFF795600),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'اختر المحافظة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: city,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            prefixIcon: const Icon(Icons.location_on_outlined),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          items: ExchangeRateService.cities
              .map((c) => DropdownMenuItem(
                    value: c,
                    child: Text(c),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onCityChanged(v);
          },
        ),
        
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, Color(0xFF1D405E)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الدولار الأمريكي مقابل الدينار',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                '${_fmt(usd.sell)} د.ع',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'سعر البيع التوضيحي لكل 100 دولار',
                style: TextStyle(color: Colors.white60, fontSize: 11),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _priceBox('شراء 100 دولار', _fmt(usd.buy)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _priceBox('بيع 100 دولار', _fmt(usd.sell)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'العملات العالمية',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: navy,
              ),
            ),
            Text(
              'حسب وحدة كل عملة',
              style: TextStyle(color: Colors.blueGrey, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...ExchangeRateService.globalCurrencies.map(_currencyTile),
        const SizedBox(height: 12),
        const Text(
          'مصدر البيانات: بيانات تجريبية محلية • لا يوجد اتصال بمزود أسعار حالياً',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.blueGrey, fontSize: 10),
        ),
      ],
    );
  }
}

Widget _priceBox(String label, String value) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.10),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
        const SizedBox(height: 5),
        Text(
          '$value د.ع',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    ),
  );
}

Widget _currencyTile(ExchangeRate r) {
  final isToman = r.code == 'IRT';
  final hasPrice = r.buy > 0 && r.sell > 0;

  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            r.code,
            style: const TextStyle(
              color: green,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              Text(
                isToman ? 'مقابل مليون تومان' : 'مقابل 100 وحدة',
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              hasPrice ? '${_fmt(r.sell)} د.ع' : 'بانتظار السعر',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            Text(
              hasPrice ? 'بيع تجريبي' : 'لم تتوفر بيانات',
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final controller = TextEditingController(text: '100');
  String currency = 'USD';

  double get rate {
    if (currency == 'USD') return 1500;

    final item = ExchangeRateService.globalCurrencies.firstWhere(
      (e) => e.code == currency,
    );

    if (item.sell <= 0 || currency == 'IRT') return 0;

    return item.sell / 100;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(controller.text) ?? 0;
    final result = amount * rate;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'محول العملات',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'حوّل العملات إلى الدينار العراقي باستخدام أسعار توضيحية.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'المبلغ',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: currency,
          decoration: const InputDecoration(
            labelText: 'العملة',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(
              value: 'USD',
              child: Text('الدولار الأمريكي (USD)'),
            ),
            ...ExchangeRateService.globalCurrencies.map(
              (e) => DropdownMenuItem(
                value: e.code,
                child: Text('${e.name} (${e.code})'),
              ),
            ),
          ],
          onChanged: (v) {
            setState(() => currency = v ?? 'USD');
          },
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'القيمة التقريبية بالدينار العراقي',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 10),
              Text(
                rate > 0 ? '${_fmt(result)} د.ع' : 'بانتظار السعر',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'حساب تجريبي فقط – لا تستخدمه في عمليات الصرف.',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
class MarketsPage extends StatelessWidget {
  const MarketsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'متابعة الأسواق',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'سيظهر هنا سجل تغيرات الأسعار والرسوم البيانية بعد ربط مزود البيانات.',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 22),
        Container(
          height: 190,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'حركة الدولار – نموذج واجهة',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              Expanded(
                child: Center(
                  child: Icon(
                    Icons.show_chart,
                    size: 75,
                    color: green,
                  ),
                ),
              ),
              Text(
                'لا توجد بيانات تاريخية حقيقية بعد',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        const ListTile(
          leading: Icon(Icons.schedule, color: green),
          title: Text('تحديث الأسعار'),
          subtitle: Text('كل 60 دقيقة بعد تفعيل مزود البيانات'),
        ),
        const ListTile(
          leading: Icon(Icons.verified_user_outlined, color: green),
          title: Text('مصدر الأسعار'),
          subtitle: Text('سيتم إظهاره مع وقت آخر تحديث'),
        ),
      ],
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'الإعدادات',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 15),
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('لغة التطبيق'),
          subtitle: Text('العربية'),
        ),
        const ListTile(
          leading: Icon(Icons.timer_outlined),
          title: Text('معدل التحديث'),
          subtitle: Text('كل 60 دقيقة'),
        ),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('حول التطبيق'),
          subtitle: Text('البورصة العراقية – نسخة تجريبية 0.1.0'),
        ),
        const ListTile(
          leading: Icon(Icons.lock_outline),
          title: Text('الخصوصية'),
          subtitle: Text('لا تجمع هذه النسخة التجريبية بيانات شخصية.'),
        ),
      ],
    );
  }
}

String _fmt(num n) {
  return n.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
}
