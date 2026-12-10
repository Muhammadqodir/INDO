<?php

use Illuminate\Support\Facades\Schedule;

// Run `php artisan schedule:work` (or a cron calling schedule:run every minute) on the server.
$tz = config('indo.timezone');

Schedule::command('indo:camera-status')->everyTenMinutes()->withoutOverlapping();
Schedule::command('indo:camera-snapshots')->dailyAt('12:00')->timezone($tz)->withoutOverlapping();
Schedule::command('indo:payment-reminders')->dailyAt('09:00')->timezone($tz);
