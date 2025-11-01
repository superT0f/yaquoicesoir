<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;

class DownloadProgramImagesCommand extends Command
{
    protected $signature = 'programs:download-images 
                            {--placeholder-only : Only update missing images to placeholder}';

    protected $description = 'Download program images from external URLs';

    private const IMAGE_DIR = 'images/progs';
    private const PLACEHOLDER_URL = '/images/placeholders/default.jpg';
    
    private int $downloadedCount = 0;
    private int $failedCount = 0;
    private int $skippedCount = 0;

    public function handle()
    {
        if ($this->option('placeholder-only')) {
            return $this->updatePlaceholders();
        }

        $this->info("🔍 Finding programs with external image URLs...");

        $programs = DB::table('programmes')
            ->whereNotNull('icon_url')
            ->where('icon_url', '!=', '')
            ->where('icon_url', 'not like', '%/images/progs/%')
            ->select('id', 'icon_url', 'channel_id', 'title')
            ->get();

        $total = $programs->count();

        if ($total === 0) {
            $this->info("ℹ️  No programs with external images found");
            return Command::SUCCESS;
        }

        $this->info("📥 Found {$total} programs with external images");

        $imageDir = public_path(self::IMAGE_DIR);
        if (!is_dir($imageDir)) {
            mkdir($imageDir, 0755, true);
        }

        $bar = $this->output->createProgressBar($total);
        $bar->setFormat('Processing: %current%/%max% [%bar%] %percent:3s%% - D:%downloaded% F:%failed% S:%skipped%');
        $bar->setMessage($this->downloadedCount, 'downloaded');
        $bar->setMessage($this->failedCount, 'failed');
        $bar->setMessage($this->skippedCount, 'skipped');

        foreach ($programs as $program) {
            $localUrl = $this->downloadAndGetLocalUrl($program->icon_url, $program->channel_id);
            
            // Update database
            DB::table('programmes')
                ->where('id', $program->id)
                ->update(['icon_url' => $localUrl]);

            $bar->setMessage($this->downloadedCount, 'downloaded');
            $bar->setMessage($this->failedCount, 'failed');
            $bar->setMessage($this->skippedCount, 'skipped');
            $bar->advance();

            usleep(200000); // 200ms delay
        }

        $bar->finish();
        $this->newLine(2);

        $this->info("📊 Download Summary:");
        $this->info("  ✅ Downloaded: {$this->downloadedCount}");
        $this->info("  ❌ Failed: {$this->failedCount}");
        $this->info("  ⏭️  Skipped: {$this->skippedCount}");

        // Update remaining images to placeholder
        $this->updatePlaceholders();

        return Command::SUCCESS;
    }

    private function downloadAndGetLocalUrl(string $imageUrl, string $channelId): string
    {
        // Validate URL
        if (empty($imageUrl) || !str_starts_with($imageUrl, 'http')) {
            $this->skippedCount++;
            return self::PLACEHOLDER_URL;
        }

        // Generate filename
        $hash = substr(md5($imageUrl), 0, 10);
        $ext = pathinfo(parse_url($imageUrl, PHP_URL_PATH), PATHINFO_EXTENSION) ?: 'jpg';
        $filename = "{$hash}.{$ext}";
        $localPath = public_path(self::IMAGE_DIR . '/' . $filename);
        $localUrl = '/' . self::IMAGE_DIR . '/' . $filename;

        // Check if already downloaded
        if (file_exists($localPath)) {
            $this->skippedCount++;
            return $localUrl;
        }

        // Download image
        $success = false;
        $maxRetries = 2;

        for ($attempt = 0; $attempt < $maxRetries; $attempt++) {
            try {
                $response = Http::timeout(5)
                    ->withHeaders(['User-Agent' => 'Mozilla/5.0'])
                    ->get($imageUrl);

                if ($response->successful()) {
                    $contentType = $response->header('content-type');
                    
                    if (str_starts_with($contentType, 'image/')) {
                        file_put_contents($localPath, $response->body());
                        
                        if (filesize($localPath) > 0) {
                            $success = true;
                            break;
                        } else {
                            unlink($localPath);
                        }
                    }
                }
            } catch (\Exception $e) {
                // Retry
            }

            if ($attempt < $maxRetries - 1) {
                sleep(1);
            }
        }

        if ($success) {
            $this->downloadedCount++;
            return $localUrl;
        } else {
            $this->failedCount++;
            return self::PLACEHOLDER_URL;
        }
    }

    private function updatePlaceholders(): int
    {
        $this->info("🖼️  Updating missing images to placeholder...");

        $updated = DB::table('programmes')
            ->where(function ($query) {
                $query->whereNull('icon_url')
                    ->orWhere('icon_url', '')
                    ->orWhere('icon_url', 'not like', 'http%');
            })
            ->update(['icon_url' => self::PLACEHOLDER_URL]);

        $this->info("✅ Updated {$updated} programs to use placeholder");

        return Command::SUCCESS;
    }
}
