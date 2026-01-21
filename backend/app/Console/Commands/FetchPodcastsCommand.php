<?php

namespace App\Console\Commands;

use App\Models\Podcast;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;

class FetchPodcastsCommand extends Command
{
    protected $signature = 'podcasts:fetch 
                            {--limit=5 : Number of episodes to fetch per program}
                            {--debug : Show debug information}';

    protected $description = 'Fetch podcasts related to upcoming prime-time TV programs';

    private const LISTEN_NOTES_API_URL = 'https://listen-api.listennotes.com/api/v2/search';

    public function handle()
    {
        $apiKey = config('services.listen_notes.key');
        
        if (!$apiKey) {
            $this->error('Listen Notes API key not found in configuration (services.listen_notes.key)');
            return Command::FAILURE;
        }

        $this->info("🔍 Finding upcoming prime-time programs...");

        $programs = DB::table('programmes')
            ->where('is_prime_time', 1)
            ->where('start_time', '>=', now())
            ->where('start_time', '<=', now()->addDays(2))
            ->orderBy('start_time')
            ->select('title', 'category')
            ->get()
            ->unique('title');

        if ($programs->isEmpty()) {
            $this->info("ℹ️ No upcoming prime-time programs found.");
            return Command::SUCCESS;
        }

        $this->info("🎙️ Fetching podcasts for " . $programs->count() . " unique programs...");

        $bar = $this->output->createProgressBar($programs->count());
        $fetchedCount = 0;

        foreach ($programs as $program) {
            $query = $program->title;
            
            // Clean title (remove common suffixes/prefixes)
            $query = preg_replace('/(Le Journal de|Journal de|La Météo de)/i', '', $query);
            $query = trim($query);

            if (strlen($query) < 3) continue;

            try {
                $response = Http::withHeaders([
                    'X-ListenAPI-Key' => $apiKey
                ])->get(self::LISTEN_NOTES_API_URL, [
                    'q' => $query,
                    'type' => 'episode',
                    'language' => 'French',
                    'sort_by_date' => 1,
                    'len_min' => 5,
                ]);

                if ($response->successful()) {
                    $results = $response->json()['results'] ?? [];
                    $limit = $this->option('limit');
                    
                    foreach (array_slice($results, 0, $limit) as $result) {
                        Podcast::updateOrCreate(
                            ['external_id' => $result['id']],
                            [
                                'title' => $result['title_original'] ?? $result['title'],
                                'summary' => $result['description_original'] ?? $result['description'],
                                'url' => $result['link'],
                                'image_url' => $result['image'],
                                'audio_url' => $result['audio'],
                                'podcast_title' => $result['podcast']['title_original'] ?? $result['podcast']['title'],
                                'published_at' => date('Y-m-d H:i:s', $result['pub_date_ms'] / 1000),
                            ]
                        );
                        $fetchedCount++;
                    }
                }
            } catch (\Exception $e) {
                if ($this->option('debug')) {
                    $this->error("Error fetching for \"{$query}\": " . $e->getMessage());
                }
            }

            $bar->advance();
        }

        $bar->finish();
        $this->newLine(2);
        $this->info("✅ Successfully fetched and stored {$fetchedCount} podcast episodes.");

        return Command::SUCCESS;
    }
}
