<?php

return [
    /*
    | First manager, created by `php artisan db:seed`.
    */
    'admin' => [
        'name' => env('ADMIN_NAME', 'Menejer'),
        'login' => env('ADMIN_LOGIN', 'admin'),
        'password' => env('ADMIN_PASSWORD'),
    ],

    /*
    | Locales the API answers in (picked from the Accept-Language header).
    */
    'locales' => ['uz', 'ru', 'en'],

    /*
    | EZVIZ Open Platform (site cameras). Keys are normally saved by an admin
    | in the app (settings table, encrypted); these env values are a fallback.
    */
    'ezviz' => [
        // global, us, eu, sg, in, sa — see EzvizClient::REGIONS.
        'region' => env('EZVIZ_REGION', 'global'),
        'app_key' => env('EZVIZ_APP_KEY'),
        'app_secret' => env('EZVIZ_APP_SECRET'),

        // The web player (EZUIKit) needs an account-wide EZVIZ access token.
        // Off by default, so clients on the web see snapshots instead of live
        // video; the phone apps play per-camera HLS links and are unaffected.
        'share_player_token' => (bool) env('INDO_SHARE_PLAYER_TOKEN', false),
    ],

    /*
    | Timezone for scheduled jobs (daily camera pictures, payment reminders).
    */
    'timezone' => env('INDO_TIMEZONE', 'Asia/Tashkent'),

    /*
    | Shown in the app's Help row (Telegram).
    */
    'support_url' => env('INDO_SUPPORT_URL'),
];
