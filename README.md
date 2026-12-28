# FreshFlow 🌿

**Intelligent pantry tracking, meal planning & dynamic grocery management.**

FreshFlow helps you track the food in your fridge and pantry, get automated
expiry notifications, generate personalized recipes **strictly from the
ingredients you already have**, and auto-compile a smart shopping list from
low-stock, out-of-stock and planned-meal gaps.

The UI is built directly from the five supplied design screens — a fresh,
food-themed palette of **forest green** (brand) + **terracotta orange**
(call-to-action) over a cool near-white canvas, with traffic-light freshness
states (green / amber / red).

---

## ✨ Features

| Area | What it does |
| --- | --- |
| **Pantry tracking** | Add items with quantity, unit, category, purchase & expiry dates, barcode, price, photo. Search, filter by category and stock status, grouped sections. |
| **Expiry notifications** | A scheduled daily freshness check generates in-app + local push notifications for items expiring within your configurable warning window (default 3 days), plus expired and out-of-stock alerts. |
| **Recipe generation** | A built-in ingredient-matching engine ranks the recipe catalogue by how many of each recipe's ingredients are already in your pantry. One tap to "Generate Recipes" shows what you can cook right now, and which items you're missing. |
| **Smart shopping list** | Auto-compiled from running-low items, out-of-stock items, and ingredients missing from planned recipes — plus manual entries. Check off as you shop, clear when done. |
| **Meal planning** | A weekly planner: slot recipes into breakfast / lunch / dinner / snack for any day, mark meals as cooked, see weekly stats. |
| **Profile & settings** | Local profile, dietary preferences (vegetarian, vegan, pescatarian, gluten-free, dairy-free, low-sodium, no-peanuts), household-size portion scaling, notification rules, auto-shopping toggle, data export / clear. |
| **Onboarding & auth** | Three-step value onboarding, sign-up with dietary prefs & password strength, sign-in (local-first; swap in your API later). |

---

## 🎨 Design system (from the uploaded screens)

The app's visual language is centralized in `lib/core/theme/`:

- **`app_colors.dart`** — brand palette.
  - Forest green `#1B5E3B` (brand / success), terracotta `#B5440E` (CTA),
    background `#F0F4F8`, card white `#FFFFFF`, input fill `#EDF2F7`,
    mint `#DCF3E4`, peach `#FDE8DD`, freshness green/amber/red.
- **`app_typography.dart`** — Inter via `google_fonts`, full `TextTheme`.
- **`app_theme.dart`** — Material 3 `ThemeData` (cards radius 16, inputs 12,
  buttons 12, chips full-rounded, bottom nav styling).

Screen → upload mapping:

| Upload | Screen |
| --- | --- |
| `Main.jpg` | Home / dashboard (smart-fridge sync card, recipe hero, stat chips, in-stock + restock lists, floating quick-scan pill) |
| `Main-1.jpg` | Login (badge, form card, social buttons, stats banner) |
| `Main-2.jpg` | Pantry list (search, status dots, category chips, filter tabs, grouped sections) |
| `Main-3.jpg` | Profile (avatar, stats strip, dietary chips, settings rows, household stepper, save button) |
| `Container.jpg` | Sign-up (avatar upload, dietary chips, password strength, terms, trust badges) |

---

## 🧱 Tech stack

- **Flutter 3.27+** / **Dart 3.6+** (Material 3)
- **State management:** `provider` (ChangeNotifier per domain)
- **Persistence:** `shared_preferences` (settings) + JSON files in the app's
  documents directory via `path_provider` (pantry, recipes, meal plan,
  shopping, notifications, profile). No native DB → works on Android, iOS
  and desktop with zero extra setup.
- **Notifications:** `flutter_local_notifications` + `timezone`
- **Charts:** `fl_chart` · **Calendar:** `table_calendar`
- **Media:** `image_picker` · **Other:** `url_launcher`, `permission_handler`,
  `uuid`, `intl`, `google_fonts`, `shimmer`

---

## 📁 Project structure

```
lib/
  main.dart                     # entry point
  app.dart                      # root widget + provider wiring + route gate
  core/
    theme/                      # app_colors, app_typography, app_theme
    constants/app_constants.dart# constants + dietary prefs
    utils/date_utils.dart       # date formatting helpers
    services/bootstrap.dart     # startup orchestration
  models/                       # FoodItem, Category, Recipe, MealPlan,
                                # ShoppingItem, UserProfile, Notification, Freshness
  services/                     # PantryService, RecipeService (matching engine),
                                # ShoppingService (smart compiler),
                                # NotificationService, MealPlanService,
                                # AuthService, StorageService, SeedData
  providers/                    # one ChangeNotifier per service
  widgets/common/               # reusable: status_pill, stat_chip, buttons,
                                # text_fields, progress_bar, food_item_card,
                                # recipe_card, category_chip, layout, app_header
  screens/
    auth/                       # onboarding, login, signup
    home/home_screen.dart       # dashboard
    pantry/                     # pantry list, add item, item detail
    recipes/                    # recipes list, detail, generate-from-pantry
    meal_plan/meal_plan_screen.dart
    shopping/                   # shopping list, add item
    notifications/notifications_screen.dart
    profile/                    # profile, edit profile, settings
    main_shell.dart             # bottom-nav scaffold (5 tabs)
```

