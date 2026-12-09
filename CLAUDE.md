# INDO

INDO is a platform that automates management of **property development**
(apartments, houses, offices) — from architectural design to ready / keys in hand.
"Development" in this project means real-estate construction, not software.

The repo holds the coming soon page (https://indo.uz), the Laravel API (`backend/`),
the Flutter app (`app/`) and Camera Lab (`camera_lab/`), a standalone EZVIZ camera test tool.

## Files

- `index.html` — single-file coming soon page (inline CSS/JS, no build step).
- `backend/` — Laravel 13 REST API (PHP 8.4), Sanctum bearer tokens. See "Backend".
- `app/` — Flutter app (iOS, Android, web). See "App".
- `camera_lab/` — standalone Flutter tool (macOS, iOS, Android, web) for testing the EZVIZ site
  cameras (CS-H7c dual lens) before the camera feature lands in INDO. See "Camera Lab".
- `assets/logo*.svg`, `assets/mark*.svg`, `favicon.svg` — black & white logo.
  The O is half outlined, half solid: "from blueprint to built". Keep logo B/W.

## Languages

The page is trilingual: **Uzbek (default)**, Russian, English.
- Default markup in `index.html` is Uzbek; all strings live in the `I18N` object in the
  inline script. Any copy change must be made in all three languages (and in the Uzbek markup).
- Choice is saved in `localStorage` (`indo-lang`); `?lang=uz|ru|en` forces a language.
- Uzbek uses the ‘ (U+2018) letter apostrophe, e.g. o‘, g‘.
- Keep pipeline stage names short — they must fit five across at 375px width.
  Uzbek stages: Dizayn · Tasdiq · Qurilish · Pardoz · Tayyor.

## Roles

Two roles: `admin` and `foreman` (prorab). Accounts are created by an admin; people sign in
with **login + password** (no email).
- Admin: manages users and projects (obyektlar), uploads project files, assigns foremen
  (or creates a new one right from the assignment sheet).
- Foreman: read-only — sees only projects they are assigned to, with files and version history.

## Backend (`backend/`)

- API is versioned under `/api/v1`: `auth/login`, `auth/me`, `auth/logout`, `users` (apiResource),
  `projects` (apiResource; foremen get only assigned ones), `PUT projects/{p}/foremen`,
  `projects/{p}/files` (apiResource, scoped), `POST projects/{p}/files/{f}/versions`,
  `GET downloads/{version}` (signed, expiring link — no bearer token; used by `<img>`/browser).
- Project = stage (`design → approval → construction → finishing → ready`), address, foremen.
  `GET projects` adds `meta.stage_counts` (per stage, honours search, ignores the status filter).
  ProjectFile = category (`render`, `structure`, `schema`, `other`) + numbered versions; each upload
  is a new `ProjectFileVersion`, nothing is overwritten. Access rules live in `ProjectPolicy`.
- Files are stored on the `local` disk under `storage/app/private/projects/{project}/{file}/`.
  Upload limit: `UPLOAD_MAX_KB` (`config/indo.php`) and `docker/php.ini` — keep them in sync.
- Layout: `app/Enums/UserRole`, `Http/Controllers/Api/V1`, `Http/Requests` (validation),
  `Http/Resources` (JSON shape), `Policies` (authorization). Keep controllers thin.
- Responses follow `Accept-Language` (uz default, ru, en). Our strings live in
  `lang/{en,ru,uz_Latn}/messages.php`, `fields.php`, `roles.php`; the rest comes from laravel-lang.
- First admin is seeded from `ADMIN_LOGIN` / `ADMIN_PASSWORD` in `.env` (`php artisan db:seed`).
- Local DB is SQLite. Run: `php artisan serve`; test: `php artisan test`; style: `vendor/bin/pint`.
  Local seed adds demo foreman `prorab` / `password` and two projects.

## App (`app/`)

- Riverpod 3 (state), go_router (routing + auth redirects), Dio (HTTP), flutter_secure_storage (token).
- Feature-first: `lib/features/<feature>/{data,domain,application,presentation}`; shared code in `lib/core`.
  Tabs: Projects, People (admin only), More. Project and file detail pages are nested routes
  (`/projects/:id`, `/projects/:id/files/:fileId`) inside the shell with their own app bar; admin mutations go through `projectActionsProvider`.
- Design language "from blueprint to built" (UI kit in `lib/core/ui`, tokens in `app_colors.dart`):
  white sheet, ink black (the logo), concrete greys, `blueprint` grid line, and one hi-vis `signal`
  colour used only for the current stage / current version. Display face Barlow Semi Condensed
  (`displaySmall`, `headline*`, `titleLarge`) for names and titles; body is SF Pro / Inter.
  Stage = `StageMark` (ring filling clockwise like the logo's O: dashed → ¼ → ½ → ¾ → solid),
  `StagePipeline`, `StageOverview` (counts + filter), `StageChip` in `project_widgets.dart`.
  Projects still on paper get dashed outlines (`DashedOutline`, `AppCard(dashed:)`); missing renders
  show `BlueprintGrid` (`widgets/drafting.dart`). Lists are hairline `ListSection`/`ListRow`
  (`widgets/list_section.dart`), not boxed cards. Build screens from these; don't hardcode colors.
- Native feel (`lib/core/ui/motion.dart`): use `Motion` durations/curves, `Haptics` only for meaningful
  moments (selection changes, results — never every tap), `FadeSlideIn` for content appearing,
  `AppSpinner`/`LoadingBlock` (iOS spinner on Apple) and `SkeletonPulse`/`SkeletonBox` placeholders
  (`widgets/skeleton.dart`) instead of bare spinners for page loads. Respect reduce-motion.
- Feedback: `showToast(context, msg, type: ToastType.error)` (`widgets/toast.dart`, top on phones,
  bottom-right when wide); `showConfirmDialog` is a Cupertino alert on iOS. Tab pages pass `title` to
  `AppPage` (large title that collapses into a frosted bar; native pull-to-refresh); bars and the
  bottom action are translucent (`FrostedBar`) with content scrolling beneath.
- Fonts: SF Pro (system) in the iOS/macOS app, Inter (google_fonts) on web and Android.
- Strings: `lib/l10n/app_{uz,ru,en}.arb` → `flutter gen-l10n`. Every string goes in all three.
- Adaptive layout (`lib/core/ui/breakpoints.dart`): compact < 700 (phone: top bar + bottom tabs),
  medium 700–1099 (iPad portrait: side rail), expanded ≥ 1100 (desktop / iPad landscape: sidebar,
  project grid, two-column project and file pages). Width comes from `MediaQuery`; `AppPage` centres
  content using its own constraints. Open forms with `showAppSheet` (bottom sheet on phones, dialog
  when wide). On wide screens primary actions sit in the header / app bar, not pinned at the bottom.
  Detail routes live inside the shell, so the navigation stays visible.
- Release builds: bundle id / applicationId `uz.indo.app`. Android signs with `android/key.properties`
  (gitignored; keystore kept outside the repo, debug fallback without it). iOS:
  `flutter build ios --release --config-only --dart-define=API_BASE_URL=https://api.indo.uz`, then
  `xcodebuild … archive` and `xcodebuild -exportArchive -exportOptionsPlist ios/export/ExportOptions.plist`
  with `-allowProvisioningUpdates` and the App Store Connect API key (team ZFW7ZSJ2AX);
  bump the build number in `pubspec.yaml` for every TestFlight upload. App icon:
  `assets/icon/` → `dart run flutter_launcher_icons`.
- API host: `--dart-define=API_BASE_URL=https://…` (defaults to localhost:8000; 10.0.2.2 on Android emulator).
- Check: `flutter analyze` and `flutter test`. `.claude/launch.json` serves the API and a web build.

## Camera Lab (`camera_lab/`)

- Sign-in with INDO **admin** accounts (`auth/login`); everything goes through the API, which holds the
  EZVIZ AppKey/AppSecret. Admins enter the keys once in the app (EZVIZ keys) → `PUT ezviz/settings`
  verifies them with EZVIZ and stores them encrypted in the `settings` table (`EZVIZ_APP_KEY` /
  `EZVIZ_APP_SECRET` / `EZVIZ_REGION` env is a fallback). An AppKey only exists in its account's region
  (`EzvizClient::REGIONS`; elsewhere EZVIZ says 10017): the region is auto-detected or picked in the sheet. The secret is never returned. Never commit keys or camera
  verification codes.
- API (`can:cameras` gate = admins): `ezviz/settings` (GET/PUT/DELETE), `cameras` (apiResource keyed by
  serial; EZVIZ's raw fields), `cameras/{serial}/live|capture|ptz|encryption`, `cameras/player-token`.
  `App\Services\Ezviz\EzvizClient` caches the EZVIZ token and calls the `areaDomain` it returns; EZVIZ
  errors come back as `{message, ezviz_code}` (e.g. 20007 offline, 20013 bound to another account).
- Cameras stream **H.265**: live URLs need `supportH265=1` (otherwise a Chinese "not H264" placeholder).
  Native plays cloud HLS with media_kit (mpv) — AVPlayer can't decode H.265 in MPEG-TS. Web uses EZVIZ's
  EZUIKit player (`web/ezviz_player.js`, needs the player token) on
  `ezopen://open.ezviz.com/{serial}/{channel}[.hd].live`. `lib/live/live_video*.dart` picks per platform.
- `--dart-define=API_BASE_URL=…` (default https://api.indo.uz). A reset doesn't unbind a camera from
  another EZVIZ account; Wi-Fi setup needs EZVIZ's phone SDK, not the HTTP API.

## Deployment

Everything runs on the INDO server via **Coolify** (not GitHub Pages), project `INDO`, built from
`main` of github.com/Muhammadqodir/INDO. Dashboard: https://panel.indo.uz.

| Coolify app    | uuid                       | URL                 | Build                                  |
|----------------|----------------------------|---------------------|----------------------------------------|
| `indo-website` | `st6bqxapfklp7iaax7nbgghz` | https://indo.uz     | static, repo root (`.dockerignore` drops `backend/`, `app/`, `camera_lab/`) |
| `indo-api`     | `95n9hpcv1syvndw2afkbiws3` | https://api.indo.uz | `backend/Dockerfile` (PHP 8.4 + Apache) |
| `indo-app`     | `aynaxlff6zim3nl9yumxmc6p` | https://app.indo.uz | `app/Dockerfile` (Flutter 3.47 web → nginx) |
| `indo-camera`  | `uol8trbozlio0easkbnpymqr` | https://camera.indo.uz | `camera_lab/Dockerfile` (Flutter 3.47 web → nginx) |

- `www.indo.uz` redirects to `indo.uz`. HTTPS via Let's Encrypt (Traefik); `*.indo.uz` points at the server.
- API data (SQLite DB + uploaded files) is in the persistent volume mounted at
  `/var/www/html/storage`. The container migrates and ensures the admin (from `ADMIN_LOGIN` /
  `ADMIN_PASSWORD` env) on every start. Env vars are set in Coolify, not in the repo.
- Pushing to `main` does **not** auto-deploy. After pushing, redeploy an app with:

  ```bash
  APP_UUID=<uuid> COOLIFY_TOKEN_FILE=/path/to/coolify-api-token ./scripts/deploy.sh
  ```

  (`APP_UUID` defaults to the website) or press Redeploy in the Coolify UI.
- Never commit server passwords, the Coolify API token or production env values.
