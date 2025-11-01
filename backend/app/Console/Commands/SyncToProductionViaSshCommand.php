<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Config;
use Symfony\Component\Process\Process;

class SyncToProductionViaSshCommand extends Command
{
    protected $signature = 'sync:production-ssh 
                            {--test : Test connection without syncing}
                            {--channels-only : Only sync channels}
                            {--programmes-only : Only sync programmes}';

    protected $description = 'Sync local data to production MySQL via SSH tunnel';

    private ?Process $sshTunnel = null;
    private int $localPort = 13306;

    public function handle()
    {
        $this->info("🔄 Production Database Sync via SSH Tunnel");
        $this->newLine();

        // Get SSH credentials from environment
        $sshHost = env('G_HOST') ?: getenv('G_HOST');
        $sshLogin = env('G_LOGIN') ?: getenv('G_LOGIN');
        $sshPassword = env('G_PASSWD') ?: getenv('G_PASSWD');

        if (!$sshHost || !$sshLogin || !$sshPassword) {
            $this->error("❌ Missing SSH credentials!");
            $this->info("Required environment variables: G_HOST, G_LOGIN, G_PASSWD");
            $this->info("These should be set in your shell environment.");
            return Command::FAILURE;
        }

        $this->info("📋 SSH Configuration:");
        $this->info("  Host: {$sshHost}");
        $this->info("  Login: {$sshLogin}");
        $this->newLine();

        // Create SSH tunnel
        if (!$this->createSshTunnel($sshHost, $sshLogin, $sshPassword)) {
            return Command::FAILURE;
        }

        try {
            // Test connection
            if (!$this->testConnection()) {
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

        } finally {
            $this->closeSshTunnel();
        }
    }

    private function createSshTunnel(string $host, string $login, string $password): bool
    {
        $this->info("🔌 Creating SSH tunnel...");

        // Check if tunnel is already running
        $checkProcess = Process::fromShellCommandline(
            "lsof -ti:{$this->localPort} 2>/dev/null || true"
        );
        $checkProcess->run();
        
        if ($checkProcess->getOutput()) {
            $this->warn("Port {$this->localPort} is already in use. Using existing tunnel.");
            return true;
        }

        // Create SSH tunnel using sshpass
        $sshCommand = sprintf(
            "sshpass -p %s ssh -o StrictHostKeyChecking=no -L %d:localhost:3306 -N %s@%s",
            escapeshellarg($password),
            $this->localPort,
            escapeshellarg($login),
            escapeshellarg($host)
        );

        $this->sshTunnel = Process::fromShellCommandline($sshCommand);
        $this->sshTunnel->setTimeout(null);
        $this->sshTunnel->start();

        // Wait for tunnel to establish
        sleep(2);

        if (!$this->sshTunnel->isRunning()) {
            $this->error("❌ Failed to create SSH tunnel");
            $this->error($this->sshTunnel->getErrorOutput());
            return false;
        }

        $this->info("✅ SSH tunnel created on port {$this->localPort}");
        return true;
    }

    private function closeSshTunnel(): void
    {
        if ($this->sshTunnel && $this->sshTunnel->isRunning()) {
            $this->info("🔌 Closing SSH tunnel...");
            $this->sshTunnel->stop();
        }
    }

    private function testConnection(): bool
    {
        $this->info("🔌 Testing production database connection...");

        try {
            Config::set('database.connections.production_ssh', [
                'driver' => 'mysql',
                'host' => '127.0.0.1',
                'port' => $this->localPort,
                'database' => 'yaquoicesoir',
                'username' => 'yaquoicesoir',
                'password' => '', // Will use local credentials from production
                'charset' => 'utf8mb4',
                'collation' => 'utf8mb4_unicode_ci',
                'prefix' => '',
                'strict' => true,
                'engine' => null,
            ]);

            DB::connection('production_ssh')->getPdo();
            $this->info("✅ Connected to production database");
            
            return true;
            
        } catch (\Exception $e) {
            $this->error("❌ Connection failed: " . $e->getMessage());
            $this->info("💡 Make sure MySQL is accessible on production server");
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
            unset($data['id']);

            $exists = DB::connection('production_ssh')
                ->table('channels')
                ->where('channel_id', $channel->channel_id)
                ->exists();

            if ($exists) {
                DB::connection('production_ssh')
                    ->table('channels')
                    ->where('channel_id', $channel->channel_id)
                    ->update($data);
                $updated++;
            } else {
                DB::connection('production_ssh')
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
        DB::connection('production_ssh')->table('programmes')->truncate();

        // Get local programmes
        $programmes = DB::connection('mysql')->table('programmes')->get();
        
        $bar = $this->output->createProgressBar($programmes->count());
        $bar->setFormat('Programmes: %current%/%max% [%bar%] %percent:3s%%');

        // Insert in batches
        $chunks = $programmes->chunk(500);
        
        foreach ($chunks as $chunk) {
            $data = $chunk->map(function ($programme) {
                $arr = (array) $programme;
                unset($arr['id']);
                return $arr;
            })->toArray();

            DB::connection('production_ssh')->table('programmes')->insert($data);
            $bar->advance(count($data));
        }

        $bar->finish();
        $this->newLine();
        $this->info("  ✅ Synced: {$programmes->count()} programmes");
    }
}
