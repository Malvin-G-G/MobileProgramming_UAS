# MultiLingo

Dibuat sebagai UAS mata kuliah Mobile Programming.

## Features

- **Authentication**: register dan login dengan validation, password disimpan sebagai salted hash.
- **Onboarding**: tiga slide pengenalan (bisa di-skip) yang hanya tampil untuk user baru.
- **Language selection**: pilih bahasa yang dipelajari. English dan Japanese sudah tersedia, Korean dan Spanish masih *coming soon*.
- **Learning path**: 8 unit, masing-masing berisi 3 lesson (10 kata per lesson) dan 1 sesi review. Lesson dibuka secara berurutan.
- **Lesson**: tiga tipe soal, yaitu multiple choice, type the answer, dan match pairs, dengan feedback langsung setelah menekan **CHECK**.
- **Hearts**: maksimal 5, berkurang setiap jawaban salah, dan pulih otomatis 1 heart setiap 5 menit.
- **XP dan level**: 10 XP untuk setiap jawaban benar, naik 1 level setiap 100 XP.
- **Streak**: bertambah jika belajar di hari berurutan, kembali ke 1 jika terlewat lebih dari sehari.
- **Daily goal dan daily quests**: daily XP goal bisa diatur (10, 20, 30, atau 50 XP), plus quest harian dengan tombol **Claim**.
- **Achievements**: 9 achievement dengan popup saat berhasil di-unlock.
- **Leaderboard**: bubble di sisi kanan layar yang membuka panel peringkat. Rival di dalamnya adalah demo data dan bisa disembunyikan.
- **Dictionary**: kamus vocabulary dalam tiga bahasa (English, Japanese, Indonesian) dengan search dan **Favorites**. Favorites tersimpan per bahasa.
- **Statistics dan Profile**: ringkasan streak, jumlah lesson, level, serta pengaturan daily goal, change language, dan log out.
- **Navigation**: halaman utama bisa di-swipe kiri dan kanan dengan fade transition, dan custom navigation bar yang menampilkan bump pada tab yang dipilih.
- **Sound effects**: efek suara untuk jawaban benar dan salah, lesson selesai, achievement, favorite, tap, dan chirp saat splash screen.
- **Debug tools**: panel di halaman Profile untuk mengubah hearts, XP, streak, dan progress secara instan saat testing.

## Tech Stack

| Kebutuhan | Package |
| --- | --- |
| Framework | Flutter (Dart SDK `^3.13.5`) |
| State management | `flutter_riverpod` |
| Routing | `go_router` |
| Local database | `sqflite` (SQLite) |
| Simple settings | `shared_preferences` |
| Password hashing | `crypto` |
| Sound effects | `audioplayers` |

## Getting Started

### Prerequisites

- Flutter SDK dengan Dart `^3.13.5` atau lebih baru
- Android Studio atau VS Code dengan Flutter extension
- Emulator atau physical device (target utama: Android)

### Installation

```bash
git clone <repository-url>
cd MobileProgramming_UAS-main
flutter pub get
flutter run
```

### Run tests

```bash
flutter test
```

### Build APK

```bash
flutter build apk
```

## Project Structure

