<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use ZipArchive;

class ImportXmltvCommand extends Command
{
    protected $signature = 'xmltv:import 
                            {file? : Path to XMLTV file}
                            {--download : Download source file first}
                            {--download-images : Download program images}
                            {--prime-time-only : Import only prime time programs (19h-23h)}';

    protected $description = 'Import TV channels and programs from XMLTV file';

    private const DEFAULT_SOURCE_URL = 'https://xmltvfr.fr/xmltv/xmltv_tnt.zip';
    private const DEFAULT_XML_FILE = 'data/xmltv_tnt.xml';
    
    private int $downloadedCount = 0;
    private int $failedCount = 0;
    private int $skippedCount = 0;

    public function handle()
    {
        $xmlFile = $this->argument('file') ?? storage_path('app/' . self::DEFAULT_XML_FILE);
        
        // Download source if requested
        if ($this->option('download')) {
            $this->info('📥 Downloading XMLTV source...');
            if (!$this->downloadSource($xmlFile)) {
                $this->error('Failed to download source file');
                return Command::FAILURE;
            }
        }

        // Check if file exists
        if (!file_exists($xmlFile)) {
            $this->error("XML file not found: {$xmlFile}");
            $this->info("Use --download option to fetch the source file");
            return Command::FAILURE;
        }

        $this->info("📖 Parsing XMLTV file: {$xmlFile}");
        
        // Load channel whitelist
        $whitelist = $this->loadChannelWhitelist();
        $this->info("✅ Loaded " . count($whitelist) . " channels from configuration");

        // Parse XML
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

        // Parse channels
        $channels = $this->parseChannels($xml, $whitelist);
        $this->info("📺 Found " . count($channels) . " channels");

        // Parse programs
        $downloadImages = $this->option('download-images');
        $programs = $this->parsePrograms($xml, $whitelist, $downloadImages);
        $this->info("🎬 Found " . count($programs) . " programs");

        // Filter prime time programs if requested
        if ($this->option('prime-time-only')) {
            $originalCount = count($programs);
            $programs = $this->filterPrimeTimePrograms($programs);
            $filtered = $originalCount - count($programs);
            $this->info("🌙 Prime time filter: kept " . count($programs) . " programs (removed {$filtered})");
        }

        // Import to database
        $this->importToDatabase($channels, $programs);

        if ($downloadImages) {
            $this->info("\n📊 Image Processing Summary:");
            $this->info("  ✅ Successfully downloaded: {$this->downloadedCount}");
            $this->info("  ❌ Failed downloads: {$this->failedCount}");
            $this->info("  ⏭️  Skipped: {$this->skippedCount}");
        }

        return Command::SUCCESS;
    }

    private function downloadSource(string $outputPath): bool
    {
        try {
            $response = Http::timeout(60)->get(self::DEFAULT_SOURCE_URL);
            
            if (!$response->successful()) {
                return false;
            }

            // Save zip temporarily
            $zipPath = str_replace('.xml', '.zip', $outputPath);
            $dir = dirname($outputPath);
            if (!is_dir($dir)) {
                mkdir($dir, 0755, true);
            }
            
            file_put_contents($zipPath, $response->body());
            $this->info("✅ Downloaded ZIP file");

            // Extract XML
            $zip = new ZipArchive();
            if ($zip->open($zipPath) === true) {
                for ($i = 0; $i < $zip->numFiles; $i++) {
                    $filename = $zip->getNameIndex($i);
                    if (str_ends_with($filename, '.xml')) {
                        $content = $zip->getFromIndex($i);
                        file_put_contents($outputPath, $content);
                        $this->info("✅ Extracted: {$filename}");
                        break;
                    }
                }
                $zip->close();
                unlink($zipPath);
                return true;
            }
            
            return false;
        } catch (\Exception $e) {
            $this->error("Download error: " . $e->getMessage());
            return false;
        }
    }

    private function loadChannelWhitelist(): array
    {
        // Try to load from frontend config
        $dartFile = base_path('frontend/lib/config/channels.dart');
        if (file_exists($dartFile)) {
            $content = file_get_contents($dartFile);
            preg_match_all("/id: '([^']+)'/", $content, $matches);
            if (!empty($matches[1])) {
                return $matches[1];
            }
        }

        // Fallback to default channels
        return [
            'TF1.fr',
            'France2.fr', 
            'France3.fr',
            'CanalPlus.fr',
            'Arte.fr',
            'M6.fr',
            'TMC.fr'
        ];
    }

