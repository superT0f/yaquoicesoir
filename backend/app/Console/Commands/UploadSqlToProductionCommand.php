<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\File;

class UploadSqlToProductionCommand extends Command
{
    protected $signature = 'upload:sql 
                            {--export : Generate SQL file before upload}
                            {--file= : Custom SQL file to upload}';

    protected $description = 'Upload SQL file to production server for Adminer import';

    private string $productionPath;
    private string $adminerUrl;

    public function handle()
    {
        $this->info("📤 Upload SQL to Production Server");
        $this->newLine();

        // Load configuration
        $this->productionPath = config('production.production_path');
        $this->adminerUrl = config('production.adminer_url');
        
        if (!is_dir($this->productionPath)) {
            $this->error("❌ Production directory not found: {$this->productionPath}");
            $this->info("💡 Run: make mount");
            return Command::FAILURE;
        }

        $mountCheck = shell_exec("mountpoint -q {$this->productionPath} && echo 'mounted' || echo 'not mounted'");
        if (trim($mountCheck) !== 'mounted') {
            $this->error("❌ Production is not mounted!");
            $this->info("💡 Run: make mount");
            return Command::FAILURE;
        }

        $this->info("✅ Production mounted at: {$this->productionPath}");

        // Export SQL if requested
        if ($this->option('export')) {
            $this->info("📊 Exporting database...");
            $this->call('export:sql', ['file' => base_path('../production_sync.sql')]);
        }

        // Determine source file - try .gz first, then .sql
        if ($this->option('file')) {
            $sourceFile = $this->option('file');
        } else {
            // Check for gzipped version first
            if (file_exists(base_path('../production_sync.sql.gz'))) {
                $sourceFile = base_path('../production_sync.sql.gz');
            } else {
                $sourceFile = base_path('../production_sync.sql');
            }
        }
        
        if (!file_exists($sourceFile)) {
            $this->error("❌ SQL file not found: {$sourceFile}");
            $this->info("💡 Run: php artisan export:sql");
            return Command::FAILURE;
        }

        $fileSize = filesize($sourceFile);
        $isGzipped = str_ends_with($sourceFile, '.gz');
        
        $this->info("📁 Source file: {$sourceFile}");
        $this->info("📦 Size: " . $this->formatBytes($fileSize));
        if ($isGzipped) {
            $this->info("🗜️  Compressed: Yes (gzip)");
        }

        // Generate filename - fixed name for Adminer
        $filename = "adminer.sql.gz";
        $adminerDir = $this->productionPath . '/_adminer';
        
        // Create _adminer directory if it doesn't exist
        if (!is_dir($adminerDir)) {
            mkdir($adminerDir, 0755, true);
            $this->info("📁 Created _adminer directory");
        }
        
        $destinationPath = $adminerDir . '/' . $filename;

        // Copy to production
        $this->info("🚀 Uploading to production server...");
        
        if (!copy($sourceFile, $destinationPath)) {
            $this->error("❌ Failed to copy file to production");
            return Command::FAILURE;
        }

        $this->info("✅ File uploaded successfully!");
        $this->newLine();

        // Generate Adminer URL (file auto-detected)
        $adminerImportUrl = $this->adminerUrl;

        $this->info("╔══════════════════════════════════════════════════════════════════╗");
        $this->info("║              🌐 READY TO IMPORT VIA ADMINER! 🌐                  ║");
        $this->info("╚══════════════════════════════════════════════════════════════════╝");
        $this->newLine();

        $this->info("📋 Open this URL in your browser:");
        $this->newLine();
        $this->line("   {$adminerImportUrl}");
        $this->newLine();

        $this->info("📋 In Adminer:");
        $this->info("   1. The file '{$filename}' is auto-detected");
        $this->info("   2. Click 'Execute' button");
        $this->info("   3. Wait for completion (~5-10 seconds)");
        $this->newLine();

        $this->info("✅ Expected result:");
        $this->info("   • Import: 16 queries executed OK.");
        $this->info("   • Channels: 457 rows");
        $this->info("   • Programmes: 465 rows (prime time)");
        $this->newLine();

        $this->info("✨ Ready! Open the URL above in your browser.");

        return Command::SUCCESS;
    }

    private function formatBytes($bytes): string
    {
        if ($bytes >= 1073741824) {
            return number_format($bytes / 1073741824, 2) . ' GB';
        } elseif ($bytes >= 1048576) {
            return number_format($bytes / 1048576, 2) . ' MB';
        } elseif ($bytes >= 1024) {
            return number_format($bytes / 1024, 2) . ' KB';
        }
        return $bytes . ' bytes';
    }
}
