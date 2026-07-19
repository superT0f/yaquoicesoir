<?php

/**
 * Production post-deployment endpoint
 * This file should be placed in the public directory and will execute commands when called with the correct secret
 */

// Security check - only allow execution with correct secret
$secret = $_GET['secret'] ?? '';
$requiredSecret = 'DEPLOY_SECRET_KEY_12345';

if ($secret !== $requiredSecret) {
    header('HTTP/1.1 403 Forbidden');
    die('Forbidden: Invalid or missing secret key.');
}

// Security check - only allow execution from specific domains (if needed)
$allowedReferers = ['yaquoicesoir.prigent.tech', 'localhost'];
$referer = parse_url($_SERVER['HTTP_REFERER'] ?? '', PHP_URL_HOST);
$host = $_SERVER['HTTP_HOST'] ?? '';

if (!in_array($host, $allowedReferers) && !in_array($referer, $allowedReferers)) {
    header('HTTP/1.1 403 Forbidden');
    die('Forbidden: Not allowed to execute from this host.');
}

// Set output to return
ob_start();

echo "Starting post-deployment tasks...\n";
echo "==================================\n\n";

$baseDir = __DIR__ . '/../';
// NOTE: pas de "composer install" ici — le vendor est synchronisé par rsync
// et composer dépasserait le timeout FPM (~240s) du gPaas.
$commands = [
    "cd $baseDir && php artisan migrate --force",
    "cd $baseDir && php artisan config:cache",
    "cd $baseDir && php artisan route:cache",
    "cd $baseDir && php artisan view:cache",
];

$success = true;

foreach ($commands as $i => $command) {
    echo "[$i] Executing: $command\n";
    
    $output = [];
    $returnVar = 0;
    
    exec($command . ' 2>&1', $output, $returnVar);
    
    if ($returnVar === 0) {
        echo "    ✓ Success\n";
    } else {
        echo "    ✗ Failed with return code $returnVar\n";
        echo "    Output:\n";
        foreach ($output as $line) {
            echo "      $line\n";
        }
        $success = false;
    }
    
    echo "\n";
}

if ($success) {
    echo "==================================\n";
    echo "SUCCESS: All post-deployment tasks completed!\n";
    exit(0);
} else {
    echo "==================================\n";
    echo "ERROR: Some post-deployment tasks failed!\n";
    exit(1);
}

// Get the output
$output = ob_get_clean();

// Return the output
header('Content-Type: text/plain');
echo $output;

exit(0);
