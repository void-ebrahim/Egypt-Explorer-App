import 'package:flutter/material.dart';

/// Small built-in dictionary for the app's English and Arabic interface.
/// Data received from Supabase, such as place names and trip titles, is kept as-is.
class AppStrings {
  const AppStrings._();

  static String text(BuildContext context, String english) {
    if (Localizations.localeOf(context).languageCode != 'ar') return english;
    return _arabic[english] ?? _translatePattern(english) ?? english;
  }

  static String? _translatePattern(String value) {
    final day = RegExp(r'^Day (\d+)$').firstMatch(value);
    if (day != null) return 'اليوم ${day.group(1)}';
    final days = RegExp(r'^(\d+) days?$').firstMatch(value);
    if (days != null) return 'عدد الأيام ${days.group(1)}';
    final travelers = RegExp(r'^(\d+) travelers?$').firstMatch(value);
    if (travelers != null) return '${travelers.group(1)} مسافر';
    final stops = RegExp(r'^(\d+) stops?$').firstMatch(value);
    if (stops != null) return '${stops.group(1)} محطات';
    final itinerary = RegExp(r'^(\d+) saved itineraries?$').firstMatch(value);
    if (itinerary != null) return '${itinerary.group(1)} خطط محفوظة';
    final places = RegExp(r'^(\d+) saved places?$').firstMatch(value);
    if (places != null) return '${places.group(1)} أماكن محفوظة';
    final experiences = RegExp(r'^(\d+) experiences?$').firstMatch(value);
    if (experiences != null) return '${experiences.group(1)} تجربة';
    final nights = RegExp(r'^(\d+) nights?$').firstMatch(value);
    if (nights != null) return '${nights.group(1)} ليلة';
    final placesCount = RegExp(r'^(\d+) places?$').firstMatch(value);
    if (placesCount != null) return '${placesCount.group(1)} أماكن';
    final minutes = RegExp(r'^(\d+) min$').firstMatch(value);
    if (minutes != null) return '${minutes.group(1)} دقيقة';
    final minutesAgo = RegExp(r'^(\d+) min ago$').firstMatch(value);
    if (minutesAgo != null) return 'منذ ${minutesAgo.group(1)} دقيقة';
    final hours = RegExp(r'^(\d+) h$').firstMatch(value);
    if (hours != null) return '${hours.group(1)} ساعة';
    final hoursAgo = RegExp(r'^(\d+) h ago$').firstMatch(value);
    if (hoursAgo != null) return 'منذ ${hoursAgo.group(1)} ساعة';
    final daysAgo = RegExp(r'^(\d+) days ago$').firstMatch(value);
    if (daysAgo != null) return 'منذ ${daysAgo.group(1)} أيام';
    return null;
  }