```
Directory structure:
└── malvin-g-g-mobileprogramming_uas/
    ├── README.md
    ├── analysis_options.yaml
    ├── pubspec.lock
    ├── pubspec.yaml
    ├── .metadata
    ├── android/
    │   ├── build.gradle.kts
    │   ├── gradle.properties
    │   ├── settings.gradle.kts
    │   ├── app/
    │   │   ├── build.gradle.kts
    │   │   └── src/
    │   │       ├── debug/
    │   │       │   └── AndroidManifest.xml
    │   │       ├── main/
    │   │       │   ├── AndroidManifest.xml
    │   │       │   ├── kotlin/
    │   │       │   │   └── com/
    │   │       │   │       └── example/
    │   │       │   │           └── uas_duolingo/
    │   │       │   │               └── MainActivity.kt
    │   │       │   └── res/
    │   │       │       ├── drawable/
    │   │       │       │   └── launch_background.xml
    │   │       │       ├── drawable-v21/
    │   │       │       │   └── launch_background.xml
    │   │       │       ├── values/
    │   │       │       │   └── styles.xml
    │   │       │       └── values-night/
    │   │       │           └── styles.xml
    │   │       └── profile/
    │   │           └── AndroidManifest.xml
    │   └── gradle/
    │       └── wrapper/
    │           └── gradle-wrapper.properties
    ├── ios/
    │   ├── Flutter/
    │   │   ├── AppFrameworkInfo.plist
    │   │   ├── Debug.xcconfig
    │   │   └── Release.xcconfig
    │   ├── Runner/
    │   │   ├── AppDelegate.swift
    │   │   ├── Info.plist
    │   │   ├── Runner-Bridging-Header.h
    │   │   ├── SceneDelegate.swift
    │   │   ├── Assets.xcassets/
    │   │   │   ├── AppIcon.appiconset/
    │   │   │   │   └── Contents.json
    │   │   │   └── LaunchImage.imageset/
    │   │   │       ├── README.md
    │   │   │       └── Contents.json
    │   │   └── Base.lproj/
    │   │       ├── LaunchScreen.storyboard
    │   │       └── Main.storyboard
    │   └── RunnerTests/
    │       └── RunnerTests.swift
    ├── lib/
    │   ├── app.dart
    │   ├── main.dart
    │   ├── core/
    │   │   ├── database/
    │   │   │   └── app_database.dart
    │   │   ├── providers/
    │   │   │   └── shared_prefs_provider.dart
    │   │   ├── router/
    │   │   │   ├── app_router.dart
    │   │   │   └── app_routes.dart
    │   │   ├── sound/
    │   │   │   └── sound_service.dart
    │   │   ├── theme/
    │   │   │   ├── app_colors.dart
    │   │   │   └── app_theme.dart
    │   │   └── widgets/
    │   │       └── prime.button.dart
    │   └── feature/
    │       ├── achievement/
    │       │   ├── achievement.dart
    │       │   ├── providers/
    │       │   │   └── achievement_provider.dart
    │       │   └── widgets/
    │       │       ├── achievement_watcher.dart
    │       │       └── achievements_section.dart
    │       ├── auth/
    │       │   ├── data/
    │       │   │   └── auth_repository.dart
    │       │   ├── providers/
    │       │   │   └── auth_provider.dart
    │       │   ├── screens/
    │       │   │   ├── login_screen.dart
    │       │   │   └── register_screen.dart
    │       │   └── widgets/
    │       │       └── auth_text_field.dart
    │       ├── home/
    │       │   ├── models/
    │       │   │   └── learning_node.dart
    │       │   ├── screen/
    │       │   │   ├── extra_screens.dart
    │       │   │   └── home_screen.dart
    │       │   └── widgets/
    │       │       ├── learning_path.dart
    │       │       ├── node_sheet.dart
    │       │       ├── path_node.dart
    │       │       └── stats_header.dart
    │       ├── languages/
    │       │   └── language_select/
    │       │       ├── models/
    │       │       │   └── language.dart
    │       │       ├── providers/
    │       │       │   └── language_provider.dart
    │       │       ├── screens/
    │       │       │   └── screen.dart
    │       │       └── widgets/
    │       │           └── tile.dart
    │       ├── leaderboard/
    │       │   ├── leaderboard_bubble.dart
    │       │   └── leaderboard_panel.dart
    │       ├── lesson/
    │       │   ├── data/
    │       │   │   ├── lesson_catalog.dart
    │       │   │   └── lesson_service.dart
    │       │   ├── providers/
    │       │   │   └── lesson_provider.dart
    │       │   └── screens/
    │       │       └── lesson_screen.dart
    │       ├── onboarding/
    │       │   └── {screens,providers}/
    │       │       ├── onboarding_provider.dart
    │       │       └── onboarding_screen.dart
    │       ├── profile/
    │       │   └── screen/
    │       │       └── profile_screen.dart
    │       ├── progress/
    │       │   ├── data/
    │       │   │   ├── progress_repository.dart
    │       │   │   └── progress_tool.dart
    │       │   ├── domain/
    │       │   │   └── streak_logic.dart
    │       │   └── providers/
    │       │       └── progress_provider.dart
    │       ├── splash/
    │       │   └── screens/
    │       │       └── splash_screen.dart
    │       └── statistic/
    │           └── statistics_screen.dart
    ├── linux/
    │   ├── CMakeLists.txt
    │   ├── flutter/
    │   │   ├── CMakeLists.txt
    │   │   ├── generated_plugin_registrant.cc
    │   │   ├── generated_plugin_registrant.h
    │   │   └── generated_plugins.cmake
    │   └── runner/
    │       ├── CMakeLists.txt
    │       ├── main.cc
    │       ├── my_application.cc
    │       └── my_application.h
    ├── macos/
    │   ├── Flutter/
    │   │   ├── Flutter-Debug.xcconfig
    │   │   ├── Flutter-Release.xcconfig
    │   │   └── GeneratedPluginRegistrant.swift
    │   ├── Runner/
    │   │   ├── AppDelegate.swift
    │   │   ├── DebugProfile.entitlements
    │   │   ├── Info.plist
    │   │   ├── MainFlutterWindow.swift
    │   │   ├── Release.entitlements
    │   │   ├── Assets.xcassets/
    │   │   │   └── AppIcon.appiconset/
    │   │   │       └── Contents.json
    │   │   ├── Base.lproj/
    │   │   │   └── MainMenu.xib
    │   │   └── Configs/
    │   │       ├── AppInfo.xcconfig
    │   │       ├── Debug.xcconfig
    │   │       ├── Release.xcconfig
    │   │       └── Warnings.xcconfig
    │   └── RunnerTests/
    │       └── RunnerTests.swift
    ├── test/
    │   └── streak_logic_test.dart
    ├── web/
    │   ├── index.html
    │   └── manifest.json
    └── windows/
        ├── CMakeLists.txt
        ├── flutter/
        │   ├── CMakeLists.txt
        │   ├── generated_plugin_registrant.cc
        │   ├── generated_plugin_registrant.h
        │   └── generated_plugins.cmake
        └── runner/
            ├── CMakeLists.txt
            ├── flutter_window.cpp
            ├── flutter_window.h
            ├── main.cpp
            ├── resource.h
            ├── runner.exe.manifest
            ├── Runner.rc
            ├── utils.cpp
            ├── utils.h
            ├── win32_window.cpp
            └── win32_window.h
```

