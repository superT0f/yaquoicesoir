<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\File;

class SyncToProductionHttpCommand extends Command
{
    protected $signature = 'sync:production-http {--test : Test connection and token}';

    protected $description = 'Sync local database to production via HTTP POST';

    public function handle()
    {
        $this->info("🔄 Production HTTP Sync");
        $this->newLine();

        $token = env('SYNC_TOKEN');
        $productionUrl = 'https://yaquoicesoir.prigent.tech/api/sync_endpoint.php';

        if (!$token) {
            $this->error("❌ SYNC_TOKEN not found in .env");
            return Command::FAILURE;
        }

        $this->info("🌐 Production Endpoint: {$productionUrl}");

        if ($this->option('test')) {
            $this->info("🔌 Testing connection...");
            try {
                $response = Http::asMultipart()
                    ->post($productionUrl, [
                        'token' => $token,
                    ]);

                if ($response->successful()) {
                    $this->info("✅ Connection successful!");
                    $this->line("   Response: " . $response->body());
                    return Command::SUCCESS;
                } else {
                    $this->error("❌ Connection failed (HTTP {$response->status()})");
                    $this->line("   " . $response->body());
                    return Command::FAILURE;
                }
            } catch (\Exception $e) {
                $this->error("❌ Connection failed: " . $e->getMessage());
                return Command::FAILURE;
            }
        }

        // 1. Export SQL
        $this->info("📊 Exporting local database...");
        $sqlPath = base_path('../production_sync.sql.gz');
        $this->call('export:sql', ['file' => $sqlPath]);

        if (!File::exists($sqlPath)) {
            $this->error("❌ Export failed: File not found at {$sqlPath}");
            return Command::FAILURE;
        }

        $fileSize = filesize($sqlPath);
        $this->info("📦 File size: " . number_format($fileSize / 1024, 2) . " KB");

        // 2. Upload to Production
        $this->info("🚀 Uploading and syncing to production...");
        
        try {
            $response = Http::asMultipart()
                ->attach('sql_file', file_get_contents($sqlPath), 'production_sync.sql.gz')
                ->post($productionUrl, [
                    'token' => $token,
                ]);

            if ($response->successful()) {
                $data = $response->json();
                if ($data['success'] ?? false) {
                    $this->info("✅ Database sync completed!");
                    if ($data['images_triggered'] ?? false) {
                        $this->info("🖼️  Image download triggered on production.");
                    }
                    return Command::SUCCESS;
                } else {
                    $this->error("❌ Sync failed: " . ($data['message'] ?? 'Unknown error'));
                    return Command::FAILURE;
                }
            } else {
                $this->error("❌ HTTP Error {$response->status()}");
                $this->line($response->body());
                return Command::FAILURE;
            }
        } catch (\Exception $e) {
            $this->error("❌ Sync failed with exception: " . $e->getMessage());
            return Command::FAILURE;
        } finally {
            // Cleanup local file
            if (File::exists($sqlPath)) {
                // File::delete($sqlPath);
            }
        }
    }
}
