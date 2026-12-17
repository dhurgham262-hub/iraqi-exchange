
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
      '${currency.code} - ${currency.name}',
    ),
  );
}).toList(),
onChanged: (value) {
  if (value != null) {
    setState(() {
      toCode = value;
    });
  }
},
),
                const SizedBox(height: 22),

const Text(
  'المبلغ',
  style: TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
  ),
),

const SizedBox(height: 8),

TextField(
  controller: controller,
  keyboardType: const TextInputType.numberWithOptions(
    decimal: true,
  ),
  decoration: const InputDecoration(
    border: OutlineInputBorder(),
    prefixIcon: Icon(
      Icons.edit,
      color: green,
    ),
    hintText: 'أدخل المبلغ',
  ),
),

const SizedBox(height: 22),

Container(
  width: double.infinity,
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(
    color: page,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: green.withOpacity(0.3)),
  ),
  child: Column(
    children: [
      const Text(
        'نتيجة التحويل',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: darkGreen,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        convertedAmount == null
            ? 'أدخل مبلغاً صحيحاً'
            : '${_fmt(convertedAmount)} $selectedTo',
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.bold,
          color: green,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        '1 $selectedFrom = ${_fmt(conversionRate)} $selectedTo',
        style: const TextStyle(
          color: darkGreen,
          fontSize: 14,
        ),
      ),
    ],
  ),
),
                const SizedBox(height: 16),

Text(
  'يتم التحويل اعتماداً على أسعار الشراء والبيع المعروضة في التطبيق.',
  textAlign: TextAlign.center,
  style: TextStyle(
    color: Colors.grey.shade700,
    fontSize: 12,
  ),
),
],
),
),
),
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
  final List<GoldPriceItem> goldPrices;
  final bool goldLoading;
  final String? goldError;

  const MarketsPage({
    super.key,
    required this.goldPrices,
    required this.goldLoading,
    required this.goldError,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: page,
      appBar: AppBar(
        title: const Text('الأسواق'),
        backgroundColor: darkGreen,
        foregroundColor: white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.account_balance,
                color: green,
                size: 32,
              ),
              title: const Text(
                'بورصة بغداد',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'متابعة أسعار العملات والذهب في العراق',
              ),
            ),
          ),

          const SizedBox(height: 16),

          GoldPricesCard(
            goldPrices: goldPrices,
            loading: goldLoading,
            error: goldError,
          ),

          const SizedBox(height: 16),
          GoldCalculatorCard(
  goldPrices: goldPrices,
),

const SizedBox(height: 20),
        ],
      ),
    );
  }
        }
        class GoldCalculatorCard extends StatefulWidget {
  final List<GoldPriceItem> goldPrices;

  const GoldCalculatorCard({
    super.key,
    required this.goldPrices,
  });

  @override
  State<GoldCalculatorCard> createState() =>
      _GoldCalculatorCardState();
}

class _GoldCalculatorCardState
    extends State<GoldCalculatorCard> {
  final TextEditingController weightController =
      TextEditingController();

  final TextEditingController makingFeeController =
      TextEditingController();

  int selectedKarat = 21;

  @override
  void dispose() {
    weightController.dispose();
    makingFeeController.dispose();
    super.dispose();
  }
        double get gramPrice {
    final key = selectedKarat == 21
        ? 'xau_iqd_g21'
        : 'xau_iqd_g24';

    for (final item in widget.goldPrices) {
      if (item.key == key &&
          item.unit == 'per_gram' &&
          item.value > 0) {
        return item.value.toDouble();
      }
    }

    return 0;
  }

  double? _parseNumber(String value) {
    final normalized = value
        .trim()
        .replaceAll(',', '')
        .replaceAll('٫', '.')
        .replaceAll('٬', '');

    return double.tryParse(normalized);
  }

  double get total {
    final weight = _parseNumber(weightController.text);
    final fee = _parseNumber(makingFeeController.text);

    if (weight == null || fee == null || gramPrice <= 0) {
      return 0;
    }

    return weight * (gramPrice + fee);
  }
        @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.calculate,
                  color: green,
                  size: 28,
                ),
                SizedBox(width: 10),
                Text(
                  'حاسبة الذهب',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: darkGreen,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Text(
              'اختر عيار الذهب',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<int>(
              value: selectedKarat,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.diamond,
                  color: gold,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 21,
                  child: Text('عيار 21'),
                ),
                DropdownMenuItem(
                  value: 24,
                  child: Text('عيار 24'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedKarat = value;
                  });
                }
              },
            ),

            const SizedBox(height: 14),

            Text(
              'سعر الغرام: ${_fmt(gramPrice)} دينار عراقي',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: green,
              ),
            ),
                        const SizedBox(height: 18),

            const Text(
              'وزن الذهب بالغرام',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.scale,
                  color: green,
                ),
                hintText: 'أدخل الوزن بالغرام',
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'أجور الصياغة لكل غرام',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: makingFeeController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.payments,
                  color: gold,
                ),
                hintText: 'أدخل أجور الصياغة للغرام الواحد',
              ),
            ),

            const SizedBox(height: 18),
                        Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: page,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: green.withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'الإجمالي التقريبي',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    '${_fmt(total)} دينار عراقي',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'الحساب يعتمد على سعر الغرام وأجور الصياغة التي تدخلها بنفسك. السعر استرشادي وقد يختلف عن سعر الصائغ.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
    }
