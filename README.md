# Egypt Explorer – تطبيق كامل (Flutter + Supabase)

تطبيق سياحي لمصر: استكشاف الأماكن، تخطيط رحلة ذكي، خريطة حقيقية للمسار، مساعد محادثة (نفرتاري)، المفضلة، والملف الشخصي — مع حسابات حقيقية.

- **الواجهة:** Flutter (Dart) – نفس ألوان وتصميم الشاشات السبع.
- **الخلفية:** Supabase (قاعدة بيانات Postgres + تسجيل دخول + Edge Functions).
- **الذكاء:** قواعد بسيطة (Rules-based) بدون أي AI خارجي.
- **الخريطة:** OpenStreetMap حقيقية عبر `flutter_map`.

---

## 1) التشغيل

```bash
flutter pub gettt
flutter run -d chrome        # ويب
flutter run                  # أندرويد / iOS
flutter build web --release  # نسخة ويب للنشر
flutter test                 # اختبارات الوحدة
```

الـ Backend **منشور وشغّال بالفعل** على Supabase (مشروع `egypt-explorer`)، فالتطبيق يعمل مباشرة بدون أي إعداد إضافي.

**حساب تجريبي:** `apitest1@egyptexplorer.app` / `Test12345`، أو أنشئ حساباً جديداً من شاشة Create account.

---

## 2) الشاشات

| الشاشة                               | الملف                                                  | المصدر                                  |
| ------------------------------------ | ------------------------------------------------------ | --------------------------------------- |
| Home                                 | `lib/screens/home/home_screen.dart`                    | تصميم                                   |
| Explore                              | `lib/screens/explore/explore_screen.dart`              | تصميم                                   |
| Plan your trip                       | `lib/screens/plan/plan_trip_screen.dart`               | تصميم                                   |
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
├── migrations/            ← الجداول + الصلاحيات (RLS) + بيانات الأماكن الـ 24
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

### ج) الحالة المشتركة بين الشاشات

`ValueNotifier` بسيطة: `PlaceService.favoriteIds` (القلب يتحدّث في كل الشاشات)، و`ProfileService.profile` / `hasUnread` (نقطة الجرس)، و`AppNavigation.tab` (التنقل بين التبويبات).

### د) مسار التطبيق

`Splash` ← (مسجّل؟) ← `MainShell` (5 تبويبات) / وإلا `Login ⇄ Sign up` ← تسجيل الخروج يرجع إلى `Login`.

---

## 5) قاعدة البيانات

الجداول: `profiles`، `places` (24 مكاناً: القاهرة 8، الأقصر 6، أسوان 5، البحر الأحمر 5)، `favorites`، `visits`، `trips`، `trip_days`، `trip_stops`، `chat_messages`، `notifications`.
عند التسجيل يقوم Trigger (`handle_new_user`) بإنشاء الملف الشخصي وإشعار ترحيبي تلقائياً.

---

## 6) المفاتيح

`lib/core/supabase_config.dart`:

- `url` = `https://bgmlweshygytvuvsclqe.supabase.co`
- `publishableKey` = مفتاح **عام** مخصّص للتطبيقات، وآمن بفضل RLS.

⚠️ لا تضع أبداً مفتاح `service_role` داخل التطبيق.

**لنقل المشروع إلى حساب Supabase آخر:**

1. نفّذ ملفّي `supabase/migrations/*.sql` بالترتيب.
2. انشر الدالتين: `supabase functions deploy generate-trip --no-verify-jwt` و `assistant`.
3. فعّل Email signup، ويُفضّل تعطيل Confirm email أثناء التطوير.
4. ضع الـ URL والـ publishable key الجديدين في `supabase_config.dart`.

---

## 7) ما تم اختباره

- `flutter analyze` ← لا توجد مشاكل، و`flutter test` ← 6/6 ناجحة.
- اختبار شامل في المتصفح (End-to-end): تسجيل حساب جديد ← Home ← Explore (فلترة، بحث، مفضلة) ← توليد رحلة حقيقية ← حفظها ← خريطة المسار ← تفاصيل مكان ← "I've been here" ← المحادثة ← Profile و My trips و Favorites و Notifications ← تسجيل خروج ثم دخول.
