
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/exchange_rate.dart';

// بيانات سعر الذهب الواحد
class GoldPriceItem {
  final String key;
  final String label;
  final String unit;
  final double value;
  final double? changePct;

  const GoldPriceItem({
    required this.key,
    required this.label,
    required this.unit,
    required this.value,
    this.changePct,
  });
}

// بيانات الذهب القادمة من الخادم
class GoldPriceData {
  final String source;
  final String market;
  final String note;
  final String currency;
  final DateTime? updatedAt;
  final List<GoldPriceItem> series;

  const GoldPriceData({
    required this.source,
    required this.market,
    required this.note,
    required this.currency,
    required this.updatedAt,
    required this.series,
  });
}

class ExchangeRateService {
  static const String workerUrl =
      'https://iraqi-exchange-api.dhurgham2014.workers.dev';

  static const Duration timeout = Duration(seconds: 20);

  // جلب سعر الدولار: شراء وبيع
  static Future<ExchangeRate> fetchUsdRate() async {
    final uri = Uri.parse('$workerUrl/rate/USD/IQD');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(timeout);

    if (response.statusCode != 200) {
      throw Exception('تعذر جلب سعر الدولار: ${response.statusCode}');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final providers = data['providers'] as List?;

    if (providers == null || providers.isEmpty) {
      throw Exception('لا توجد أسعار دولار مخزنة حالياً');
    }

    final provider = providers.cast<Map<String, dynamic>>().firstWhere(
      (item) => item['key'] == 'XCHANGE',
      orElse: () => throw Exception('مصدر XCHANGE غير متوفر'),
    );

    final buy = (provider['bid'] as num?)?.toDouble();
    final sell = (provider['ask'] as num?)?.toDouble();

    if (buy == null || sell == null) {
      throw Exception('بيانات شراء وبيع الدولار غير مكتملة');
    }

    return ExchangeRate(
      code: 'USD',
      name: 'الدولار الأمريكي',
      buy: buy,
      sell: sell,
    );
  }

  // جلب أسعار العملات العالمية
  static Future<List<ExchangeRate>> fetchGlobalCurrencies() async {
    final uri = Uri.parse('$workerUrl/rates');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(timeout);

    if (response.statusCode != 200) {
      return [];
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final currencies = data['currencies'] as List?;

    if (currencies == null) {
      return [];
    }

    return currencies.map((item) {
      final currency = item as Map<String, dynamic>;
      final rate = (currency['rate'] as num).toDouble();

      return ExchangeRate(
        code: currency['code'] as String,
        name: currency['name'] as String,
        buy: rate,
        sell: rate,
      );
    }).toList();
  }

  // جلب أسعار الذهب من Cloudflare Worker
  static Future<GoldPriceData> fetchGoldPrices() async {
    final uri = Uri.parse('$workerUrl/gold');

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(timeout);

    if (response.statusCode != 200) {
      throw Exception('تعذر جلب أسعار الذهب: ${response.statusCode}');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final rawSeries = data['series'] as List?;

    if (rawSeries == null || rawSeries.isEmpty) {
      throw Exception('لا توجد أسعار ذهب متاحة حالياً');
    }

    final series = rawSeries.map((item) {
      final gold = item as Map<String, dynamic>;

      final value = (gold['value'] as num?)?.toDouble();

      if (value == null) {
        throw Exception('قيمة سعر الذهب غير مكتملة');
      }

      return GoldPriceItem(
        key: gold['key']?.toString() ?? '',
        label: gold['label']?.toString() ?? '',
        unit: gold['unit']?.toString() ?? '',
        value: value,
        changePct: (gold['change_pct'] as num?)?.toDouble(),
      );
    }).toList();

    return GoldPriceData(
      source: data['source']?.toString() ?? 'غير محدد',
      market: data['market']?.toString() ?? 'السوق العراقي',
      note: data['note']?.toString() ?? '',
      currency: data['currency']?.toString() ?? 'IQD',
      updatedAt: DateTime.tryParse(
        data['updatedAt']?.toString() ?? '',
      ),
      series: series,
    );
  }

  // جلب جميع أسعار العملات
  static Future<List<ExchangeRate>> fetchRates() async {
    final usd = await fetchUsdRate();

    List<ExchangeRate> global = [];

    try {
      global = await fetchGlobalCurrencies();
    } catch (_) {
      // عدم توفر العملات العالمية لا يمنع عرض سعر الدولار
    }

    return [usd, ...global];
  }

  static const List<ExchangeRate> usdByCity = [];
  static const List<ExchangeRate> globalCurrencies = [];
}
