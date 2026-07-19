<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Production Server Configuration
    |--------------------------------------------------------------------------
    |
    | Configuration for production deployment and database synchronization
    |
    */

    'adminer_url' => env('ADMINER_URL', 'https://yaquoicesoir.prigent.tech/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import='),
    
    'production_path' => env('PRODUCTION_PATH', base_path('../production')),
    
    'database' => [
        'host' => env('PRODUCTION_DB_HOST', 'localhost'),
        'port' => env('PRODUCTION_DB_PORT', 3306),
        'database' => env('PRODUCTION_DB_DATABASE', 'yaquoicesoir'),
        'username' => env('PRODUCTION_DB_USERNAME', 'yaquoicesoir'),
    ],
];
