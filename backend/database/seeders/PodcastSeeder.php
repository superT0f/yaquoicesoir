<?php

namespace Database\Seeders;

use App\Models\Podcast;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class PodcastSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Don't truncate if table already has data, but user said it's empty/error.
        // It's safer to truncate for a clean state in this context.
        Podcast::truncate();

        $podcasts = [
            [
                'external_id' => Str::uuid(),
                'title' => 'Quotidien : l\'intégrale',
                'summary' => 'Retrouvez l\'intégrale de Quotidien tous les soirs, présenté par Yann Barthès.',
                'url' => 'https://www.tf1.fr/tmc/quotidien',
                'image_url' => 'https://photos.tf1.fr/1200/630/quotidien_16_9-3b6284-0@1x.jpg',
                'audio_url' => 'https://actions.google.com/sounds/v1/cheering/cheering.ogg', // Sample audio
                'podcast_title' => 'Quotidien',
                'published_at' => now()->subHours(2),
            ],
            [
                'external_id' => Str::uuid(),
                'title' => 'C à vous la suite',
                'summary' => 'Anne-Elisabeth Lemoine et sa bande reçoivent les invités qui font l\'actualité.',
                'url' => 'https://www.france.tv/france-5/c-a-vous/',
                'image_url' => 'https://www.france.tv/image/svg/f5/f5-logo.svg',
                'audio_url' => 'https://actions.google.com/sounds/v1/nature_sounds/rain_on_roof.ogg', // Sample audio
                'podcast_title' => 'C à vous',
                'published_at' => now()->subDay(),
            ],
            [
                'external_id' => Str::uuid(),
                'title' => 'TPMP !',
                'summary' => 'Touche pas à mon poste ! Le talk-show média présenté par Cyril Hanouna.',
                'url' => 'https://www.canalplus.com/divertissement/touche-pas-a-mon-poste',
                'image_url' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/2b/Touche_pas_%C3%A0_mon_poste_logo_2016.png/640px-Touche_pas_%C3%A0_mon_poste_logo_2016.png',
                'audio_url' => 'https://actions.google.com/sounds/v1/cartoon/clown_horn.ogg', // Sample audio
                'podcast_title' => 'TPMP',
                'published_at' => now()->subDays(2),
            ],
             [
                'external_id' => Str::uuid(),
                'title' => '28 Minutes - ARTE',
                'summary' => 'Le magazine d\'actualité d\'Elisabeth Quin sur ARTE.',
                'url' => 'https://www.arte.tv/fr/videos/RC-014077/28-minutes/',
                'image_url' => 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c3/Arte_Logo.svg/1024px-Arte_Logo.svg.png',
                'audio_url' => 'https://actions.google.com/sounds/v1/science_fiction/scifi_laser_1.ogg', // Sample audio
                'podcast_title' => '28 Minutes',
                'published_at' => now()->subHours(5),
            ],
        ];

        foreach ($podcasts as $podcast) {
            Podcast::create($podcast);
        }
    }
}
