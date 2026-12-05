<?php

return [
    'shared_calendar_user' => env('SHARED_CALENDAR_USER'),
    'push' => [
        'subject' => env('WEB_PUSH_SUBJECT') ?: env('APP_URL'),
        'publicKey' => env('WEB_PUSH_PUBLIC_KEY'),
        'privateKey' => env('WEB_PUSH_PRIVATE_KEY'),
    ],
];
