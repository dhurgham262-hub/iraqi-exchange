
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
  late Future<List<ExchangeRate>> ratesFuture;

  @override
  void initState() {
    super.initState();
    ratesFuture = ExchangeRateService.fetchRates();
  }

  void refreshRates() {
    setState(() {
      ratesFuture = ExchangeRateService.fetchRates();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ExchangeRate>>(
      future: ratesFuture,
      builder: (context, snapshot) {
        final rates = snapshot.data ?? [];

        final usd = rates.where((r) => r.code == 'USD')
            .firstOrNull;

        final pages = [
          HomePage(
            usd: usd,
            loading: snapshot.connectionState ==
                ConnectionState.waiting,
            error: snapshot.error?.toString(),
            onRefresh: refreshRates,
          ),
          ConverterPage(usd: usd),
          const MarketsPage(),
          const SettingsPage(),
        ];

        return Scaffold(
          body: SafeArea(child: pages[index]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (v) {
              setState(() => index = v);
            },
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
      },
    );
  }
}

class HomePage extends StatelessWidget {
  final ExchangeRate? usd;
  final bool loading;
  final String? error;
  final VoidCallback onRefresh;

  const HomePage({
    super.key,
    required this.usd,
    required this.loading,
    required this.error,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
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
            IconButton(
              onPressed: onRefresh,
              icon: const Icon(
                Icons.refresh,
                color: navy,
                size: 27,
              ),
              tooltip: 'تحديث الأسعار',
            ),
          ],
        ),

        const SizedBox(height: 22),

        const Text(
          'أسعار الدولار الأمريكي',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: navy,
            fontSize: 17,
          ),
        ),

        const SizedBox(height: 12),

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
                'الدولار الأمريكي مقابل الدينار العراقي',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),

              if (loading)
                const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                )
              else if (usd != null) ...[
                Text(
                  '${_fmt(usd!.sell)} د.ع',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'سعر البيع لكل دولار واحد',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _priceBox(
                        'شراء الدولار',
                        _fmt(usd!.buy),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _priceBox(
                        'بيع الدولار',
                        _fmt(usd!.sell),
                      ),
                    ),
                  ],
                ),
              ] else
                Text(
                  error ?? 'تعذر تحميل الأسعار',
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.verified_outlined, color: green),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'مصدر البيانات: XCHANGE',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 15),

        const Text(
          'العملات العالمية',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: navy,
          ),
        ),

        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Text(
            'سيتم إضافة أسعار العملات العالمية في المرحلة التالية.',
            style: TextStyle(color: Colors.blueGrey),
          ),
        ),

        const SizedBox(height: 20),

        const Center(
          child: Text(
            'المؤسس والمطور: ضرغام وتوت',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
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
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 7),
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

class ConverterPage extends StatefulWidget {
  final ExchangeRate? usd;

  const ConverterPage({super.key, required this.usd});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final controller = TextEditingController(text: '100');

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(controller.text) ?? 0;
    final rate = widget.usd?.sell ?? 0;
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
          'تحويل الدولار الأمريكي إلى الدينار العراقي.',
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
            labelText: 'المبلغ بالدولار',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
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
                'القيمة بالدينار العراقي',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Text(
                rate > 0
                    ? '${_fmt(result)} د.ع'
                    : 'السعر غير متاح',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'سعر الدولار: ${_fmt(rate)} د.ع',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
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
        const SizedBox(height: 12),
        Container(
          height: 190,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Text(
                'حركة أسعار العملات',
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
                'البيانات التاريخية قيد التطوير',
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
          subtitle: Text('كل 60 دقيقة - التحديث التلقائي قيد الإعداد'),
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
          subtitle: Text('البورصة العراقية - الإصدار 0.1.0'),
        ),
        const ListTile(
          leading: Icon(Icons.person_outline),
          title: Text('المؤسس والمطور'),
          subtitle: Text('ضرغام وتوت'),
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
