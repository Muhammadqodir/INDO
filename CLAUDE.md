# INDO

INDO is a platform that automates management of **property development**
(apartments, houses, offices) — from architectural design to ready / keys in hand.
"Development" in this project means real-estate construction, not software.

Right now the repo holds only the brand assets and the coming soon page at https://indo.uz.

## Files

- `index.html` — single-file coming soon page (inline CSS/JS, no build step).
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

## Deployment

Hosted on the INDO server via **Coolify** (not GitHub Pages).
- Coolify dashboard: https://panel.indo.uz
- Coolify project `INDO` → app `indo-website` (uuid `st6bqxapfklp7iaax7nbgghz`),
  static build pack, built from `main` of github.com/Muhammadqodir/INDO.
- Domains: `https://indo.uz` (primary), `https://www.indo.uz` redirects to it. HTTPS via Let's Encrypt (Traefik).
- Pushing to `main` does **not** auto-deploy yet. After pushing, redeploy with:

  ```bash
  COOLIFY_TOKEN_FILE=/path/to/coolify-api-token ./scripts/deploy.sh
  ```

  or press Redeploy in the Coolify UI.
- Never commit server passwords or the Coolify API token.
