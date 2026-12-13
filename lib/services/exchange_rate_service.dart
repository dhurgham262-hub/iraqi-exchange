
import '../models/exchange_rate.dart';

/// بيانات تجريبية فقط وليست أسعار السوق الفعلية.
/// سيتم ربط مزود أسعار مرخص لاحقاً.
class ExchangeRateService {

  static const cities = <String>[
    'بغداد',
    'البصرة',
    'نينوى',
    'أربيل',
    'السليمانية',
    'دهوك',
    'كركوك',
    'ديالى',
    'الأنبار',
    'صلاح الدين',
    'بابل',
    'كربلاء',
    'النجف',
    'القادسية',
    'المثنى',
    'ذي قار',
    'ميسان',
    'واسط',
    'حلبجة',
  ];

  static const usdByCity = <String, ExchangeRate>{
    'بغداد': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149000, sell: 150000,
    ),
    'البصرة': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149200, sell: 150200,
    ),
    'نينوى': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149000, sell: 150000,
    ),
    'أربيل': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149300, sell: 150300,
    ),
    'السليمانية': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149300, sell: 150300,
    ),

    'دهوك': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149300, sell: 150300,
    ),
    'كركوك': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149000, sell: 150000,
    ),
    'ديالى': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149000, sell: 150000,
    ),
    'الأنبار': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149000, sell: 150000,
    ),
    'صلاح الدين': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149000, sell: 150000,
    ),
    'بابل': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149100, sell: 150100,
    ),
    'كربلاء': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149100, sell: 150100,
    ),
    'النجف': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149100, sell: 150100,
    ),
    'القادسية': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149100, sell: 150100,
    ),
    'المثنى': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149100, sell: 150100,
    ),
    'ذي قار': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149200, sell: 150200,
    ),
    'ميسان': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149200, sell: 150200,
    ),
    'واسط': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149100, sell: 150100,
    ),
    'حلبجة': ExchangeRate(
      code: 'USD', name: 'الدولار الأمريكي',
      buy: 149300, sell: 150300,
    ),
  };
  static const globalCurrencies = <ExchangeRate>[
    ExchangeRate(
      code: 'EUR',
      name: 'اليورو',
      buy: 161000,
      sell: 163000,
    ),
    ExchangeRate(
      code: 'GBP',
      name: 'الجنيه الإسترليني',
      buy: 188000,
      sell: 191000,
    ),
    ExchangeRate(
      code: 'KWD',
      name: 'الدينار الكويتي',
      buy: 480000,
      sell: 490000,
    ),
    ExchangeRate(
      code: 'SAR',
      name: 'الريال السعودي',
      buy: 39700,
      sell: 40100,
    ),
    ExchangeRate(
      code: 'AED',
      name: 'الدرهم الإماراتي',
      buy: 40500,
      sell: 40900,
    ),
    ExchangeRate(
      code: 'TRY',
      name: 'الليرة التركية',
      buy: 4300,
      sell: 4500,
    ),

    // أسعار غير متوفرة حالياً
    ExchangeRate(
      code: 'JOD',
      name: 'الدينار الأردني',
      buy: 0,
      sell: 0,
    ),
    ExchangeRate(
      code: 'IRT',
      name: 'التومان الإيراني',
      buy: 0,
      sell: 0,
    ),
  ];
  
  Future<Map<String, dynamic>> getDemoSnapshot(String city) async {
    return {
      'city': city,
      'usd': usdByCity[city]!,
      'currencies': globalCurrencies,
      'isDemo': true,
      'source': 'بيانات تجريبية محلية',
      'updatedAt': DateTime.now(),
    };
  }
}
