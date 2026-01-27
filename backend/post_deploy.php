<?php

/**
 * Post-deployment script for Laravel application
 * This script calls a public endpoint on the production server to execute commands remotely
 */

// Security check - only allow execution from command line
// if (php_sapi_name() !== 'cli') {
//     die('This script must be run from command line.');
// }

// Check for secret key to prevent accidental execution
$secret = $_REQUEST['secret'] ?? '';
$requiredSecret = 'DEPLOY_SECRET_KEY_12345';

if ($secret !== $requiredSecret) {
    echo "ERROR: Invalid or missing secret key.\n";
    echo "Usage: php post_deploy.php $requiredSecret\n";
    exit(1);
}

echo "Starting post-deployment tasks on production server...\n";
echo "======================================================\n\n";

// Production server URL
$productionUrl = 'https://yaquoicesoir.prigent.site/api/post_deploy.php';

// Build the URL with the secret
$deployUrl = "$productionUrl?secret=$requiredSecret";

echo "Calling production server: $deployUrl\n\n";

// Execute the remote command using cURL
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $deployUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 300); // 5 minutes timeout

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$error = curl_error($ch);

curl_close($ch);

if ($error) {
    echo "ERROR: cURL error: $error\n";
    exit(1);
}

if ($httpCode >= 200 && $httpCode < 300) {
    echo "Response from production server:\n";
    echo "================================\n";
    echo $response . "\n";
    echo "================================\n\n";
    
    if (strpos($response, 'SUCCESS') !== false) {
        echo "✅ All post-deployment tasks completed successfully!\n";
        exit(0);
    } else {
        echo "⚠️  Server responded but tasks may have failed. Check the output above.\n";
        exit(1);
    }
} else {
    echo "ERROR: Server returned HTTP code: $httpCode\n";
    echo "Response: $response\n";
    exit(1);
}
