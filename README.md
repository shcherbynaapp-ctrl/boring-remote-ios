# Boring Remote for Android TV (iPhone)

Тактильний ретро-пульт для телевізорів і приставок на Android TV / Google TV: колесо гучності з відчутними клацаннями, механічні кнопки, звук і вібрація. Назва на екрані iPhone: **BoringRemote**.

| Що | Значення |
|---|---|
| Bundle ID | `com.atv.boringremote` |
| SKU | `boringremote001` |
| Team ID | `K2D223J9QH` |
| Apple ID у App Store | `6844475501` |
| Версія | 1.0 (номер збірки задає `testflight.yml`) |
| Сайт | https://shcherbynaapp-ctrl.github.io/boring-remote-ios/ |

Працює з Sony, TCL, Philips (Android TV), Hisense (Google TV), Xiaomi, Chromecast with Google TV, Nvidia Shield, Mi Box. Не працює з Samsung (Tizen), LG (webOS), Hisense (VIDAA), Philips (Saphi, Titan OS), Roku, Fire TV.

## Структура

- `TVRemote/Protocol` — протокол Android TV Remote v2 (TLS, сполучення кодом на порту 6467, керування на 6466, пошук `_androidtvremote2._tcp`).
- `TVRemote/Views` — інтерфейс. `Localizable.xcstrings` — 50 мов.
- `appstore/locales.json` — тексти App Store на 50 мовах; `appstore/screenshots/headlines.json` — заголовки скріншотів.
- `.github/scripts/check_texts.py` — перевірка лімітів і ключових слів перед завантаженням.
- `.github/scripts/brand_assets.py` — малює іконку і шаблони скріншотів.
- `docs/` — сайт (головна, підтримка, конфіденційність) для GitHub Pages.

## Workflows (Actions → Run workflow)

| Workflow | Що робить |
|---|---|
| `build.yml` | Перевірочна збірка на кожен PR |
| `testflight.yml` | Збірка, підпис, TestFlight; сам реєструє застосунок у спільному Firebase |
| `firebase-app.yml` | Реєструє Bundle ID у спільному Firebase, показує, скільки застосунків із 30 зайнято |
| `firebase-analytics.yml` | Потік даних Analytics для iOS |
| `asc-setup.yml` | Ціна, доступність, рев'ю, TestFlight-група |
| `appstore-texts.yml` | Тексти App Store на 50 мовах |
| `screenshots.yml` | Скріншоти на всі мови |
| `release-audit.yml` | Що ще бракує для відправки |
| `submit-review.yml` | Відправка на рев'ю (спершу `dry_run = true`) |

Секрети (лише в GitHub Secrets, ніколи в чат чи репо): `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, `FIREBASE_SERVICE_ACCOUNT`.

Застосунок не пов'язаний з Google, Sony, TCL, Philips, Hisense чи Xiaomi.
