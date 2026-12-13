import '../models/exchange_rate.dart';

/// Demo-only data source. Values are placeholders, NOT live Iraqi market prices.
/// Replace this class with the licensed provider API after confirming coverage,
/// commercial usage rights, and the provider's refresh policy.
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
    'بغداد': ExchangeRate(code: 'USD', name: 'الدولار الأمريكي', buy: 149000, sell: 150000),
    'البصرة': ExchangeRate(code: 'USD', name: 'الدولار الأمريكي', buy: 149200, sell: 150200),
    'أربيل': ExchangeRate(code: 'USD', name: 'الدولار الأمريكي', buy: 149300, sell: 150300),
    'النجف': ExchangeRate(code: 'USD', name: 'الدولار الأمريكي', buy: 149100, sell: 150100),
    'الموصل': ExchangeRate(code: 'USD', name: 'الدولار الأمريكي', buy: 149000, sell: 150000),
    'السليمانية': ExchangeRate(code: 'USD', name: 'الدولار الأمريكي', buy: 149300, sell: 150300),
  };

  // Illustrative conversion values only; not suitable for financial decisions.
  
static const globalCurrencies = <ExchangeRate>[
  ExchangeRate(code: 'EUR', name: 'اليورو', buy: 161000, sell: 163000),
  ExchangeRate(code: 'GBP', name: 'الجنيه الإسترليني', buy: 188000, sell: 191000),
  ExchangeRate(code: 'KWD', name: 'الدينار الكويتي', buy: 480000, sell: 490000),
  ExchangeRate(code: 'SAR', name: 'الريال السعودي', buy: 39700, sell: 40100),
  ExchangeRate(code: 'AED', name: 'الدرهم الإماراتي', buy: 40500, sell: 40900),
  ExchangeRate(code: 'TRY', name: 'الليرة التركية', buy: 4300, sell: 4500),

  // قيم مؤقتة للتطوير فقط وليست أسعار سوق فعلية
  ExchangeRate(code: 'JOD', name: 'الدينار الأردني', buy: 0, sell: 0),
  ExchangeRate(code: 'IRT', name: 'التومان الإيراني', buy: 0, sell: 0),
];


  Future<Map<String, dynamic>> getDemoSnapshot(String city) async {
    return {
      'city': city,
      'usd': usdByCity[city]!,
      'currencies': globalCurrencies,
      'isDemo': true,
      'source': 'بيانات تجريبية داخل التطبيق',
      'updatedAt': DateTime.now(),
    };
  }
}
