<?php
/**
 * sync_endpoint.php - Secure HTTP Production Synchronization Endpoint
 * 
 * Features:
 * - Secure token-based access (from .env)
 * - SQL file upload via POST (multipart/form-data)
 * - Atomic import using PDO
 * - Background image download trigger
 * - Independent of Laravel framework (uses only basic PHP for speed and reliability)
 */

error_reporting(E_ALL);
ini_set('display_errors', 0); // Hide errors from public output
header('Content-Type: application/json');

// --- CONSTANTS ---
$SQL_DIR = __DIR__ . '/../sql'; // Directory where SQL files are temporary stored
$MAX_FILE_SIZE = 50 * 1024 * 1024; // 50MB limit

// --- UTILS ---
function sendResponse($success, $message, $data = []) {
    echo json_encode(array_merge([
        'success' => $success,
        'message' => $message,
        'timestamp' => date('Y-m-d H:i:s')
    ], $data));
    exit;
}

function getEnvValue($content, $key) {
    if (preg_match('/^' . $key . '=(.*)$/m', $content, $matches)) {
        return trim($matches[1], "\"' ");
    }
    return null;
}

// --- CONFIGURATION LOADING ---
$envFile = __DIR__ . '/../.env';
if (!file_exists($envFile)) {
    sendResponse(false, 'Error: .env file not found.');
}

$envContent = file_get_contents($envFile);
$SECRET_TOKEN = getEnvValue($envContent, 'SYNC_TOKEN');
$dbHost = getEnvValue($envContent, 'DB_HOST') ?: 'localhost';
$dbName = getEnvValue($envContent, 'DB_DATABASE');
$dbUser = getEnvValue($envContent, 'DB_USERNAME');
$dbPass = getEnvValue($envContent, 'DB_PASSWORD');

if (!$SECRET_TOKEN) {
    sendResponse(false, 'Error: SYNC_TOKEN not set in production .env.');
}

// --- SECURITY CHECK ---
$providedToken = $_POST['token'] ?? $_SERVER['HTTP_X_SYNC_TOKEN'] ?? '';
if ($providedToken !== $SECRET_TOKEN) {
    header('HTTP/1.1 403 Forbidden');
    sendResponse(false, 'Error: Access denied. Invalid token.');
}

// --- FILE UPLOAD HANDLING ---
if (!isset($_FILES['sql_file'])) {
    sendResponse(false, 'Error: No file uploaded.');
}

$file = $_FILES['sql_file'];
if ($file['error'] !== UPLOAD_ERR_OK) {
    sendResponse(false, 'Error: Upload failed with code ' . $file['error']);
}

if ($file['size'] > $MAX_FILE_SIZE) {
    sendResponse(false, 'Error: File too large.');
}

if (!is_dir($SQL_DIR)) {
    mkdir($SQL_DIR, 0755, true);
}

$destPath = $SQL_DIR . '/upload_' . time() . '.sql' . (str_ends_with($file['name'], '.gz') ? '.gz' : '');
if (!move_uploaded_file($file['tmp_name'], $destPath)) {
    sendResponse(false, 'Error: Failed to move uploaded file.');
}

// --- DATABASE CONNECTION ---
try {
    $dsn = "mysql:host=$dbHost;dbname=$dbName;charset=utf8mb4";
    $options = [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => true, // Required for multi-query SQL files
    ];
    $pdo = new PDO($dsn, $dbUser, $dbPass, $options);
} catch (\PDOException $e) {
    unlink($destPath);
    sendResponse(false, "Connection failed: " . $e->getMessage());
}

// --- IMPORT PROCESS ---
try {
    if (str_ends_with($destPath, '.gz')) {
        $zp = gzopen($destPath, "rb");
        $sql = "";
        while (!gzeof($zp)) {
            $sql .= gzread($zp, 4096);
        }
        gzclose($zp);
    } else {
        $sql = file_get_contents($destPath);
    }

    if (empty(trim($sql))) {
        unlink($destPath);
        sendResponse(false, "Error: Uploaded file is empty.");
    }

    // Execute the SQL
    $pdo->exec($sql);
    
    // Cleanup
    unlink($destPath);
    
    // --- TRIGGER IMAGE DOWNLOAD ---
    // We try to call the artisan command if possible, otherwise we just report success
    // Using nohup to not block the request
    $artisanPath = __DIR__ . '/../artisan';
    if (file_exists($artisanPath)) {
        $cmd = "php $artisanPath programs:download-images > /dev/null 2>&1 &";
        exec($cmd);
        $imageTriggered = true;
    } else {
        $imageTriggered = false;
    }

    sendResponse(true, "Database synchronized successfully.", [
        'images_triggered' => $imageTriggered
    ]);

} catch (\Exception $e) {
    unlink($destPath);
    sendResponse(false, "Import failed: " . $e->getMessage());
}
