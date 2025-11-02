<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;

class ImportSqlCommand extends Command
{
    protected $signature = 'import:sql 
                            {file? : SQL file path to import}';

    protected $description = 'Import SQL file directly to local database using mysql binary';

    public function handle()
    {
        $file = $this->argument('file') ?: storage_path('app/database_export.sql.gz');
        
        if (!file_exists($file)) {
            $this->error("File not found: {$file}");
            return Command::FAILURE;
        }

        $this->info("📥 Importing SQL file to local database...");
        $this->info("📁 File: {$file}");
        $this->newLine();

        // Get database configuration from .env
        $dbHost = config('database.connections.mysql.host');
        $dbPort = config('database.connections.mysql.port', 3306);
        $dbName = config('database.connections.mysql.database');
        $dbUser = config('database.connections.mysql.username');
        $dbPassword = config('database.connections.mysql.password');

        // Check if mysql binary is available
        exec('which mysql', $output, $returnCode);
        if ($returnCode !== 0) {
            $this->error("MySQL binary not found. Please install mysql-client.");
            return Command::FAILURE;
        }

        // Build mysql command
        $mysqlCmd = sprintf(
            'mysql -h%s -P%s -u%s -p%s %s',
            escapeshellarg($dbHost),
            escapeshellarg($dbPort),
            escapeshellarg($dbUser),
            escapeshellarg($dbPassword),
            escapeshellarg($dbName)
        );

        // Check if file is gzipped
        $isGzipped = str_ends_with($file, '.gz');
        
        if ($isGzipped) {
            $this->info("🗜️  Detected gzip compression, decompressing on-the-fly...");
            $cmd = sprintf('gunzip < %s | %s', escapeshellarg($file), $mysqlCmd);
        } else {
            $cmd = sprintf('%s < %s', $mysqlCmd, escapeshellarg($file));
        }

        // Execute import
        $this->info("⏳ Importing data...");
        
        $startTime = microtime(true);
        exec($cmd . ' 2>&1', $output, $returnCode);
        $duration = round(microtime(true) - $startTime, 2);

        if ($returnCode !== 0) {
            $this->error("Import failed!");
            $this->error("Error: " . implode("\n", $output));
            return Command::FAILURE;
        }

        $this->newLine();
        $this->info("✅ Import completed successfully!");
        $this->info("⏱️  Duration: {$duration}s");

        return Command::SUCCESS;
    }
}
