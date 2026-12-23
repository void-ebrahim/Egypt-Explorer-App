import '../models/place.dart';

class _ArabicPlaceCopy {
  const _ArabicPlaceCopy({
    required this.name,
    required this.location,
    required this.category,
    required this.description,
    this.aliases = const [],
  });

  final String name;
  final String location;
  final String category;
  final String description;
  final List<String> aliases;
}

/// Local Arabic labels for the seeded Egypt catalogue.
/// User-created trip titles remain exactly as their author entered them.
class PlaceLocalizations {
  const PlaceLocalizations._();

  static const Map<int, _ArabicPlaceCopy> _arabic = {
    1: _ArabicPlaceCopy(
        name: 'أهرامات الجيزة',
        location: 'الجيزة، القاهرة',
        category: 'تاريخ',
        description:
            'آخر عجائب العالم القديم الباقية. استكشف أهرامات خوفو وخفرع ومنقرع في هضبة الجيزة.',
        aliases: ['الأهرامات', 'هرم خوفو']),
    2: _ArabicPlaceCopy(
        name: 'أبو الهول بالجيزة',
        location: 'الجيزة، القاهرة',
        category: 'تاريخ',
        description:
            'تمثال حجري ضخم بجسم أسد ورأس ملك، يحرس هضبة الجيزة منذ آلاف السنين.',
        aliases: ['أبو الهول', 'تمثال أبو الهول']),
    3: _ArabicPlaceCopy(
        name: 'المتحف المصري الكبير',
        location: 'الجيزة، القاهرة',
        category: 'متحف',
        description:
            'متحف آثار حديث يضم مجموعة توت عنخ آمون وتمثال رمسيس الثاني الضخم.',
        aliases: ['المتحف الكبير', 'gem']),
    4: _ArabicPlaceCopy(
        name: 'المتحف المصري',
        location: 'ميدان التحرير، القاهرة',
        category: 'متحف',
        description:
            'متحف تاريخي في ميدان التحرير يضم آلاف القطع من عصور مصر القديمة.',
        aliases: ['متحف التحرير']),
    5: _ArabicPlaceCopy(
        name: 'خان الخليلي',
        location: 'القاهرة الإسلامية',
        category: 'ثقافة',
        description:
            'سوق تاريخي تشتهر أزقته بالمشغولات والفوانيس والتوابل والمقاهي التقليدية.',
        aliases: ['السوق القديم']),
    6: _ArabicPlaceCopy(
        name: 'قلعة صلاح الدين',
        location: 'القاهرة القديمة',
        category: 'تاريخ',
        description:
            'قلعة من العصور الوسطى تضم مسجد محمد علي وتطل على مشاهد واسعة للقاهرة.',
        aliases: ['القلعة', 'قلعة القاهرة']),
    7: _ArabicPlaceCopy(
        name: 'معبد الكرنك',
        location: 'الأقصر',
        category: 'ثقافة',
        description:
            'مجمع معابد واسع يضم قاعة الأعمدة الكبرى ذات الأعمدة الحجرية الضخمة.',
        aliases: ['الكرنك']),
    8: _ArabicPlaceCopy(
        name: 'وادي الملوك',
        location: 'البر الغربي، الأقصر',
        category: 'تاريخ',
        description:
            'مقابر ملوك الدولة الحديثة، وفيها مقابر صخرية مزينة بالنقوش والألوان.',
        aliases: ['مقابر الملوك']),
    9: _ArabicPlaceCopy(
        name: 'معبد الأقصر',
        location: 'البر الشرقي، الأقصر',
        category: 'تاريخ',
        description:
            'معبد أثري في قلب الأقصر، ويزداد جماله وقت الغروب ويرتبط بالكرنك بطريق الكباش.',
        aliases: ['الأقصر القديمة']),
    10: _ArabicPlaceCopy(
        name: 'معبد حتشبسوت',
        location: 'الدير البحري، الأقصر',
        category: 'تاريخ',
        description:
            'معبد مدرج للملكة حتشبسوت، شُيّد بمحاذاة منحدرات صخرية في البر الغربي.',
        aliases: ['حتشبسوت']),
    11: _ArabicPlaceCopy(
        name: 'رحلة المنطاد',
        location: 'البر الغربي، الأقصر',
        category: 'مغامرة',
        description: 'رحلة عند شروق الشمس لمشاهدة المعابد والحقول من الجو.',
        aliases: ['منطاد الأقصر', 'بالون الأقصر']),
    12: _ArabicPlaceCopy(
        name: 'رحلة فلوكة في النيل',
        location: 'أسوان',
        category: 'مغامرة',
        description:
            'جولة بقارب شراعي تقليدي بين جزر النيل مع إطلالات على النهر والصحراء.',
        aliases: ['الفلوكة', 'فلوكة أسوان']),
    13: _ArabicPlaceCopy(
        name: 'معابد أبو سمبل',
        location: 'أبو سمبل، أسوان',
        category: 'تاريخ',
        description:
            'معبدان صخريان ضخمان لرمسيس الثاني والملكة نفرتاري نُقلا لحمايتهما من مياه البحيرة.',
        aliases: ['أبو سمبل']),
    14: _ArabicPlaceCopy(
        name: 'معبد فيلة',
        location: 'جزيرة أجيليكا، أسوان',
        category: 'ثقافة',
        description:
            'معبد جزيري مكرس للإلهة إيزيس، ويمكن الوصول إليه برحلة قصيرة بالقارب.',
        aliases: ['فيلة']),
    15: _ArabicPlaceCopy(
        name: 'القرية النوبية',
        location: 'غرب سهيل، أسوان',
        category: 'ثقافة',
        description:
            'قرية بألوان زاهية وموسيقى نوبية وبيوت مطلة على ضفة النيل.',
        aliases: ['قرية غرب سهيل']),
    16: _ArabicPlaceCopy(
        name: 'شعاب رأس محمد',
        location: 'شرم الشيخ',
        category: 'طبيعة',
        description:
            'محمية بحرية تشتهر بالشعاب المرجانية وتناسب الغطس ومشاهدة الحياة البحرية.',
        aliases: ['رأس محمد', 'محمية رأس محمد']),
    17: _ArabicPlaceCopy(
        name: 'جزيرة الجفتون',
        location: 'الغردقة',
        category: 'شاطئ',
        description:
            'جزيرة ذات رمال فاتحة ومياه صافية، ويمكن الوصول إليها برحلة قارب من الغردقة.',
        aliases: ['الجفتون']),
    18: _ArabicPlaceCopy(
        name: 'الثقب الأزرق بدهب',
        location: 'دهب، جنوب سيناء',
        category: 'مغامرة',
        description:
            'موقع بحري معروف تحيط به الشعاب، مع إطلالة على جبال سيناء.',
        aliases: ['الثقب الأزرق', 'البلو هول', 'دهب']),
    19: _ArabicPlaceCopy(
        name: 'رحلة سنوركل',
        location: 'خليج نعمة، شرم الشيخ',
        category: 'طبيعة',
        description:
            'رحلة بالقارب تتضمن محطات لمشاهدة الشعاب والأسماك الملونة.',
        aliases: ['رحلة غطس', 'سنوركل']),
    20: _ArabicPlaceCopy(
        name: 'مطعم 9 أهرامات',
        location: 'الجيزة',
        category: 'طعام',
        description:
            'مطعم على هضبة الجيزة يقدم أطعمة مصرية مع إطلالة مباشرة على الأهرامات.',
        aliases: ['مطعم الأهرامات']),
    21: _ArabicPlaceCopy(
        name: 'أبو السيد',
        location: 'الزمالك، القاهرة',
        category: 'طعام',
        description:
            'مطعم يقدم أطباقًا مصرية تقليدية في أجواء مستوحاة من القاهرة القديمة.',
        aliases: ['مطعم أبو السيد']),
    22: _ArabicPlaceCopy(
        name: 'مطعم صوفرا',
        location: 'الأقصر',
        category: 'طعام',
        description:
            'مطعم يقدم أكلات مصرية منزلية داخل منزل قديم مع جلسة على السطح.',
        aliases: ['صوفرا']),
    23: _ArabicPlaceCopy(
        name: 'مطعم نوبي',
        location: 'جزيرة إلفنتين، أسوان',
        category: 'طعام',
        description: 'أطباق نوبية تقليدية على ضفة النهر مع إطلالة على النيل.',
        aliases: ['مطعم أسوان النوبي']),
    24: _ArabicPlaceCopy(
        name: 'سوق أسماك البحر الأحمر',
        location: 'الغردقة',
        category: 'طعام',
        description:
            'مكان لاختيار الأسماك والمأكولات البحرية الطازجة وطلب إعدادها.',
        aliases: ['سوق السمك', 'أسماك الغردقة']),
  };

  static String name(Place place, {required bool arabic}) =>
      arabic ? (_arabic[place.id]?.name ?? place.name) : place.name;

  static String location(Place place, {required bool arabic}) =>
      arabic ? (_arabic[place.id]?.location ?? place.location) : place.location;

  static String category(Place place, {required bool arabic}) =>
      arabic ? (_arabic[place.id]?.category ?? place.category) : place.category;

  static String description(Place place, {required bool arabic}) => arabic
      ? (_arabic[place.id]?.description ?? place.description)
      : place.description;

  static bool matchesQuery(Place place, String query) {
    final String needle = _normalize(query);
    if (needle.isEmpty) return true;
    final _ArabicPlaceCopy? copy = _arabic[place.id];
    final Iterable<String> values = [
      place.name,
      place.city,
      place.location,
      place.category,
      if (copy != null) ...[
        copy.name,
        copy.location,
        copy.category,
        ...copy.aliases,
      ],
    ];
    return values.any((value) => _normalize(value).contains(needle));
  }

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .trim();
}
