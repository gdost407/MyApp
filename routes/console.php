<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;
use Minishlink\WebPush\VAPID;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('calendar:push-keys', function () {
    $xamppConfig = dirname(PHP_BINARY).'/extras/openssl/openssl.cnf';
    if (PHP_OS_FAMILY === 'Windows' && ! getenv('OPENSSL_CONF') && is_readable($xamppConfig)) {
        $key = openssl_pkey_new([
            'config' => $xamppConfig,
            'private_key_type' => OPENSSL_KEYTYPE_EC,
            'curve_name' => 'prime256v1',
        ]);
        $details = $key ? openssl_pkey_get_details($key) : false;
        $ec = $details['ec'] ?? [];
        if (! isset($ec['x'], $ec['y'], $ec['d'])) {
            $this->error('OpenSSL could not generate a P-256 key using the XAMPP configuration.');

            return 1;
        }

        $pad = static fn (string $value): string => str_pad($value, 32, "\0", STR_PAD_LEFT);
        $encode = static fn (string $value): string => rtrim(strtr(base64_encode($value), '+/', '-_'), '=');
        $keys = [
            'publicKey' => $encode("\x04".$pad($ec['x']).$pad($ec['y'])),
            'privateKey' => $encode($pad($ec['d'])),
        ];
    } else {
        $keys = VAPID::createVapidKeys();
    }
    $this->line('WEB_PUSH_PUBLIC_KEY='.$keys['publicKey']);
    $this->line('WEB_PUSH_PRIVATE_KEY='.$keys['privateKey']);
})->purpose('Generate Web Push keys for private server configuration');

Schedule::command('calendar:send-reminders')
    ->dailyAt('08:00')->timezone('Asia/Kolkata')->withoutOverlapping(30);
