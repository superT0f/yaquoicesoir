<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Config;

class SyncToProductionCommand extends Command
{
    protected $signature = 'sync:production 
                            {--test : Test connection without syncing}
                            {--channels-only : Only sync channels}
                            {--programmes-only : Only sync programmes}';

    protected $description = 'Sync local data to production MySQL database';

    private array $productionConfig;

    public function handle()
    {
        $this->info("🔄 Production Database Sync");
        $this->newLine();

        // Load production configuration
        if (!$this->loadProductionConfig()) {
            return Command::FAILURE;
        }

        // Test connection
        if (!$this->testProductionConnection()) {
            return Command::FAILURE;
        }

        if ($this->option('test')) {
            $this->info("✅ Production database connection successful!");
            return Command::SUCCESS;
        }

        // Confirm sync
        if (!$this->confirm('⚠️  This will sync data to PRODUCTION. Continue?', false)) {
            $this->info("❌ Sync cancelled");
            return Command::SUCCESS;
        }

        // Perform sync
        return $this->syncData();
    }

    private function loadProductionConfig(): bool
    {
        $envFile = base_path('.env.production');
        
        if (!file_exists($envFile)) {
            $this->error("❌ Production config not found: {$envFile}");
            $this->info("💡 Create .env.production with your production database credentials");
            return false;
        }

        // Parse .env.production
        $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        $config = [];
        
        foreach ($lines as $line) {
            if (str_starts_with(trim($line), '#') || !str_contains($line, '=')) {
                continue;
            }
            
            [$key, $value] = explode('=', $line, 2);
            $key = trim($key);
            $value = trim($value, " \t\n\r\0\x0B\"'");
            
            if (str_starts_with($key, 'DB_')) {
                $config[$key] = $value;
            }
        }

        if (empty($config['DB_HOST']) || empty($config['DB_DATABASE'])) {
            $this->error("❌ Invalid production configuration");
            return false;
        }

        $this->productionConfig = $config;
        
        $this->info("📋 Production Database Config:");
        $this->info("  Host: " . $config['DB_HOST']);
        $this->info("  Database: " . $config['DB_DATABASE']);
        $this->info("  Username: " . $config['DB_USERNAME']);
        $this->newLine();

        return true;
    }

    private function testProductionConnection(): bool
    {
        $this->info("🔌 Testing production database connection...");

        try {
            Config::set('database.connections.production', [
                'driver' => 'mysql',
                'host' => $this->productionConfig['DB_HOST'],
                'port' => $this->productionConfig['DB_PORT'] ?? 3306,
                'database' => $this->productionConfig['DB_DATABASE'],
                'username' => $this->productionConfig['DB_USERNAME'],
                'password' => $this->productionConfig['DB_PASSWORD'],
                'charset' => 'utf8mb4',
                'collation' => 'utf8mb4_unicode_ci',
                'prefix' => '',
                'strict' => true,
                'engine' => null,
            ]);

            DB::connection('production')->getPdo();
            $this->info("✅ Connected to production database");
            
            return true;
            
        } catch (\Exception $e) {
            $this->error("❌ Connection failed: " . $e->getMessage());
            return false;
        }
    }

    private function syncData(): int
    {
        $startTime = now();

        try {
            // Sync channels
            if (!$this->option('programmes-only')) {
                $this->syncChannels();
            }

            // Sync programmes
            if (!$this->option('channels-only')) {
                $this->syncProgrammes();
            }

            $duration = $startTime->diffForHumans(now(), true);
            $this->newLine();
            $this->info("✅ Sync completed successfully!");
            $this->info("⏱️  Duration: {$duration}");

            return Command::SUCCESS;

        } catch (\Exception $e) {
            $this->error("❌ Sync failed: " . $e->getMessage());
            return Command::FAILURE;
        }
    }

    private function syncChannels(): void
    {
        $this->info("📺 Syncing channels...");

        $channels = DB::connection('mysql')->table('channels')->get();
        $bar = $this->output->createProgressBar($channels->count());
        $bar->setFormat('Channels: %current%/%max% [%bar%] %percent:3s%%');

        $synced = 0;
        $updated = 0;

        foreach ($channels as $channel) {
            $data = (array) $channel;
            unset($data['id']); // Let production auto-increment

            $exists = DB::connection('production')
                ->table('channels')
                ->where('channel_id', $channel->channel_id)
                ->exists();

            if ($exists) {
                DB::connection('production')
                    ->table('channels')
                    ->where('channel_id', $channel->channel_id)
                    ->update($data);
                $updated++;
            } else {
                DB::connection('production')
                    ->table('channels')
                    ->insert($data);
                $synced++;
            }

            $bar->advance();
        }

        $bar->finish();
        $this->newLine();
        $this->info("  ✅ Synced: {$synced} new, {$updated} updated");
    }

    private function syncProgrammes(): void
    {
        $this->info("🎬 Syncing programmes...");

        // Clear old programmes in production
        $this->info("  🗑️  Clearing old programmes...");
        DB::connection('production')->table('programmes')->truncate();

        // Get local programmes
        $programmes = DB::connection('mysql')->table('programmes')->get();
        
        $bar = $this->output->createProgressBar($programmes->count());
        $bar->setFormat('Programmes: %current%/%max% [%bar%] %percent:3s%%');

        // Insert in batches
        $chunks = $programmes->chunk(500);
        
        foreach ($chunks as $chunk) {
            $data = $chunk->map(function ($programme) {
                $arr = (array) $programme;
                unset($arr['id']); // Let production auto-increment
                return $arr;
            })->toArray();

            DB::connection('production')->table('programmes')->insert($data);
            $bar->advance(count($data));
        }

        $bar->finish();
        $this->newLine();
        $this->info("  ✅ Synced: {$programmes->count()} programmes");
    }
}
