<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Picks the response language from Accept-Language (uz, ru, en).
 * Uzbek is the default; its translation files live in lang/uz_Latn.
 */
class SetLocaleFromHeader
{
    private const FILE_LOCALES = ['uz' => 'uz_Latn', 'ru' => 'ru', 'en' => 'en'];

    public function handle(Request $request, Closure $next): Response
    {
        $locale = $request->getPreferredLanguage(config('indo.locales')) ?? 'uz';

        app()->setLocale(self::FILE_LOCALES[$locale] ?? 'uz_Latn');

        $response = $next($request);
        $response->headers->set('Content-Language', $locale);

        return $response;
    }
}
