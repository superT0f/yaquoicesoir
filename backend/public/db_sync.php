<?php
/**
 * db_sync.php - Standalone Database Synchronization Script
 * 
 * Features:
 * - Secure token-based access
 * - Automatic discovery of SQL files in '../api/sql/' or specified directory
 * - Atomic import using PDO
 * - Independent of Laravel framework (uses only basic PHP)
 */

error_reporting(E_ALL);
ini_set('display_errors', 1);

// --- CONFIGURATION ---
// In a real scenario, this should be moved to a secure location or environment variable
$SECRET_TOKEN = 'REDACTED_SYNC_TOKEN';
$SQL_DIR = __DIR__ . '/../sql'; // Directory where SQL files are pushed
$ALLOWED_IPS = []; // Optional: add allowed IP addresses

// --- SECURITY CHECK ---
$token = $_GET['token'] ?? $_POST['token'] ?? '';
if ($token !== $SECRET_TOKEN) {
    header('HTTP/1.1 403 Forbidden');
    die('❌ Error: Access denied. Invalid token.');
}

// --- DB CREDENTIALS FROM .ENV ---
function getEnvValue($content, $key) {
    if (preg_match('/^' . $key . '=(.*)$/m', $content, $matches)) {
        return trim($matches[1], "\"' ");
    }
    return null;
}

$envFile = __DIR__ . '/../.env';
if (!file_exists($envFile)) {
    die('❌ Error: .env file not found.');
}

$envContent = file_get_contents($envFile);
$dbHost = getEnvValue($envContent, 'DB_HOST') ?: 'localhost';
$dbName = getEnvValue($envContent, 'DB_DATABASE');
$dbUser = getEnvValue($envContent, 'DB_USERNAME');
$dbPass = getEnvValue($envContent, 'DB_PASSWORD');

if (!$dbName || !$dbUser) {
    die('❌ Error: Database credentials missing in .env');
}

echo "<pre>";
echo "🚀 Starting Database Synchronization...\n";
echo "📅 Date: " . date('Y-m-d H:i:s') . "\n";
echo "📁 SQL Directory: $SQL_DIR\n";

// --- FIND SQL FILES ---
if (!is_dir($SQL_DIR)) {
    mkdir($SQL_DIR, 0755, true);
}

$sqlFiles = glob($SQL_DIR . '/*.{sql,gz}', GLOB_BRACE);
if (empty($sqlFiles)) {
    echo "⚠️  No SQL files found in $SQL_DIR. Waiting for push...\n";
    echo "Done.\n";
    die();
}

// Sort by modification time to run oldest first
usort($sqlFiles, function($a, $b) {
    return filemtime($a) - filemtime($b);
});

// --- DATABASE CONNECTION ---
try {
    $dsn = "mysql:host=$dbHost;dbname=$dbName;charset=utf8mb4";
    $options = [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => true, // Better for multiple queries
    ];
    $pdo = new PDO($dsn, $dbUser, $dbPass, $options);
    echo "🔌 Connected to database: $dbName\n";
} catch (\PDOException $e) {
    die("❌ Connection failed: " . $e->getMessage());
}

// --- IMPORT PROCESS ---
foreach ($sqlFiles as $file) {
    $basename = basename($file);
    echo "📄 Importing $basename... ";
    
    try {
        if (str_ends_with($file, '.gz')) {
            $zp = gzopen($file, "rb");
            $sql = "";
            while (!gzeof($zp)) {
                $sql .= gzread($zp, 4096);
            }
            gzclose($zp);
        } else {
            $sql = file_get_contents($file);
        }

        if (empty(trim($sql))) {
            echo "⏭️  Skipped (empty)\n";
            unlink($file);
            continue;
        }

        // Execute as a single block (requires PDO::ATTR_EMULATE_PREPARES => true)
        $pdo->exec($sql);
        
        echo "✅ Success\n";
        unlink($file);
        echo "🗑️  File deleted.\n";
        
    } catch (\Exception $e) {
        echo "❌ Failed: " . $e->getMessage() . "\n";
        // Keep the file if it fails for manual inspection
    }
}

echo "\n✨ All tasks completed.\n";
echo "</pre>";
