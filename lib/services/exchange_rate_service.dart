
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/exchange_rate.dart';

class ExchangeRateService {
  // ضع هنا رابط Cloudflare Worker الخاص بك
  static const String workerUrl =
    'https://iraqi-exchange-api.dhurgham2014.workers.dev';

  static const Duration timeout = Duration(seconds: 20);

  static Future<ExchangeRate> fetchUsdRate() async {
    final uri = Uri.parse('$workerUrl/rate/USD/IQD');

    final response = await http
        .get(uri, headers: {
          'Accept': 'application/json',
        })
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw Exception(
        'فشل جلب الأسعار: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body);

    final providers = data['providers'] as List?;

    if (providers == null || providers.isEmpty) {
      throw Exception('لا توجد بيانات أسعار متاحة');
    }

    final provider =
        providers.first as Map<String, dynamic>;

    final buy = (provider['bid'] as num?)?.toDouble();
    final sell = (provider['ask'] as num?)?.toDouble();

    if (buy == null || sell == null) {
      throw Exception('بيانات الشراء والبيع غير مكتملة');
    }

    return ExchangeRate(
      code: 'USD',
      name: 'الدولار الأمريكي',
      buy: buy,
      sell: sell,
    );
  }

  static Future<List<ExchangeRate>> fetchRates() async {
    final usd = await fetchUsdRate();
    return [usd];
  }

  static const List<ExchangeRate> usdByCity = [];

  static const List<ExchangeRate> globalCurrencies = [];
}