## App Flow

```
Splash → Onboarding → Register / Login → Language Selection → Home → Lesson
```

Saat dibuka, splash screen mengecek status user: user baru diarahkan ke onboarding, sedangkan user yang sudah login langsung masuk ke Home. Home berisi empat tab: **Learn**, **Dictionary**, **Stats**, dan **Profile**.

## Game Rules

| Aturan | Nilai |
| --- | --- |
| XP per jawaban benar | 10 XP |
| XP per level | 100 XP |
| Maksimal hearts | 5 |
| Heart regeneration | 1 heart / 5 menit |
| Default daily goal | 30 XP |
| Pilihan daily goal | 10, 20, 30, 50 XP |

## Achievements

| Achievement | Syarat |
| --- | --- |
| First steps | Complete 1 lesson |
| Hard worker | Complete 5 lessons |
| Bookworm | Complete 10 lessons |
| XP collector | Earn 100 XP |
| XP machine | Earn 500 XP |
| Level up | Reach level 5 |
| Getting consistent | Reach a 3-day streak |
| Full week | Reach a 7-day streak |
| Goal reached | Reach your daily XP goal |

## Data Storage

Semua data disimpan **secara lokal** di device, tanpa server atau API.

**SQLite** (`multilingo.db`):

| Table | Isi |
| --- | --- |
| `users` | Akun user (username, email, password hash dan salt), XP, hearts, streak |
| `lesson_progress` | Progress lesson per user dan per bahasa |
| `daily_xp` | XP harian per user, untuk daily goal dan statistics |

**SharedPreferences** menyimpan pengaturan ringan, seperti favorites di Dictionary, achievement yang sudah di-unlock, dan preferensi leaderboard.

Konsekuensinya, app bisa dipakai **offline**, tetapi data hanya ada di satu device dan tidak ada sync antar device. Leaderboard juga hanya membandingkan akun yang ada di device yang sama, ditambah demo rivals.

## Testing

`test/streak_logic_test.dart` menguji logic streak:

- `dayKey`: format tanggal `yyyy-MM-dd` dan pergantian tahun
- `nextStreak`: lesson pertama, belajar berurutan, lesson kedua di hari yang sama, dan streak yang terputus
- `displayStreak`: streak yang masih ditampilkan jika terakhir belajar kemarin

## Known Limitations

- Korean dan Spanish belum tersedia.
- Belum ada pronunciation atau text-to-speech. Package `flutter_tts` dan `http` sudah ada di `pubspec.yaml`, tetapi belum dipakai di kode.
- Tidak ada cloud sync, login hanya memeriksa data lokal.

## Members 
- 535250005 Muhhamad Farrel
- 535250009 Malvin Grico Gunawan 
- 535230010 Vincent Joseph Putra 
- 535250034 Indry Rianto 
- 535250049 Fernando Hose Noble Effendi 
