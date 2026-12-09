<?php

return [
    /*
    | First administrator, created by `php artisan db:seed`.
    */
    'admin' => [
        'name' => env('ADMIN_NAME', 'Administrator'),
        'login' => env('ADMIN_LOGIN', 'admin'),
        'password' => env('ADMIN_PASSWORD'),
    ],

    /*
    | Locales the API answers in (picked from the Accept-Language header).
    */
    'locales' => ['uz', 'ru', 'en'],

    /*
    | Project file uploads. Keep PHP's upload_max_filesize / post_max_size
    | (see backend/docker) at least this large.
    */
    'uploads' => [
        'max_kb' => (int) env('UPLOAD_MAX_KB', 204800),
        'extensions' => [
            'pdf', 'jpg', 'jpeg', 'png', 'webp', 'gif', 'heic', 'tif', 'tiff',
            'dwg', 'dxf', 'dwf', 'skp', 'rvt', 'rfa', 'ifc', 'pln', '3ds', 'max', 'obj', 'fbx',
            'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx', 'txt', 'csv',
            'zip', 'rar', '7z', 'mp4', 'mov',
        ],
    ],

    /*
    | EZVIZ Open Platform (site cameras). Keys are normally saved by an admin
    | in the app (settings table, encrypted); these env values are a fallback.
    */
    'ezviz' => [
        // global, us, eu, sg, in, sa — see EzvizClient::REGIONS.
        'region' => env('EZVIZ_REGION', 'global'),
        'app_key' => env('EZVIZ_APP_KEY'),
        'app_secret' => env('EZVIZ_APP_SECRET'),
    ],
];
