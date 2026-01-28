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
                            {--all-programs : Import all programs (overrides default prime-time-only)}
                            {--debug : Show detailed debug information}';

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

        $this->info("📖 Parsing XMLTV file (Streaming): {$xmlFile}");
        
        // Load channel whitelist
        $whitelist = $this->loadChannelWhitelist();
        $whitelistHash = array_flip($whitelist);
        $this->info("✅ Loaded " . count($whitelist) . " channels from configuration");

        $primeTimeOnly = !$this->option('all-programs');
        $debug = $this->option('debug');

        if ($primeTimeOnly) {
            $this->info("🌙 Mode: Prime Time only (>= 19h)");
        } else {
            $this->info("📅 Mode: All programs");
        }

        $channels = [];
        $programs = [];
        $totalScanned = 0;
        $skippedChannel = 0;
        $skippedTime = 0;

        $reader = new \XMLReader();
        if (!$reader->open($xmlFile)) {
            $this->error("Failed to open XML file: {$xmlFile}");
            return Command::FAILURE;
        }

        $bar = $this->output->createProgressBar();
        $bar->setFormat($debug ? 'Scanning: %current% items' : 'Parsing: %current% items [%bar%]');

        while ($reader->read()) {
            if ($reader->nodeType == \XMLReader::ELEMENT) {
                if ($reader->localName == 'channel' || $reader->localName == 'programme') {
                    $totalScanned++;
                }

                if ($reader->localName == 'channel') {
                    $node = new \SimpleXMLElement($reader->readOuterXml());
                    $channelId = (string) $node['id'];
                    
                    if (isset($whitelistHash[$channelId])) {
                        $channels[] = [
                            'channel_id' => $channelId,
                            'display_name' => (string) ($node->{'display-name'} ?? ''),
                        ];
                    } else {
                        $skippedChannel++;
                    }
                    $bar->advance();
                } elseif ($reader->localName == 'programme') {
                    $node = new \SimpleXMLElement($reader->readOuterXml());
                    $channelId = (string) $node['channel'];
                    
                    if (isset($whitelistHash[$channelId])) {
                        $start = (string) $node['start'];
                        
                        $isMatch = true;
                        if ($primeTimeOnly) {
                            $hour = (int) substr($start, 8, 2);
                            if ($hour < 19 && $hour >= 3) {
                                $isMatch = false;
                                $skippedTime++;
                            }
                        }

                        if ($isMatch) {
                            $programs[] = $this->parseProgrammeNode($node, $channelId);
                        }
                    } else {
                        $skippedChannel++;
                    }
                    $bar->advance();
                }
            }
        }
        
        $reader->close();
        $bar->finish();
        $this->newLine();

        $this->info("📺 Found " . count($channels) . " channels");
        $this->info("🎬 Found " . count($programs) . " programs");

        if ($debug) {
            $this->info("📊 Final Stats:");
            $this->info("  - Entries scanned: {$totalScanned}");
            $this->info("  - Programs whitelisted: " . count($programs));
            $this->info("  - Items skipped (channel): {$skippedChannel}");
            if ($primeTimeOnly) {
                $this->info("  - Programs skipped (prime time): {$skippedTime}");
            }
        }

        // Import to database
        $this->importToDatabase($channels, $programs);

        return Command::SUCCESS;
    }

    private function parseProgrammeNode($programme, string $channelId): array
    {
        $start = (string) $programme['start'];
        $stop = (string) $programme['stop'];
        
        $startDt = \DateTime::createFromFormat('YmdHis O', $start);
        $stopDt = \DateTime::createFromFormat('YmdHis O', $stop);
        
        $title = (string) ($programme->title ?? 'Title not available');
        $description = (string) ($programme->desc ?? '');
        $category = (string) ($programme->category ?? '');
        
        $category = $this->enhanceCategory($title, $description, $category);
        $primeTimeData = $this->calculatePrimeTimeData($startDt, $stopDt, $category);
        
        $iconUrl = '';
        if (isset($programme->icon['src'])) {
            $iconUrl = $this->cleanImageUrl((string) $programme->icon['src']);
        }
        
        $rating = '';
        if (isset($programme->rating->value)) {
            $rating = (string) $programme->rating->value;
        }
        
        return [
            'channel_id' => $channelId,
            'start_time' => $startDt ? $startDt->format('Y-m-d H:i:s') : null,
            'stop_time' => $stopDt ? $stopDt->format('Y-m-d H:i:s') : null,
            'title' => $title,
            'description' => $description,
            'category' => $category,
            'rating' => $rating,
            'icon_url' => $iconUrl,
            'prime_time_slot' => $primeTimeData['slot'],
            'is_prime_time' => $primeTimeData['is_prime_time'],
            'importance_score' => $primeTimeData['importance_score'],
            'created_at' => now(),
            'updated_at' => now(),
        ];
    }

    private function downloadSource(string $outputPath): bool
    {
        try {
            $response = Http::timeout(300)->get(self::DEFAULT_SOURCE_URL);
            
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
        // Check multiple possible paths for different environments (local, production)
        $paths = [
            base_path('frontend/lib/config/channels.dart'),
            base_path('../frontend/lib/config/channels.dart'), // If relative in production
            '/home/tof/project/yaquoicesoir/frontend/lib/config/channels.dart', // Absolute local
            '/home/tof/vhosts/default/frontend/lib/config/channels.dart', // Potential production path
        ];

        foreach ($paths as $dartFile) {
            if (file_exists($dartFile)) {
                $content = file_get_contents($dartFile);
                preg_match_all("/id:\s*'([^']+)'/", $content, $matches);
                if (!empty($matches[1])) {
                    $this->info("✅ Loaded " . count($matches[1]) . " channels from $dartFile");
                    return $matches[1];
                }
            }
        }

        $this->warn("⚠️  Falling back to manual channel list");
        
        // Fallback to all major TNT channels if file not found
        return [
            'TF1.fr', 'France2.fr', 'France3.fr', 'CanalPlus.fr', 'France5.fr', 
            'M6.fr', 'Arte.fr', 'C8.fr', 'W9.fr', 'TMC.fr', 'NT1.fr', 
            'NRJ12.fr', 'LaChaineParlementaire.fr', 'France4.fr', 'BFMTV.fr', 
            'CNews.fr', 'CStar.fr', 'Gulli.fr', 'TF1SeriesFilms.fr', 
            'LEquipe21.fr', '6ter.fr', 'Numero23.fr', 'RMCDecouverte.fr', 
            'Cherie25.fr', 'LCI.fr', 'FranceInfo.fr'
        ];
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
        foreach (config('tv.slots') as $id => $config) {
            if ($startTimeFloat >= $config['min_time'] && $startTimeFloat < $config['max_time']) {
                $slot = $id;
                break;
            }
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
        $weights = config('tv.category_weights');
        
        foreach ($weights as $key => $weight) {
            if ($key === 'default') continue;
            if (str_contains($category, $key)) return $weight;
        }
        
        return $weights['default'] ?? 2;
    }
}