    private function parseChannels($xml, array $whitelist): array
    {
        $channels = [];
        
        foreach ($xml->channel as $channel) {
            $channelId = (string) $channel['id'];
            
            if (!in_array($channelId, $whitelist)) {
                continue;
            }
            
            $displayName = (string) ($channel->{'display-name'} ?? '');
            
            $channels[] = [
                'channel_id' => $channelId,
                'display_name' => $displayName,
            ];
        }
        
        return $channels;
    }

    private function parsePrograms($xml, array $whitelist, bool $downloadImages): array
    {
        $programs = [];
        $bar = $this->output->createProgressBar(count($xml->programme));
        $bar->setFormat('Parsing programs: %current%/%max% [%bar%] %percent:3s%%');
        
        foreach ($xml->programme as $programme) {
            $channelId = (string) $programme['channel'];
            
            if (!in_array($channelId, $whitelist)) {
                continue;
            }
            
            $start = (string) $programme['start'];
            $stop = (string) $programme['stop'];
            
            try {
                $startDt = \DateTime::createFromFormat('YmdHis O', $start);
                $stopDt = \DateTime::createFromFormat('YmdHis O', $stop);
                
                if (!$startDt || !$stopDt) {
                    continue;
                }
            } catch (\Exception $e) {
                continue;
            }
            
            $title = (string) ($programme->title ?? 'Title not available');
            $description = (string) ($programme->desc ?? '');
            $category = (string) ($programme->category ?? '');
            $rating = '';
            
            if (isset($programme->rating->value)) {
                $rating = (string) $programme->rating->value;
            }
            
            $iconUrl = '';
            if (isset($programme->icon['src'])) {
                $iconUrl = $this->cleanImageUrl((string) $programme->icon['src']);
                
                if ($downloadImages && $iconUrl) {
                    $iconUrl = $this->downloadImage($iconUrl, $channelId, $startDt);
                }
            }
            
            $category = $this->enhanceCategory($title, $description, $category);
            
            // Calculate prime time data
            $primeTimeData = $this->calculatePrimeTimeData($startDt, $stopDt, $category);
            
            $programs[] = [
                'channel_id' => $channelId,
                'start_time' => $startDt->format('Y-m-d H:i:s'),
                'stop_time' => $stopDt->format('Y-m-d H:i:s'),
                'title' => $title,
                'description' => $description,
                'category' => $category,
                'rating' => $rating,
                'icon_url' => $iconUrl,
                'prime_time_slot' => $primeTimeData['slot'],
                'is_prime_time' => $primeTimeData['is_prime_time'],
                'importance_score' => $primeTimeData['importance_score'],
            ];
            
            $bar->advance();
        }
        
        $bar->finish();
        $this->newLine();
        
        return $programs;
    }

    private function enhanceCategory(string $title, string $description, string $category): string
    {
        $text = strtolower($title . ' ' . $description);
        
        if (str_contains($text, 'film') || str_contains($text, 'cinema')) {
            return 'Film';
        } elseif (str_contains($text, 'série') || str_contains($text, 'épisode') || str_contains($text, 'saison')) {
            return 'Série';
        } elseif (str_contains($text, 'sport') || str_contains($text, 'football') || str_contains($text, 'rugby')) {
            return 'Sport';
        } elseif (str_contains($text, 'documentaire') || str_contains($text, 'reportage')) {
            return 'Documentaire';
        } elseif (str_contains($text, 'journal') || str_contains($text, 'info') || str_contains($text, 'actualité')) {
            return 'Journal';
        }
        
        return $category ?: 'Divers';
    }

    private function cleanImageUrl(string $url): string
    {
        $url = trim($url);
        
        if (str_starts_with($url, '//')) {
            $url = 'https:' . $url;
        } elseif (!str_starts_with($url, 'http://') && !str_starts_with($url, 'https://')) {
            return '';
        }
        
        return $url;
    }

