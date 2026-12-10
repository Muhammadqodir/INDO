# INDO

INDO is a platform that automates management of **property development**
(apartments, houses, offices) — from architectural design to ready / keys in hand.
"Development" in this project means real-estate construction, not software.

The repo was reset on 2026-12-09 and rebuilt from the approved mobile design: a Laravel API and
one Flutter app for two roles. The old website and app are in git history before the reset.

## Files

- `backend/` — Laravel 13 REST API (PHP 8.4), Sanctum bearer tokens.
- `app/` — the INDO Flutter app (iOS, Android, web, macOS) for clients and managers.
- `camera_lab/` — Flutter tool for testing the EZVIZ site cameras (CS-H7c dual lens); managers only.

## Languages

Uzbek (default), Russian, English. Uzbek uses the ‘ (U+2018) letter apostrophe, e.g. o‘, g‘.

## Roles

- **Manager** (`manager`) — runs everything: projects, stages and news, files, smeta, payments,
  expenses, cameras, people. Passes the `manage` and `cameras` gates.
- **Client** (`client`) — sees only projects they are attached to (`project_user`), read-only:
  home, files (except hidden ones), finance (except hidden expenses), stages and news, cameras.
- Users sign in with **login + password** (no email). Managers create users with a temporary
  password (`must_change_password`): the app forces a change at first sign-in. No SMS, no self-signup.
  The first manager is seeded from `ADMIN_LOGIN` / `ADMIN_PASSWORD` in `.env` (`php artisan db:seed`).

## Backend (`backend/`)

- API under `/api/v1`. Responses follow `Accept-Language` (uz default, ru, en). Our strings live in
  `lang/{en,ru,uz_Latn}/messages.php`, `fields.php`, `roles.php`, `notifications.php`.
- Layout: `app/Enums`, `Http/Controllers/Api/V1` (thin), `Http/Requests` (validation, `ApiRequest`
  base), `Http/Resources` (JSON shape, `withoutWrapping`), `Services` (`ProjectFinance`,
  `EstimateService`, `Notifier`, `Ezviz/EzvizClient`), `Support/Media` (signed file URLs).
