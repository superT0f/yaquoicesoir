<?php

return [

    'postmark' => [
        'token' => env('POSTMARK_TOKEN'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'resend' => [
        'key' => env('RESEND_KEY'),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

    'adminer_url' => env('ADMINER_URL', 'https://yaquoicesoir.prigent.site/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import='),

    'listen_notes' => [
        'key' => env('LISTEN_NOTES_API_KEY'),
    ],

];
