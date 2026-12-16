
import 'dart:async';
import 'package:flutter/material.dart';

import 'models/exchange_rate.dart';
import 'services/exchange_rate_service.dart';

void main() {
  runApp(const IraqiExchangeApp());
}

const darkGreen = Color(0xFF123D30);
const green = Color(0xFF16865B);
const gold = Color(0xFFD6AD55);
const page = Color(0xFFF1F7F3);
const white = Colors.white;

String _fmt(double value) {
  final number = value.round().toString();
  final result = StringBuffer();

  for (int i = 0; i < number.length; i++) {
    result.write(number[i]);
    final remaining = number.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      result.write(',');
    }
  }

  return result.toString();
}

String _dateTime(DateTime value) {
  final d = value.day.toString().padLeft(2, '0');
  final m = value.month.toString().padLeft(2, '0');
  final y = value.year.toString();
  final h = value.hour.toString().padLeft(2, '0');
  final min = value.minute.toString().padLeft(2, '0');

  return '$y/$m/$d - $h:$min';
}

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
          secondary: gold,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: darkGreen,
          foregroundColor: white,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  List<ExchangeRate> rates = [];

  bool loading = true;
  String? error;

  DateTime? lastFetchedAt;

  GoldPriceData? goldPrices;
  bool goldLoading = true;
  String? goldError;

  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();

    refreshAll();

    refreshTimer = Timer.periodic(
      const Duration(minutes: 60),
      (_) => refreshAll(),
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  // تحديث أسعار العملات
  Future<void> loadRates() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ExchangeRateService.fetchRates();

      if (!mounted) return;

      setState(() {
        rates = result;
        loading = false;
        lastFetchedAt = DateTime.now();

        if (result.isEmpty) {
          error = 'لا توجد أسعار متاحة حالياً';
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = 'تعذر جلب الأسعار. تحقق من الاتصال بالإنترنت.';
      });
    }
  }

  // تحديث أسعار الذهب بشكل مستقل عن العملات
  Future<void> loadGoldPrices() async {
    if (!mounted) return;

    setState(() {
      goldLoading = true;
      goldError = null;
    });

    try {
      final result = await ExchangeRateService.fetchGoldPrices();

      if (!mounted) return;

      setState(() {
        goldPrices = result;
        goldLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        goldLoading = false;
        goldError = 'تعذر جلب أسعار الذهب حالياً.';
      });
    }
  }

  // تحديث العملات والذهب معاً
  Future<void> refreshAll() async {
    await Future.wait([
      loadRates(),
      loadGoldPrices(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final usdRates = rates.where((r) => r.code == 'USD');
    final ExchangeRate? usd =
        usdRates.isEmpty ? null : usdRates.first;

    final globalRates =
        rates.where((r) => r.code != 'USD').toList();

    final List<Widget> pages = [
      HomePage(
        usd: usd,
        globalRates: globalRates,
        loading: loading,
        error: error,
        lastFetchedAt: lastFetchedAt,
        onRefresh: refreshAll,
      ),
      ConverterPage(
        usd: usd,
        globalRates: globalRates,
      ),
      MarketsPage(
        globalRates: globalRates,
        loading: loading,
        lastFetchedAt: lastFetchedAt,
        goldPrices: goldPrices,
        goldLoading: goldLoading,
        goldError: goldError,
        onRefreshGold: loadGoldPrices,
      ),
      SettingsPage(
        lastFetchedAt: lastFetchedAt,
        loading: loading || goldLoading,
        onRefresh: refreshAll,
      ),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'البورصة العراقية',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              onPressed: loading || goldLoading ? null : refreshAll,
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث الأسعار',
            ),
          ],
        ),
        body: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: white,
          indicatorColor: gold.withOpacity(0.22),
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.currency_exchange),
              label: 'المحوّل',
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
      ),
    );
  }
}
class HomePage extends StatelessWidget {
  final ExchangeRate? usd;
  final List<ExchangeRate> globalRates;
  final bool loading;
  final String? error;
  final DateTime? lastFetchedAt;
  final Future<void> Function() onRefresh;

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
    return RefreshIndicator(
      color: green,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [darkGreen, green],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold, width: 1.2),
            ),
            child: const Column(
              children: [
                Icon(Icons.account_balance, color: gold, size: 46),
                SizedBox(height: 12),
                Text(
                  'البورصة العراقية',
                  style: TextStyle(
                    color: white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'متابعة أسعار الصرف في العراق',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          if (loading && usd == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(25),
                child: CircularProgressIndicator(color: green),
              ),
            ),

          if (error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          if (usd != null) ...[
            const Text(
              'الدولار الأمريكي مقابل الدينار العراقي',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold, width: 1),
              ),
              child: Column(
                children: [
                  const Text(
                    'سعر الدولار',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${_fmt(usd!.sell)} د.ع',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),

                  const Text(
                    'سعر البيع',
                    style: TextStyle(color: Colors.black54),
                  ),

                  const Divider(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: _PriceBox(
                          title: 'الشراء',
                          value: _fmt(usd!.buy),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _PriceBox(
                          title: 'البيع',
                          value: _fmt(usd!.sell),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'المصدر: XCHANGE',
                    style: TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),

          const Text(
            'العملات العالمية',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),

          const SizedBox(height: 10),

          if (globalRates.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'ستظهر أسعار العملات العالمية عند توفر البيانات.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),

          ...globalRates.map(
            (rate) => _CurrencyTile(rate: rate),
          ),

          const SizedBox(height: 16),

          if (lastFetchedAt != null)
            Text(
              'آخر جلب من الخادم: ${_dateTime(lastFetchedAt!)}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),

          const SizedBox(height: 12),

          const Text(
            'المؤسس والمطور: ضرغام وتوت',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  final String title;
  final String value;

  const _PriceBox({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: page,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 5),
          Text(
            '$value د.ع',
            style: const TextStyle(
              color: darkGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  final ExchangeRate rate;

  const _CurrencyTile({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: green.withOpacity(0.12),
          child: Text(
            rate.code,
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ),
        title: Text(
          rate.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('سعر مرجعي'),
        trailing: Text(
          '${_fmt(rate.sell)} د.ع',
          style: const TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
class ConverterPage extends StatefulWidget {
  final ExchangeRate? usd;
  final List<ExchangeRate> globalRates;

  const ConverterPage({
    super.key,
    required this.usd,
    required this.globalRates,
  });

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController controller = TextEditingController();

  String fromCode = 'USD';
  String toCode = 'IQD';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  List<_ConverterCurrency> get currencies {
    final List<_ConverterCurrency> list = [];

    if (widget.usd != null) {
      list.add(
        _ConverterCurrency(
          code: widget.usd!.code,
          name: widget.usd!.name,
          buy: widget.usd!.buy,
          sell: widget.usd!.sell,
        ),
      );
    }

    for (final rate in widget.globalRates) {
      if (rate.code == 'USD' || rate.code == 'IQD') {
        continue;
      }

      list.add(
        _ConverterCurrency(
          code: rate.code,
          name: rate.name,
          buy: rate.buy,
          sell: rate.sell,
        ),
      );
    }

    list.add(
      const _ConverterCurrency(
        code: 'IQD',
        name: 'الدينار العراقي',
        buy: 1,
        sell: 1,
      ),
    );

    return list;
  }

  _ConverterCurrency? _findCurrency(String code) {
    for (final currency in currencies) {
      if (currency.code == code) {
        return currency;
      }
    }
    return null;
  }

  String _formatResult(double value, String code) {
    if (code == 'IQD') {
      return _fmt(value);
    }

    return value.toStringAsFixed(4).replaceFirst(
          RegExp(r'\.?0+$'),
          '',
        );
  }

  void _swapCurrencies() {
    setState(() {
      final oldFrom = fromCode;
      fromCode = toCode;
      toCode = oldFrom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableCurrencies = currencies;

    final validCodes = availableCurrencies
        .map((currency) => currency.code)
        .toSet();

    final selectedFrom = validCodes.contains(fromCode)
        ? fromCode
        : (validCodes.contains('USD') ? 'USD' : 'IQD');

    final selectedTo = validCodes.contains(toCode)
        ? toCode
        : 'IQD';

    final source = _findCurrency(selectedFrom);
    final target = _findCurrency(selectedTo);

    final amount = double.tryParse(
      controller.text.trim().replaceAll(',', '.'),
    );

    double? convertedAmount;
    double? conversionRate;

    if (amount != null &&
        amount >= 0 &&
        source != null &&
        target != null &&
        target.sell > 0) {
      conversionRate = source.buy / target.sell;
      convertedAmount = amount * conversionRate;
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'محول العملات',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'حوّل بين العملات المتاحة في التطبيق بسهولة.',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 20),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'التحويل من',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: selectedFrom,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(
                      Icons.currency_exchange,
                      color: green,
                    ),
                  ),
                  items: availableCurrencies.map((currency) {
                    return DropdownMenuItem<String>(
                      value: currency.code,
                      child: Text(
                        '${currency.name} (${currency.code})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      fromCode = value;
                    });
                  },
                ),

                const SizedBox(height: 16),

                Center(
                  child: IconButton.filled(
                    onPressed: _swapCurrencies,
                    style: IconButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: white,
                    ),
                    icon: const Icon(Icons.swap_vert),
                    tooltip: 'عكس العملات',
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'التحويل إلى',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: selectedTo,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(
                      Icons.currency_exchange,
                      color: green,
                    ),
                  ),
                  items: availableCurrencies.map((currency) {
                    return DropdownMenuItem<String>(
                      value: currency.code,
                      child: Text(
                        '${currency.name} (${currency.code})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      toCode = value;
                    });
                  },
                ),

                const SizedBox(height: 22),

                const Text(
                  'المبلغ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 8),

                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'أدخل المبلغ',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(
                      Icons.calculate_outlined,
                      color: green,
                    ),
                    suffixText: selectedFrom,
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(
                        color: green,
                        width: 2,
                      ),
                    ),
                  ),
                  onChanged: (_) {
                    setState(() {});
                  },
                ),

                const SizedBox(height: 22),

                if (convertedAmount != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: page,
                      border: Border.all(color: gold),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'نتيجة التحويل',
                          style: TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          '${_formatResult(convertedAmount, selectedTo)} $selectedTo',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 25,
                            color: green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          '1 $selectedFrom = '
                          '${_formatResult(conversionRate!, selectedTo)} '
                          '$selectedTo',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (controller.text.isNotEmpty) ...[
                  const Text(
                    'يرجى إدخال مبلغ صحيح وتوفر أسعار العملات.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red),
                  ),
                ],

                const SizedBox(height: 18),

                const Divider(),

                const SizedBox(height: 8),

                const Text(
                  'طريقة الحساب',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'يعتمد التحويل على أسعار الشراء والبيع المتاحة، '
                  'وتتم التحويلات بين العملات عبر الدينار العراقي. '
                  'أسعار العملات العالمية أسعار مرجعية.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConverterCurrency {
  final String code;
  final String name;
  final double buy;
  final double sell;

  const _ConverterCurrency({
    required this.code,
    required this.name,
    required this.buy,
    required this.sell,
  });
}
class MarketsPage extends StatelessWidget {
  final List<ExchangeRate> globalRates;
  final bool loading;
  final DateTime? lastFetchedAt;

  final GoldPriceData? goldPrices;
  final bool goldLoading;
  final String? goldError;
  final Future<void> Function() onRefreshGold;

  const MarketsPage({
    super.key,
    required this.globalRates,
    required this.loading,
    required this.lastFetchedAt,
    required this.goldPrices,
    required this.goldLoading,
    required this.goldError,
    required this.onRefreshGold,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'الأسواق والعملات',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),

        const SizedBox(height: 16),

        Card(
          child: ListTile(
            leading: const Icon(
              Icons.account_balance,
              color: green,
              size: 32,
            ),
            title: const Text(
              'بورصة بغداد',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'متابعة أسعار الصرف في العراق',
            ),
          ),
        ),

        const SizedBox(height: 12),

        GoldPricesCard(
          goldPrices: goldPrices,
          loading: goldLoading,
          error: goldError,
          onRefresh: onRefreshGold,
        ),

        const SizedBox(height: 12),

        Card(
          child: ListTile(
            leading: const Icon(
              Icons.public,
              color: green,
            ),
            title: const Text('مصدر البيانات'),
            subtitle: const Text(
              'أسعار الدولار: XCHANGE\n'
              'العملات العالمية: حسب البيانات المتاحة من مزود الخدمة',
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}

// بطاقة أسعار الذهب
class GoldPricesCard extends StatelessWidget {
  final GoldPriceData? goldPrices;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;

  const GoldPricesCard({
    super.key,
    required this.goldPrices,
    required this.loading,
    required this.error,
    required this.onRefresh,
  });

  String _goldTitle(String key) {
    switch (key) {
      case 'xau_iqd_g21':
      case 'xau_iqd_mithqal21':
        return 'ذهب عيار 21';

      case 'xau_iqd_g24':
      case 'xau_iqd_mithqal24':
        return 'ذهب عيار 24';

      default:
        return 'سعر الذهب';
    }
  }

  String _goldUnit(String unit) {
    if (unit == 'per_gram') return 'للغرام الواحد';
    if (unit == 'per_mithqal') return 'للمثقال (5 غرامات)';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.workspace_premium,
                  color: gold,
                  size: 28,
                ),

                const SizedBox(width: 8),

                const Expanded(
                  child: Text(
                    'أسعار الذهب في العراق',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                ),

                IconButton(
                  onPressed: loading ? null : onRefresh,
                  icon: const Icon(
                    Icons.refresh,
                    color: green,
                  ),
                  tooltip: 'تحديث أسعار الذهب',
                ),
              ],
            ),

            const Divider(height: 20),

            if (loading && goldPrices == null)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: CircularProgressIndicator(
                    color: green,
                  ),
                ),
              ),

            if (error != null && goldPrices == null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),

            if (goldPrices != null) ...[
              ...goldPrices!.series.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _goldTitle(item.key),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkGreen,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              _goldUnit(item.unit),
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      Text(
                        '${_fmt(item.value)} د.ع',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: green,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 20),

              Text(
                'المصدر: ${goldPrices!.source}',
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'السوق: ${goldPrices!.market}',
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),

              if (goldPrices!.updatedAt != null) ...[
                const SizedBox(height: 5),

                Text(
                  'آخر تحديث: ${_dateTime(goldPrices!.updatedAt!.toLocal())}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: page,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: gold.withOpacity(0.6),
                  ),
                ),
                child: Text(
                  goldPrices!.note.isNotEmpty
                      ? goldPrices!.note
                      : 'الأسعار استرشادية وقد تختلف عن أسعار محلات الصاغة.',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              if (error != null) ...[
                const SizedBox(height: 8),

                Text(
                  error!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
class SettingsPage extends StatelessWidget {
  final DateTime? lastFetchedAt;
  final bool loading;
  final Future<void> Function() onRefresh;

  const SettingsPage({
    super.key,
    required this.lastFetchedAt,
    required this.loading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'الإعدادات',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: darkGreen,
          ),
        ),

        const SizedBox(height: 16),

        Card(
          child: ListTile(
            leading: const Icon(
              Icons.refresh,
              color: green,
            ),
            title: const Text('تحديث الأسعار'),
            subtitle: Text(
              loading
                  ? 'جارٍ تحديث البيانات...'
                  : 'اضغط لتحديث الأسعار الآن',
            ),
            trailing: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: green,
                    ),
                  )
                : const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),
            onTap: loading ? null : onRefresh,
          ),
        ),

        Card(
          child: ListTile(
            leading: const Icon(
              Icons.schedule,
              color: green,
            ),
            title: const Text('آخر تحديث'),
            subtitle: Text(
              lastFetchedAt == null
                  ? 'لم يتم جلب الأسعار بعد'
                  : _dateTime(lastFetchedAt!),
            ),
          ),
        ),

        Card(
          child: const ListTile(
            leading: Icon(
              Icons.info_outline,
              color: green,
            ),
            title: Text('عن التطبيق'),
            subtitle: Text(
              'البورصة العراقية\n'
              'متابعة أسعار الصرف في العراق',
            ),
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'المؤسس والمطور: ضرغام وتوت',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
