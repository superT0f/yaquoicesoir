<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;

class DownloadChannelLogosCommand extends Command
{
    protected $signature = 'channels:download-logos 
                            {file? : Path to XMLTV file}';

    protected $description = 'Download channel logos from XMLTV file';

    private const DEFAULT_XML_FILE = 'data/xmltv_tnt.xml';

    public function handle()
    {
        $xmlFile = $this->argument('file') ?? storage_path('app/' . self::DEFAULT_XML_FILE);

        if (!file_exists($xmlFile)) {
            $this->error("XML file not found: {$xmlFile}");
            return Command::FAILURE;
        }

        $this->info("📖 Reading XMLTV file...");

        try {
            $xml = simplexml_load_file($xmlFile);
            if ($xml === false) {
                $this->error('Failed to parse XML file');
                return Command::FAILURE;
            }
        } catch (\Exception $e) {
            $this->error("Error reading XML: " . $e->getMessage());
            return Command::FAILURE;
        }

        $logoDir = base_path('channel_logos');
        if (!is_dir($logoDir)) {
            mkdir($logoDir, 0755, true);
        }

        $this->info("📁 Logo directory: {$logoDir}");
        
        $downloaded = 0;
        $skipped = 0;
        $failed = 0;

        $channels = $xml->channel;
        $bar = $this->output->createProgressBar(count($channels));
        $bar->setFormat('Downloading logos: %current%/%max% [%bar%] %percent:3s%%');

        foreach ($channels as $channel) {
            $channelId = (string) $channel['id'];
            $icon = $channel->icon;

            if (!$icon || !isset($icon['src'])) {
                $skipped++;
                $bar->advance();
                continue;
            }

            $logoUrl = (string) $icon['src'];
            
            // Clean channel ID
            $cleanId = str_replace('.fr', '', $channelId);
            
            // Get file extension
            $extension = $this->getExtension($logoUrl);
            $filename = "{$cleanId}{$extension}";
            $filepath = "{$logoDir}/{$filename}";

            // Skip if already exists
            if (file_exists($filepath)) {
                $skipped++;
                $bar->advance();
                continue;
            }

            // Download logo
            try {
                $response = Http::timeout(30)
                    ->withHeaders([
                        'User-Agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                        'Accept' => 'image/webp,image/apng,image/*,*/*;q=0.8',
                    ])
                    ->get($logoUrl);

                if ($response->successful()) {
                    // Verify it's an image
                    $contentType = $response->header('content-type');
                    if (str_starts_with($contentType, 'image/')) {
                        file_put_contents($filepath, $response->body());
                        $downloaded++;
                    } else {
                        $failed++;
                    }
                } else {
                    $failed++;
                }
            } catch (\Exception $e) {
                $failed++;
            }

            $bar->advance();
            usleep(200000); // 200ms delay to be respectful
        }

        $bar->finish();
        $this->newLine(2);

        $this->info("📊 Download Summary:");
        $this->info("  ✅ Downloaded: {$downloaded}");
        $this->info("  ⏭️  Skipped (already exists): {$skipped}");
        $this->info("  ❌ Failed: {$failed}");

        return Command::SUCCESS;
    }

    private function getExtension(string $url): string
    {
        $path = parse_url($url, PHP_URL_PATH);
        
        if ($path) {
            $filename = basename($path);
            if (str_contains($filename, '.')) {
                $ext = '.' . pathinfo($filename, PATHINFO_EXTENSION);
                // Remove query parameters
                $ext = explode('?', $ext)[0];
                
                $validExts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.svg'];
                if (in_array(strtolower($ext), $validExts)) {
                    return $ext;
                }
            }
        }
        
        return '.png';
    }
}