  static const Map<String, String> _arabic = {
    'JOIN EGYPT EXPLORER': 'انضم إلى مستكشف مصر',
    'Create account': 'إنشاء حساب',
    'Save trips, favorite places and chat with Nefertari.':
        'احفظ رحلاتك وأماكنك المفضلة وتحدث مع نفرتاري.',
    'Full name': 'الاسم بالكامل',
    'Email address': 'البريد الإلكتروني',
    'Password (6+ characters)': 'كلمة المرور (٦ أحرف على الأقل)',
    'Password': 'كلمة المرور',
    'WELCOME BACK': 'مرحبًا بعودتك',
    'Sign in': 'تسجيل الدخول',
    'Your trips, favorites and chats are waiting for you.':
        'رحلاتك وأماكنك المفضلة ومحادثاتك في انتظارك.',
    'DISCOVER EGYPT': 'اكتشف مصر',
    'No internet connection': 'لا يوجد اتصال بالإنترنت',
    'Try again': 'حاول مرة أخرى',
    'Explore': 'استكشف',
    'Home': 'الرئيسية',
    'Plan Trip': 'خطط لرحلة',
    'Plan your trip': 'خطط لرحلتك',
    'AI Assistant': 'المساعد الذكي',
    'New to Egypt Explorer? ': 'جديد في مستكشف مصر؟ ',
    'Already have an account? ': 'لديك حساب بالفعل؟ ',
    'Explore Egypt': 'استكشف مصر',
    'Hello': 'مرحبًا',
    'Search places, cities, experiences': 'ابحث عن أماكن ومدن وتجارب',
    'Categories': 'الفئات',
    'Popular places': 'أماكن شهيرة',
    'See all': 'عرض الكل',
    'AI PLANNER': 'مخطط ذكي',
    'Plan your perfect trip': 'خطط لرحلتك المثالية',
    'A personal itinerary in seconds': 'خطة رحلة تناسبك خلال ثوانٍ',
    'Plan a trip': 'خطط لرحلة',
    'Filter by category': 'تصفية حسب الفئة',
    'Sort by': 'ترتيب حسب',
    'Explore map': 'خريطة الاستكشاف',
    'Recommended': 'مقترح',
    'Top rated': 'الأعلى تقييمًا',
    'Lowest price': 'الأقل سعرًا',
    'All': 'الكل',
    'Historical': 'تاريخية',
    'Beaches': 'شواطئ',
    'Museums': 'متاحف',
    'Museum': 'متحف',
    'Beach': 'شاطئ',
    'Cairo': 'القاهرة',
    'Luxor': 'الأقصر',
    'Aswan': 'أسوان',
    'Red Sea': 'البحر الأحمر',
    'No experiences found': 'لم يتم العثور على تجارب',
    'Try another city, category or search word.':
        'جرّب مدينة أو فئة أو كلمة بحث أخرى.',
    'POWERED BY AI': 'مدعوم بالذكاء الاصطناعي',
    "Tell us what you love. We'll handle the details.":
        'أخبرنا بما تحب وسنتولى التخطيط.',
    'What are you into?': 'ما اهتماماتك؟',
    'Choose as many as you like': 'اختر ما يناسبك',
    'Generate my trip': 'أنشئ خطتي',
    'Build a trip manually': 'أنشئ رحلة يدويًا',
    'Where do you want to go?': 'إلى أين تريد الذهاب؟',
    'Trip duration': 'مدة الرحلة',
    'Your total budget': 'ميزانيتك الإجمالية',
    'Travelers': 'المسافرون',
    'Starting city': 'مدينة الانطلاق',
    'Cairo & Luxor': 'القاهرة والأقصر',
    '1 day': 'يوم واحد',
    '1 night': 'ليلة واحدة',
    '1 place': 'مكان واحد',
    '1 stop': 'محطة واحدة',
    'AI': 'ذكاء اصطناعي',
    'Smart planning': 'تخطيط ذكي',
    'Your route adapts to opening hours, distance, and budget.':
        'تراعي خطتك مواعيد العمل والمسافة والميزانية.',
    'Clear conversation': 'مسح المحادثة',
    'Nefertari\'s picks': 'اختيارات نفرتاري',
    'AI Travel Assistant · Online': 'مساعد السفر الذكي · متصل',
    'TODAY': 'اليوم',
    'TRY ASKING': 'جرّب أن تسأل',
    'Build a 3-day Cairo itinerary': 'أنشئ خطة للقاهرة لمدة ٣ أيام',
    'Best time to visit Luxor?': 'ما أفضل وقت لزيارة الأقصر؟',
    'Family-friendly Red Sea resorts': 'منتجعات البحر الأحمر المناسبة للعائلات',
    'Ask about Egypt…': 'اسأل عن مصر…',
    'Photo questions are coming soon. Please type your question.':
        'إرسال الأسئلة بالصور سيتوفر قريبًا. اكتب سؤالك من فضلك.',
    'View on map': 'عرض على الخريطة',
    'Ticket': 'التذكرة',
    'Duration': 'المدة',
    'Open': 'مفتوح',
    'About': 'نبذة',
    'History': 'التاريخ',
    'Culture': 'الثقافة',
    'Adventure': 'المغامرة',
    'Food': 'الطعام',
    'Nature': 'الطبيعة',
    'Visited': 'تمت الزيارة',
    "I've been here": 'زرت هذا المكان',
    'Your account': 'حسابك',
    'Profile': 'الملف الشخصي',
    'Edit profile': 'تعديل الملف الشخصي',
    'Cancel': 'إلغاء',
    'Save': 'حفظ',
    'Language': 'اللغة',
    'Currency': 'العملة',
    'Sign out': 'تسجيل الخروج',
    'TRAVEL': 'السفر',
    'Travel': 'السفر',
    'My trips': 'رحلاتي',
    'Favorites': 'المفضلة',
    'PREFERENCES': 'التفضيلات',
    'Preferences': 'التفضيلات',
    'Notifications': 'الإشعارات',
    'Trips, offers & tips': 'الرحلات والعروض والنصائح',
    'Off': 'متوقف',
    'Sign in to another account': 'تسجيل الدخول إلى حساب آخر',
    'Trips': 'الرحلات',
    '1 saved itinerary': 'خطة واحدة محفوظة',
    '1 saved place': 'مكان واحد محفوظ',
    'Places visited': 'الأماكن التي زرتها',
    'Added to your visited places': 'تمت إضافة المكان إلى الأماكن التي زرتها',
    'Removed from visited places': 'تمت إزالة المكان من الأماكن التي زرتها',
    'Something went wrong. Please try again.':
        'حدث خطأ. حاول مرة أخرى من فضلك.',
    'Could not load places. Check your internet connection.':
        'تعذر تحميل الأماكن. تحقق من اتصالك بالإنترنت.',
    'Could not load places. Check your connection and try again.':
        'تعذر تحميل الأماكن. تحقق من اتصالك وحاول مرة أخرى.',
    'Could not load the conversation.': 'تعذر تحميل المحادثة.',
    'Could not load your account. Please try again.':
        'تعذر تحميل حسابك. حاول مرة أخرى.',
    'Please enter your email and password.':
        'أدخل البريد الإلكتروني وكلمة المرور.',
    'Please tell us where you want to go.': 'أخبرنا بالوجهة التي تريد زيارتها.',
    'Please enter a budget of at least 500 EGP.':
        'أدخل ميزانية لا تقل عن ٥٠٠ جنيه مصري.',
    'Category:': 'الفئة:',
    '1 experience': 'تجربة واحدة',
    'Explorer since': 'مستكشف منذ',
    'Traveler': 'مسافر',
    'Sort': 'ترتيب',
    'Free': 'مجاني',
    'estimated': 'تقديري',
    'View today\'s route': 'عرض مسار اليوم',
    'Delete trip': 'حذف الرحلة',
    'Delete this trip?': 'هل تريد حذف هذه الرحلة؟',
    'This removes the trip and its days and places.':
        'سيؤدي ذلك إلى حذف الرحلة وأيامها وأماكنها.',
    'Delete': 'حذف',
    'No stops found': 'لا توجد محطات',
    'Try a bigger budget or another destination.':
        'جرّب زيادة الميزانية أو اختيار وجهة أخرى.',
    'MADE FOR YOU': 'مخططة لك',
    'EST. TOTAL': 'الإجمالي التقديري',
    'Route': 'المسار',
    'DAY': 'اليوم',
    'DAY ESTIMATE': 'التكلفة التقديرية لليوم',
    'Within budget': 'ضمن الميزانية',
    'Over budget': 'تجاوز الميزانية',
    'Edit trip': 'تعديل الرحلة',
    'Saved': 'محفوظة',
    'Save trip': 'حفظ الرحلة',
    'Allow notifications': 'السماح بالإشعارات',
    'All caught up': 'لا توجد إشعارات جديدة',
    'New notifications will appear here.': 'ستظهر الإشعارات الجديدة هنا.',
    'Upcoming and current': 'القادمة والحالية',
    'Past': 'السابقة',
    'Delete notification': 'حذف الإشعار',
    'Could not delete notification. Please try again.':
        'تعذر حذف الإشعار. حاول مرة أخرى.',
    'No favorites yet': 'لا توجد أماكن مفضلة',
    'Tap the heart on any place to save it here.':
        'اضغط على القلب في أي مكان لحفظه هنا.',
    'places': 'أماكن',
    'Start': 'ابدأ',
    'highlights': 'أبرز المعالم',
    'Could not save the new order.': 'تعذر حفظ الترتيب الجديد.',
    'Could not open the maps app.': 'تعذر فتح تطبيق الخرائط.',
    'Just now': 'الآن',
    'Yesterday': 'أمس',
    'Nefertari is typing…': 'نفرتاري تكتب…',
    'Change time': 'تغيير الوقت',
    'Move to another day': 'النقل إلى يوم آخر',
    'Remove place': 'إزالة المكان',
    'Add place': 'إضافة مكان',
    'No places added yet.': 'لم تتم إضافة أماكن بعد.',
    'Retry': 'إعادة المحاولة',
    'Your days': 'أيام رحلتك',
    'Create a trip': 'إنشاء رحلة',
    'Save changes': 'حفظ التغييرات',
    'Category': 'الفئة',
    'No saved trips yet': 'لا توجد رحلات محفوظة بعد',
    'Generate a trip and tap "Save trip" to keep it here.':
        'أنشئ رحلة واضغط على "حفظ الرحلة" للاحتفاظ بها هنا.',
    'Choose a place for day': 'اختر مكانًا لليوم',
    'Move to day': 'نقل إلى اليوم',
    'Day': 'اليوم',
    'This place is already on day': 'هذا المكان موجود بالفعل في اليوم',
    'Enter a trip name.': 'أدخل اسم الرحلة.',
    'Enter a destination.': 'أدخل الوجهة.',
    'Enter a starting city.': 'أدخل مدينة الانطلاق.',
    'Trip duration must be between 1 and 14 days.':
        'يجب أن تكون مدة الرحلة بين يوم و١٤ يومًا.',
    'Travelers must be between 1 and 20.':
        'يجب أن يتراوح عدد المسافرين بين ١ و٢٠.',
    'Budget cannot be negative.': 'لا يمكن أن تكون الميزانية سالبة.',
    'Trip start date cannot be in the past.':
        'لا يمكن أن يكون تاريخ بداية الرحلة في الماضي.',
    'Move every place to a day within this trip.':
        'انقل كل مكان إلى يوم ضمن هذه الرحلة.',
    'Choose a valid start time for each place.':
        'اختر وقت بداية صحيحًا لكل مكان.',
    'A place can only appear once on the same day.':
        'يمكن أن يظهر المكان مرة واحدة فقط في اليوم نفسه.',
    'Could not save this trip. Your changes are still here; try again.':
        'تعذر حفظ الرحلة. ما زالت تغييراتك موجودة، حاول مرة أخرى.',
    'Budget · EGP': 'الميزانية · جنيه مصري',
    'Days': 'الأيام',
    'Move up': 'تحريك لأعلى',
    'Move down': 'تحريك لأسفل',
    'Stop options': 'خيارات المحطة',
    'per traveler': 'لكل مسافر',
    'Move or remove places from later days before shortening the trip.':
        'انقل أو أزل الأماكن من الأيام اللاحقة قبل تقليل مدة الرحلة.',
  };
}

extension AppStringTranslation on String {
  String tr(BuildContext context) => AppStrings.text(context, this);
}
