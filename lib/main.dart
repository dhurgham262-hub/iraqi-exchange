import 'dart:async';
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

  Timer? refreshTimer;
  DateTime? lastFetchedAt;

  @override
  void initState() {
    super.initState();

    ratesFuture = loadRates();

    refreshTimer = Timer.periodic(
      const Duration(minutes: 60),
      (_) => refreshRates(),
    );
  }

  Future<List<ExchangeRate>> loadRates() async {
    final rates = await ExchangeRateService.fetchRates();

    if (mounted) {
      setState(() {
        lastFetchedAt = DateTime.now();
      });
    }

    return rates;
  }

  void refreshRates() {
    setState(() {
      ratesFuture = loadRates();
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ExchangeRate>>(
      future: ratesFuture,
      builder: (context, snapshot) {
        final rates = snapshot.data ?? [];

        ExchangeRate? usd;
        try {
          usd = rates.firstWhere((r) => r.code == 'USD');
        } catch (_) {}

        final globalRates =
            rates.where((r) => r.code != 'USD').toList();

        final loading =
            snapshot.connectionState == ConnectionState.waiting;

        final pages = [
          HomePage(
            usd: usd,
            globalRates: globalRates,
            loading: loading,
            error: snapshot.error?.toString(),
            lastFetchedAt: lastFetchedAt,
            onRefresh: refreshRates,
          ),
          ConverterPage(usd: usd),
          MarketsPage(
            globalRates: globalRates,
            loading: loading,
            lastFetchedAt: lastFetchedAt,
          ),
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
  final List<ExchangeRate> globalRates;
  final bool loading;
  final String? error;
  final DateTime? lastFetchedAt;
  final VoidCallback onRefresh;

  const HomePage({
    super.key,
    required this.usd,
    required this.globalRates,
    required this.loading,
    required this.error,
    required this.lastFetchedAt,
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
                  style: const TextStyle(color: Colors.white),
                ),
            ],
          ),
        ),

        const SizedBox(height: 15),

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

        const SizedBox(height: 18),

        Row(
          children: [
            const Expanded(
              child: Text(
                'العملات العالمية',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: navy,
                ),
              ),
            ),
            Text(
              '${globalRates.length} عملات',
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        if (loading && globalRates.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (globalRates.isEmpty)
          _emptyBox('لا توجد أسعار عالمية متاحة حالياً')
        else
          ...globalRates.map(
            (rate) => _currencyTile(rate),
          ),

        const SizedBox(height: 15),

        if (lastFetchedAt != null)
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Icon(Icons.update, color: green),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'آخر جلب من الخادم: ${_dateTime(lastFetchedAt!)}',
                    style: const TextStyle(
                      color: navy,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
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

Widget _currencyTile(ExchangeRate rate) {
  return Container(
    margin: const EdgeInsets.only(bottom: 9),
    padding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 13,
    ),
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
            color: green.withOpacity(.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            rate.code,
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rate.name,
                style: const TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                rate.code,
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${_fmt(rate.sell)} د.ع',
              style: const TextStyle(
                color: navy,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const Text(
              'سعر مرجعي',
              style: TextStyle(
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

Widget _emptyBox(String message) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: const TextStyle(color: Colors.blueGrey),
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
  final List<ExchangeRate> globalRates;
  final bool loading;
  final DateTime? lastFetchedAt;

  const MarketsPage({
    super.key,
    required this.globalRates,
    required this.loading,
    required this.lastFetchedAt,
  });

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
          'أسعار العملات العالمية مقابل الدينار العراقي',
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 18),

        if (loading && globalRates.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (globalRates.isEmpty)
          _emptyBox('لا توجد بيانات متاحة حالياً')
        else
          ...globalRates.map((rate) => _currencyTile(rate)),

        const SizedBox(height: 15),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.schedule, color: green),
                  SizedBox(width: 9),
                  Text(
                    'جدول تحديث الأسعار',
                    style: TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'الدولار: 9 مرات يومياً حسب جدول بغداد.',
                style: TextStyle(color: Colors.blueGrey),
              ),
              const SizedBox(height: 5),
              const Text(
                'العملات العالمية: مرة يومياً.',
                style: TextStyle(color: Colors.blueGrey),
              ),
              if (lastFetchedAt != null) ...[
                const SizedBox(height: 10),
                Text(
                  'آخر جلب من الخادم: ${_dateTime(lastFetchedAt!)}',
                  style: const TextStyle(
                    color: green,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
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
          title: Text('معدل جلب الأسعار'),
          subtitle: Text('كل 60