---

## 🚀 Getting started

### Prerequisites

- Flutter SDK **3.27+** (`flutter --version`)
- For Android: Android Studio / Android SDK (Java 17)
- For iOS: macOS + Xcode 15+

### Install & run

```bash
cd freshflow
flutter pub get
flutter run                  # pick a connected device/emulator
```

On first launch the app seeds a representative pantry and recipe catalogue so
every screen has real content. Clear it any time from **Profile → Settings →
Clear all data**.

### Run tests & static analysis

```bash
flutter test                 # 8 unit tests (freshness + FoodItem)
flutter analyze              # 0 errors, 0 warnings
```

---

## 📱 Building for deployment

### Android (APK / AAB)

```bash
flutter build apk --release          # installs-ready APK
flutter build appbundle --release    # for Google Play
```

Output: `build/app/outputs/flutter apk/` or `…/bundle/`.

**Configuration already set** in `android/app/build.gradle`:
- `applicationId = "com.freshflow.app"`
- `namespace = "com.freshflow.app"`
- `minSdk = 21`, `targetSdk = 34`, `compileSdk = 34`
- AGP 8.7, Gradle 8.10.2, Kotlin 1.9.24, Java 17, core-library desugaring

**Permissions** declared in `android/app/src/main/AndroidManifest.xml`:
camera, read media images, post notifications (Android 13+), schedule exact
alarm, internet.

#### Release signing (production)

1. Generate a keystore:
   ```bash
   keytool -genkey -v -keystore ~/freshflow.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias freshflow
   ```
2. Create `android/key.properties`:
   ```properties
   storePassword=••••
   keyPassword=••••
   keyAlias=freshflow
   storeFile=/Users/you/freshflow.jks
   ```
3. In `android/app/build.gradle`, replace the debug signing config in the
   `release` block with one that reads `key.properties`. (Both
   `key.properties` and `*.jks` are git-ignored.)

### iOS

```bash
cd ios && pod install && cd ..
flutter build ipa --release
```

Open `ios/Runner.xcworkspace` in Xcode to set your **Team** and **Bundle
Identifier** before uploading to App Store Connect. The `Info.plist` already
includes the camera & photo-library usage strings and background modes for
notifications.

---

## 🧠 How the recipe engine works

`RecipeService.rankedMatches()` walks every recipe (the built-in catalogue in
`services/seed_data.dart` plus any user recipes) and, for each ingredient,
checks whether a matching in-stock pantry item exists (case-insensitive,
substring-aware so "tomato" matches "Cherry Tomatoes"). It then sorts by:

1. cookable first (zero missing ingredients),
2. match fraction (have / total),
3. fewest missing ingredients.

Dietary preferences from the profile filter the candidate set (vegan,
vegetarian, pescatarian, gluten-free, dairy-free, low-sodium, no-peanuts).
The "Add missing" button feeds the missing ingredients into
`ShoppingService.compileSmart()` so the shopping list is auto-populated.

---

## 🔧 Customization

| Want to… | Edit |
| --- | --- |
| Change brand colours | `lib/core/theme/app_colors.dart` |
| Add recipes | `lib/services/seed_data.dart` (or use `RecipeProvider.addRecipe`) |
| Add food categories | `lib/models/category.dart` (`FoodCategory.all`) |
| Change expiry thresholds | `lib/models/freshness.dart` `computeFreshness()` |
| Wire a real backend | Replace `AuthService` + add an http client; services are singletons so swaps are localised |
| App icon & splash | Replace `android/.../mipmap-*` and `ios/Runner/Assets.xcassets/AppIcon.appiconset`; splash colour is `@color/forest_green` |

---

## ✅ Verified

- `flutter pub get` — 117 dependencies resolve cleanly.
- `flutter analyze` — **0 errors, 0 warnings** (48 informational style hints).
- `flutter test` — **8/8 tests pass** (freshness status transitions + FoodItem JSON round-trip).

> Note: a native APK/iOS build requires the Android SDK / Xcode toolchain on
> your machine; the codebase is configured for that out of the box. The
> project was verified for correctness with `flutter analyze` + `flutter test`
> on Flutter 3.27.1.

---

FreshFlow v1.0.0
