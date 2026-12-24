# Egypt Explorer – تطبيق كامل (Flutter + Supabase)

تطبيق سياحي لمصر: استكشاف الأماكن، تخطيط رحلة ذكي، خريطة حقيقية للمسار، مساعد محادثة (نفرتاري)، المفضلة، والملف الشخصي — مع حسابات حقيقية.

- **الواجهة:** Flutter (Dart) – نفس ألوان وتصميم الشاشات السبع.
- **الخلفية:** Supabase (قاعدة بيانات Postgres + تسجيل دخول + Edge Functions).
- **الذكاء:** قواعد بسيطة (Rules-based) بدون أي AI خارجي.
- **الخريطة:** OpenStreetMap حقيقية عبر `flutter_map`.

---

## 1) التشغيل

```bash
flutter pub get
flutter run -d chrome        # ويب
flutter run                  # أندرويد / iOS
flutter build web --release  # نسخة ويب للنشر
flutter test                 # اختبارات الوحدة
```

يستخدم التطبيق عنوان Supabase ومفتاحاً عاماً من نوع publishable. يمكن إنشاء حساب من شاشة Create account. لا تضع مفاتيح server-side مثل service-role key داخل التطبيق أو المستودع.

أنشئ حساباً من شاشة Create account لتجربة التطبيق. لا ندرج كلمة مرور حساب داخل هذا المستودع.

### لقطات من إصدار Android

| تسجيل الدخول | إنشاء حساب |
| --- | --- |
| <img src="submission/screenshots/sign_in_smoke.png" alt="شاشة تسجيل الدخول" width="220"> | <img src="submission/screenshots/create_account_smoke.png" alt="شاشة إنشاء حساب" width="220"> |

### المكتبات الأساسية

| المكتبة | الاستخدام |
| --- | --- |
| `supabase_flutter` | المصادقة وقراءة البيانات واستدعاء وظائف الخادم |
| `flutter_map` و`latlong2` | عرض الأماكن والمسار وحساب المسافات |
| `flutter_localizations` | ترجمة واجهة Flutter ودعم اتجاه النص من اليمين لليسار |
| `url_launcher` | فتح روابط الملاحة من التطبيق |

---

## 2) الشاشات

| الشاشة                               | الملف                                                  | المصدر                                  |
| ------------------------------------ | ------------------------------------------------------ | --------------------------------------- |
| Home                                 | `lib/screens/home/home_screen.dart`                    | تصميم                                   |
| Explore                              | `lib/screens/explore/explore_screen.dart`              | تصميم                                   |
| Plan your trip                       | `lib/screens/plan/plan_trip_screen.dart`               | تصميم                                   |
| Manual trip editor                   | `lib/screens/plan/manual_trip_editor_screen.dart`      | إنشاء وتعديل رحلة مؤرخة من الأماكن     |
| Trip result                          | `lib/screens/trip/trip_result_screen.dart`             | تصميم                                   |
| Route map                            | `lib/screens/route/route_map_screen.dart`              | تصميم                                   |
| Chat assistant (rules-based)         | `lib/screens/chat/chat_screen.dart`                    | تصميم                                   |
| Profile                              | `lib/screens/profile/profile_screen.dart`              | تصميم                                   |
| Splash / Login / Sign up             | `lib/screens/splash`, `lib/screens/auth`               | إضافة ضرورية (حسابات)                   |
| Place details                        | `lib/screens/place/place_details_screen.dart`          | إضافة ضرورية (الضغط على مكان)           |
| Places map                           | `lib/screens/map/places_map_screen.dart`               | إضافة ضرورية (زر الخريطة / View on map) |
| My trips / Favorites / Notifications | `lib/screens/profile/…`, `lib/screens/notifications/…` | إضافة ضرورية (عناصر صفحة Profile)       |

كل الصفحات الإضافية تستخدم نفس الألوان (`AppColors`) والخطوط (`AppTextStyles`) والمكوّنات المشتركة (`widgets/`).

---

## 3) هيكل المشروع (طبقات بسيطة)

```
lib/
├── main.dart              ← تهيئة Supabase + MaterialApp
├── core/                  ← ألوان، خطوط، تنسيق أرقام، إعدادات Supabase، التنقل بين التبويبات
├── models/                ← Place, Trip/TripDay/TripStop, Profile, ChatMessage, AppNotification
├── services/              ← الطبقة الوحيدة التي تكلّم Supabase
├── widgets/               ← مكوّنات مشتركة (Bottom nav, PlaceCard, AppMap, …)
└── screens/               ← الشاشات (واجهة فقط)
supabase/
├── migrations/            ← مخطط الجداول + بيانات الأماكن + ترحيل أمامي لدوال Phase 3
└── functions/             ← generate-trip و assistant (TypeScript / Deno)
```