    private function downloadImage(string $url, string $channelId, \DateTime $startDt): string
    {
        $downloadDir = public_path('images/progs');
        if (!is_dir($downloadDir)) {
            mkdir($downloadDir, 0755, true);
        }
        
        $hash = substr(md5($url), 0, 10);
        $ext = pathinfo(parse_url($url, PHP_URL_PATH), PATHINFO_EXTENSION) ?: 'jpg';
        $filename = "{$hash}.{$ext}";
        $localPath = "{$downloadDir}/{$filename}";
        
        // Check if already exists
        if (file_exists($localPath)) {
            $this->skippedCount++;
            return "/images/progs/{$filename}";
        }
        
        try {
            $response = Http::timeout(5)
                ->withHeaders(['User-Agent' => 'Mozilla/5.0'])
                ->get($url);
            
            if ($response->successful()) {
                file_put_contents($localPath, $response->body());
                $this->downloadedCount++;
                return "/images/progs/{$filename}";
            }
        } catch (\Exception $e) {
            // Silent fail
        }
        
        $this->failedCount++;
        return '/images/placeholders/default.jpg';
    }

    private function importToDatabase(array $channels, array $programs): void
    {
        try {
            // Insert channels
            $this->info("📺 Importing channels...");
            foreach ($channels as $channel) {
                DB::table('channels')->updateOrInsert(
                    ['channel_id' => $channel['channel_id']],
                    $channel
                );
            }
            
            // Clear old programs (truncate auto-commits, so no transaction)
            $this->info("🗑️  Clearing old programs...");
            DB::table('programmes')->truncate();
            
            // Insert programs in batches
            $this->info("📝 Importing programs...");
            $bar = $this->output->createProgressBar(count($programs));
            $bar->setFormat('Importing: %current%/%max% [%bar%] %percent:3s%%');
            
            foreach (array_chunk($programs, 500) as $chunk) {
                DB::table('programmes')->insert($chunk);
                $bar->advance(count($chunk));
            }
            
            $bar->finish();
            $this->newLine();
            
            $this->info("✅ Import completed successfully!");
            
        } catch (\Exception $e) {
            $this->error("Import failed: " . $e->getMessage());
            throw $e;
        }
    }

    private function filterPrimeTimePrograms(array $programs): array
    {
        return array_filter($programs, function($program) {
            return $program['is_prime_time'] ?? false;
        });
    }

    private function calculatePrimeTimeData(\DateTime $startDt, \DateTime $stopDt, string $category): array
    {
        $startHour = (int) $startDt->format('H');
        $startMinute = (int) $startDt->format('i');
        $startTimeFloat = $startHour + ($startMinute / 60);
        
        // Calculate duration in minutes
        $duration = ($stopDt->getTimestamp() - $startDt->getTimestamp()) / 60;
        
        // Determine if prime time (19h+)
        $isPrimeTime = $startHour >= 19;
        
        // Determine prime time slot (based on ProgrammeService logic)
        $slot = null;
        if ($startTimeFloat >= 20.583 && $startTimeFloat < 22) { // 20:35-22:00
            $slot = 1;
        } elseif ($startTimeFloat >= 22 && $startTimeFloat < 24) { // 22:00-00:00
            $slot = 2;
        } elseif ($startTimeFloat >= 0 && $startTimeFloat < 2) { // 00:00-02:00
            $slot = 3;
        }
        
        // Calculate importance score (based on ProgrammeService logic)
        $categoryWeight = $this->getCategoryWeight($category);
        
        // Base score from category
        $score = $categoryWeight * 10;
        
        // Bonus for prime time slot
        if ($slot !== null) {
            $score += 20;
        }
        
        // Bonus for longer programs (indicates main programs)
        if ($duration >= 90) {
            $score += 15;
        } elseif ($duration >= 60) {
            $score += 10;
        } elseif ($duration >= 40) {
            $score += 5;
        }
        
        // Bonus for peak prime time (20h-21h)
        if ($startHour == 20) {
            $score += 10;
        }
        
        return [
            'slot' => $slot,
            'is_prime_time' => $isPrimeTime,
            'importance_score' => $score,
        ];
    }

    private function getCategoryWeight(string $category): int
    {
        $category = strtolower($category);
        
        if (str_contains($category, 'film')) return 5;
        if (str_contains($category, 'série')) return 4;
        if (str_contains($category, 'sport')) return 4;
        if (str_contains($category, 'documentaire')) return 3;
        if (str_contains($category, 'journal')) return 1;
        
        return 2; // Default
    }
}
