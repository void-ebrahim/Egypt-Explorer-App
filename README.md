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

إعداد التطبيق المحلي يشير إلى مشروع `ulnreozppjjafitcrmwc` مع مفتاحه publishable المطابق. سجل Supabase يحتوي migrations التأسيسية ومهاجرة Phase 3 رقم `20261222225342`. دوال حفظ الخطة اليدوية، حفظ الخطة المولدة، وإعادة ترتيب المحطات موجودة في المشروع الحي، ومقيدة بدور `authenticated`. تم تثبيت إصدار Android بعد إضافة صلاحية الإنترنت، وأكد المستخدم نجاح إنشاء الحساب والدخول. لا تُدرج بيانات اعتماد المستخدم في هذا المستودع.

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
| AI Assistant                         | `lib/screens/chat/chat_screen.dart`                    | تصميم                                   |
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

`ManualTripEditorScreen` يجمع تفاصيل الرحلة ومحطاتها، ثم `TripService.saveTripPlan` يستدعي `POST /rest/v1/rpc/save_trip_plan`. ملف الترحيل الأمامي `supabase/migrations/20261222225342_phase3_trip_rpcs_and_auth_function_privileges.sql` يحتوي تعريفات دوال الرحلات الثلاث. تم تطبيقه على مشروع Supabase الصحيح. اختبارات RPC وRLS transactional نجحت. ما زال يلزم إكمال تحقق CRUD والاستمرارية وإعادة الترتيب من داخل التطبيق بحسابين قبل اعتماد العرض النهائي.

### د) الحالة المشتركة بين الشاشات

`ValueNotifier` بسيطة: `PlaceService.favoriteIds` (القلب يتحدّث في كل الشاشات)، و`ProfileService.profile` / `hasUnread` (نقطة الجرس)، و`AppNavigation.tab` (التنقل بين التبويبات).

### هـ) مسار التطبيق

`Splash` ← (مسجّل؟) ← `MainShell` (5 تبويبات) / وإلا `Login ⇄ Sign up` ← تسجيل الخروج يرجع إلى `Login`.

---

## 5) قاعدة البيانات

الجداول: `profiles`، `places` (24 مكاناً: القاهرة 8، الأقصر 6، أسوان 5، البحر الأحمر 5)، `favorites`، `visits`، `trips`، `trip_days`، `trip_stops`، `chat_messages`، `notifications`.
عند التسجيل يقوم Trigger (`handle_new_user`) بإنشاء الملف الشخصي وإشعار ترحيبي تلقائياً.

---

## 6) المفاتيح

`lib/core/supabase_config.dart` currently contains:

- `url` = `https://ulnreozppjjafitcrmwc.supabase.co`
- `publishableKey` = publishable key عام مطابق للمشروع أعلاه.

The URL and publishable key were matched against the `egypt-explorer-final` project in the Supabase dashboard. Keep this public key paired with this URL; never place a secret or service-role key in the app.

⚠️ لا تضع أبداً مفتاح `service_role` داخل التطبيق.

**لنقل المشروع إلى حساب Supabase آخر:**

افحص سجل migrations في المشروع الجديد أولاً، ثم طبّق migrations التأسيسية والمرحلة الثالثة بالترتيب الذي ينقصه المشروع. مهاجرة Phase 3 الحالية هي `20261222225342_phase3_trip_rpcs_and_auth_function_privileges.sql`. طابق URL ومفتاح publishable معاً، وراجع كود Edge Functions قبل نشره.

---

## 7) ما تم اختباره

- `flutter test --no-pub` ← 38/38 ناجحة. `node --test` لاختبارات مولّد الرحلات والمساعد ← 9/9 ناجحة. تحليل Dart للمجلدين `lib` و`test` انتهى بلا ملاحظات.
- أُعيد بناء APK Release وتثبيته على محاكي Android بعد تصحيح URL والمفتاح. شاشتا الدخول وإنشاء الحساب والتحقق الفارغ نجحت، والتوقيع سليم. لقطات هذا الإصدار في `submission/screenshots/`.
- فحص Supabase الحي أكد وجود دوال Phase 3 الثلاث بصلاحيات authenticated وغياب تنفيذها عن anon. نجحت اختبارات RPC وRLS ضمن معاملة متراجعة. بقي اختبار الرحلات والاستمرارية من واجهة التطبيق وحسابين، ومراجعة مصدر Edge Functions المنشور الذي تعذر جلبه.
