# kurs-app

Mobil admin ilovasi — **Umidjon Ta'lim Markazi**ning Kurs-Bot tizimi uchun.

REST API: [`https://kurs-api.genix.uz`](https://kurs-api.genix.uz)

## Texnologiyalar

- **Flutter** 3.41+ (Dart 3.11)
- **Riverpod** — state management
- **Dio** — HTTP klient
- **go_router** — file-based routing + ShellRoute
- **fl_chart** — analitika grafiklari
- **google_fonts** (Inter) + Material 3

## Ekranlar

| Ekran | Tavsif |
|-------|--------|
| Dashboard | KPI kartalar, trend chart, top mavzular, xavotirli o'quvchilar |
| Foydalanuvchilar | Qidiruv + rol filtrlari, profil/tahrirlash |
| Guruhlar | CRUD |
| Vazifalar | CRUD, javob kaliti grid (1–100 savol), deadline |
| Topshiriqlar | Javoblar taqqosi, ball, komment |
| Reyting | Top-3 podium, period filtri |
| Sozlamalar | Mavzu (light/dark/system) |

## Ishga tushirish

```bash
flutter pub get
flutter run -d chrome     # web
flutter run -d macos      # macOS
flutter run -d ios        # iPhone (signing kerak)
flutter run               # Android
```

## Tuzilma

```
lib/
├── core/            # API client, theme, formatters
├── models/          # User, Group, Task, SubmittedTask, AdminStats, Rating
├── data/            # Repositories
├── providers/       # Riverpod state
├── router/          # go_router config
├── widgets/         # Shared UI
└── features/        # Dashboard, users, groups, tasks, submitted, leaderboard, settings
```