- Gates (`AppServiceProvider`): `manage`, `view-project` (manager, or client of the project),
  `cameras`, `watch-camera` (manager, or client of the camera's project).
- Data: `projects` → `stages` (progress 0–100; project progress = average) → `estimate_lines`
  (smeta, soft-deleted, stable ids) with `estimate_versions` (JSON snapshot per save: v1, v2…);
  `payments` (planned → paid, receipt), `expenses` (qty × price, receipt photo, `visible_to_client`),
  `project_files` → `file_versions` (`is_hidden`), `project_updates` (news + photos + progress change),
  `cameras` (EZVIZ serial ↔ project) → `camera_snapshots`. Money is integer so‘m.
- Files are on the local disk under `storage/app/private/projects/{id}`; the API returns
  temporary signed `media/{kind}/{id}` URLs (6 h), so images work without the bearer token.
- Client notifications are Laravel database notifications (`ProjectEvent`), rendered in the reader's
  language at read time: news, stage progress, new file version, payment due / received, expense,
  camera offline. No push yet.
- Scheduler (`routes/console.php`, `INDO_TIMEZONE`, default Asia/Tashkent) — the server must run
  `php artisan schedule:work` (or cron `schedule:run`): `indo:camera-status` every 10 min,
  `indo:camera-snapshots` daily 12:00 (kept 30 days), `indo:payment-reminders` daily 09:00.
- Local DB is SQLite. Run: `php artisan serve`; test: `php artisan test`; style: `vendor/bin/pint`.
  Demo data: `php artisan db:seed --class=DemoSeeder` (refuses in production; managers `dilshod`,
  `sevara`, clients `aziz` and others, password `DEMO_PASSWORD`). Use `migrate`, not `migrate:fresh`,
  on a DB that holds EZVIZ keys.
- `Dockerfile` (PHP 8.4 + Apache): data lives in `/var/www/html/storage` (mount a volume); the
  container migrates and ensures the admin on every start. CORS always allows `https://camera.indo.uz`.

## Cameras (EZVIZ)

- The API holds the EZVIZ AppKey/AppSecret. Managers enter them once in the app (Kameralar → EZVIZ
  keys) → `PUT ezviz/settings` verifies them with EZVIZ and stores them encrypted in `settings`
  (`EZVIZ_APP_KEY` / `EZVIZ_APP_SECRET` / `EZVIZ_REGION` env is a fallback). An AppKey only exists in
  its account's region (`EzvizClient::REGIONS`; elsewhere EZVIZ says 10017): auto-detected or picked.
  The secret is never returned. Never commit keys or camera verification codes.
- Routes: `ezviz/settings`, `cameras` (apiResource keyed by serial; EZVIZ's raw fields + `project_id`,
  `indo_name`), `projects/{id}/cameras`, `cameras/{serial}/live|capture|snapshots|ptz|encryption`,
  `cameras/player-token`. EZVIZ errors come back as `{message, ezviz_code}` (20007 offline, 20013 bound
  to another account).
- Cameras stream **H.265**: live URLs need `supportH265=1`. Native plays cloud HLS with media_kit (mpv);
  web uses EZVIZ's EZUIKit (`web/ezviz_player.js`) on `ezopen://open.ezviz.com/{serial}/{channel}[.hd].live`,
  which needs the **account-wide** player token. So web clients only get it when
  `INDO_SHARE_PLAYER_TOKEN=true`; otherwise the app shows a fresh snapshot every 15 s in the browser.
- A reset doesn't unbind a camera from another EZVIZ account; Wi-Fi setup needs EZVIZ's phone app.

## App (`app/`)

- Flutter 3.47, Riverpod 3 (`ProviderScope(retry: null)`: screens show errors with retry),
  go_router (`app/router.dart`, `StatefulShellRoute` per role), dio (`core/api.dart`),
  lucide icons, Inter (google_fonts 8 — 9 needs the new material_ui package).
- `--dart-define=API_BASE_URL=…` (default https://api.indo.uz; locally `http://localhost:8000`, Android
  emulator `http://10.0.2.2:8000`), optional `SUPPORT_URL` (help link on the profile).
- Strings: `lib/l10n/app_{uz,ru,en}.arb` (uz is the template; `flutter gen-l10n`, class `L`).
- Structure: `core/` (API, models, providers in `data.dart`, session/auth, formatting, file picking),
  `ui/` (tokens, theme, `AppPage`, shared widgets), `features/<area>/`, `app/` (router, shell).
- `AppPage` is every screen: large 32/700 title, fixed app bar that is transparent at the top; its blurred
  background, hairline and centered title fade in with the scroll position. Bar actions are icon-only circles
  (`NavIcon`, `NavBack`, `NavClose`; confirm = `NavIcon(primary: true)`), also in sheet headers (`SheetHeader`: × · title · ✓).
  Taps never ripple (`NoSplash`): use `Pressable` (`ui/pressable.dart`) — slight scale + light tint while held.
  Sheets: `showAppSheet` (radius 22, grab handle); form sheets use `SheetForm(header: SheetHeader(…), children: …)`,
  which pins the header and scrolls the rest (don't also pass `scrollable: true`). Transitions (`ui/transitions.dart`): Cupertino push on iOS/macOS,
  slide + fade elsewhere, forms (`fullscreenDialog`) rise from the bottom, tabs fade through (`TabSwitcher`).
  Below 1000 px wide: bottom tabs; wider: sidebar (`app/shell.dart`).
- Client tabs: Asosiy, Fayllar, Moliya, Bosqichlar, Kamera (+ project switcher, notifications,
  profile). Manager tabs: Loyihalar, Kameralar, "+" quick add, Odamlar, Profil; each project has a hub
  with stages/progress, finance (smeta editor → new version, payments, expenses with receipt), files
  (upload, new version, hide), cameras, settings.
- Multipart booleans must be sent as 1/0 (`flag()`); updates with files use POST + `_method=PUT`.

## Deployment

The API runs at **https://api.indo.uz** on the VPS `45.13.233.214` (Ubuntu 24.04), deployed 2026-12-10
with Docker Compose. No Coolify. SSH: `root@45.13.233.214` with key login. The Flutter web app and
Camera Lab are not deployed yet.

- `/opt/indo` on the server holds `docker-compose.yml` and `Caddyfile` (copies of `deploy/` in the repo),
  `backend/` (rsynced from the repo) and `.env` (server only, `chmod 600`, template `deploy/env.example`).
- Services: `api` (image `indo-api:latest` built from `backend/Dockerfile`; migrates + ensures the admin on
  start), `scheduler` (same image, `php artisan schedule:work` as www-data), `caddy` (Let's Encrypt HTTPS,
  proxies `api.indo.uz` → `api:80`; the only service with public ports). All `restart: unless-stopped`.
- Data: Docker volume `indo_storage` → `/var/www/html/storage` (SQLite + files). **Never** `docker compose down -v`
  or remove that volume. `indo_caddy_data` holds the certificates.
- Firewall: UFW allows only 22/tcp, 80/tcp, 443/tcp+udp. Before you change it, keep 22 allowed and test a
  new SSH session before closing the old one.
- DNS: `api.indo.uz`, `camera.indo.uz` and `indo.uz` all point at the VPS.

Redeploy the backend (from the repo root on your machine):

```bash
rsync -az --delete --exclude-from=backend/.dockerignore --exclude=.dockerignore backend/ root@45.13.233.214:/opt/indo/backend/
rsync -az deploy/docker-compose.yml deploy/Caddyfile root@45.13.233.214:/opt/indo/
ssh root@45.13.233.214 'cd /opt/indo && docker compose build api && docker compose up -d && docker image prune -f'
```

Check: `curl https://api.indo.uz/up`; logs: `docker compose logs -f api scheduler` (in `/opt/indo`);
artisan: `docker compose exec api php artisan …`. Back up by copying the `indo_storage` volume.
Env vars belong on the server, never in the repo; never commit server passwords, tokens or
production env values.