**القاعدة الذهبية:** `Screen → Service → Supabase`، ثم البيانات ترجع كـ `Model`.
الشاشة لا تعرف شيئاً عن قاعدة البيانات، بل تنادي دالة في Service فقط.

---

## 4) كيف تتواصل الواجهة مع الـ Backend؟

### أ) قراءة/كتابة مباشرة للجداول (PostgREST)

```dart
// PlaceService
final rows = await _db.from('places').select().order('rating', ascending: false);
await _db.from('favorites').insert({'place_id': placeId});
```

الأمان تضمنه **Row Level Security**: كل مستخدم يقرأ ويكتب **بياناته فقط** (مفضلة، رحلات، محادثات…). والأماكن مقروءة للجميع.

### ب) استدعاء Edge Function (المنطق الذكي على السيرفر)

```dart
// TripService
final response = await _db.functions.invoke('generate-trip', body: {
  'destination': 'Cairo & Luxor', 'days': 3, 'budget': 15000,
  'travelers': 2, 'start_city': 'Cairo', 'interests': ['History', 'Culture'],
});
```

| Function        | ماذا تفعل (خوارزمية بسيطة)                                                                                                                                                                                                  |
| --------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `generate-trip` | توزّع الأيام على المدن ← تختار أعلى الأماكن تقييماً التي تطابق الاهتمامات وتكون مفتوحة في الوقت المناسب ← تضع غداءً في 12:30 ← تحسب التكلفة × عدد المسافرين وتلتزم بالميزانية ← تحفظ الرحلة في `trips/trip_days/trip_stops` |
| `assistant`     | تبحث عن كلمات مفتاحية (Intent detection) مثل itinerary / best time / Red Sea / near … ← تبني رداً من قاعدة البيانات + أسئلة شائعة ← تحفظ الرسالتين في `chat_messages`                                                       |

### ج) حفظ الرحلات اليدوية

`ManualTripEditorScreen` يجمع تفاصيل الرحلة ومحطاتها، ثم يستدعي `TripService.saveTripPlan` دالة `save_trip_plan` في Supabase. تهيّئ ملفات migrations دوال حفظ الرحلات وإعادة ترتيب المحطات، مع قصر استدعائها على المستخدم المسجل. تحمي سياسات Row Level Security بيانات كل حساب.

### د) الحالة المشتركة بين الشاشات

`ValueNotifier` بسيطة: `PlaceService.favoriteIds` (القلب يتحدّث في كل الشاشات)، و`ProfileService.profile` / `hasUnread` (نقطة الجرس)، و`AppNavigation.tab` (التنقل بين التبويبات).

### هـ) مسار التطبيق

`Splash` ← (مسجّل؟) ← `MainShell` (5 تبويبات) / وإلا `Login ⇄ Sign up` ← تسجيل الخروج يرجع إلى `Login`.

---

## 5) قاعدة البيانات

الجداول: `profiles`، `places` (24 مكاناً: القاهرة 8، الأقصر 6، أسوان 5، البحر الأحمر 5)، `favorites`، `visits`، `trips`، `trip_days`، `trip_stops`، `chat_messages`، `notifications`.
عند التسجيل يقوم Trigger (`handle_new_user`) بإنشاء الملف الشخصي وإشعار ترحيبي تلقائياً.

---

## 6) إعداد Supabase

يخزّن الملف `lib/core/supabase_config.dart` عنوان Supabase ومفتاح `publishable` العام المستخدمين في التطبيق. استخدم قيماً مطابقة للمشروع عند إعداد نسخة محلية. هذا المفتاح مخصص للاستخدام من تطبيق العميل، بينما يجب إبقاء مفاتيح `secret` و`service_role` خارج التطبيق والمستودع.


---

## 7) التحقق

- نجحت اختبارات Flutter (`flutter test --no-pub`) واختبارات Node (`node --test`).
- انتهى تحليل Dart للمجلدين `lib` و`test` بلا ملاحظات.
- اجتازت شاشتا تسجيل الدخول وإنشاء الحساب فحصاً سريعاً على Android. لقطات الشاشة موجودة في `submission/screenshots/`.
- يتضمن المستودع اختبار SQL للسياسات وواجهات RPC ضمن معاملة متراجعة.
