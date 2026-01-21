<?php

namespace App\Services;

use App\Models\Programme;
use Carbon\Carbon;
use Illuminate\Support\Collection;

class ProgrammeService
{
    private string $localImagesBase = '/images/progs/';
    private string $placeholdersBase = '/assets/images/placeholders/';

    private function getBaseUrl(): string
    {
        return rtrim(config('app.url'), '/');
    }

    public function getPrimeTimeProgrammes(string $date): array
    {
        $allPrimeTimeProgrammes = [];

        // Get programmes for each slot (1, 2, 3)
        for ($slot = 1; $slot <= 3; $slot++) {
            $programmes = $this->getProgrammesForSlot($date, $slot);
            $slotProgrammes = $this->selectBestProgrammesPerChannel($programmes, $slot);
            $allPrimeTimeProgrammes = array_merge($allPrimeTimeProgrammes, $slotProgrammes);
        }

        return [
            'date' => $date,
            'programmes' => $allPrimeTimeProgrammes,
        ];
    }

    private function getProgrammesForSlot(string $date, int $slot): Collection
    {
        $startDate = $date . ' 00:00:00';
        $endDate = Carbon::parse($date)->addDay()->format('Y-m-d') . ' 23:59:59';

        return Programme::with('channel')
            ->selectRaw('programmes.*, channels.display_name, channels.icon_url as channel_icon,
                TIMESTAMPDIFF(MINUTE, programmes.start_time, programmes.stop_time) as duration_minutes')
            ->join('channels', 'programmes.channel_id', '=', 'channels.channel_id')
            ->where('programmes.prime_time_slot', $slot)
            ->where('programmes.start_time', '>=', $startDate)
            ->where('programmes.start_time', '<=', $endDate)
            ->whereRaw('TIMESTAMPDIFF(MINUTE, programmes.start_time, programmes.stop_time) >= 40')
            ->orderBy('channels.display_name')
            ->orderBy('programmes.start_time')
            ->get();
    }

    private function selectBestProgrammesPerChannel(Collection $programmes, int $slot): array
    {
        $channelProgrammes = $programmes->groupBy('channel_id');
        $slotProgrammes = [];

        foreach ($channelProgrammes as $channelId => $programmes) {
            $bestProgramme = null;
            $bestScore = -1;

            foreach ($programmes as $programme) {
                $score = $this->calculateProgrammeScore($programme, $slot);
                
                if ($score > $bestScore) {
                    $bestScore = $score;
                    $bestProgramme = $programme;
                }
            }

            if ($bestProgramme) {
                $slotProgrammes[] = $this->formatProgrammeData($bestProgramme, $slot, $bestScore);
            }
        }

        return $slotProgrammes;
    }

    private function calculateProgrammeScore($programme, int $slot): float
    {
        // Use pre-calculated importance_score from database
        return $programme->importance_score ?? 0;
    }

    private function formatProgrammeData($programme, int $slot, float $score): array
    {
        $categoryType = $this->determineCategoryType($programme->category);
        $programIconUrl = $this->getProgramIconUrl($programme->icon_url, $categoryType);

        return [
            'id' => $programme->id,
            'prime_time_slot' => $programme->prime_time_slot ?? $slot,
            'channel' => $programme->display_name,
            'channel_id' => $programme->channel_id,
            'icon_url' => $programme->channel_icon,
            'title' => $programme->title,
            'description' => $programme->description,
            'start_time' => $programme->start_time,
            'stop_time' => $programme->stop_time,
            'category' => $programme->category,
            'rating' => $programme->rating,
            'duration_minutes' => $programme->duration_minutes,
            'program_icon_url' => $programIconUrl,
            'category_type' => $categoryType,
            'importance_score' => $programme->importance_score ?? $score,
            'has_original_image' => !empty($programme->icon_url),
        ];
    }

    public function getLastUpdateDate(): ?string
    {
        return Programme::max('updated_at');
    }

    private function determineCategoryType(string $category): string
    {
        $category = strtolower($category);
        
        if (str_contains($category, 'film')) return 'film';
        if (str_contains($category, 'série')) return 'series';
        if (str_contains($category, 'sport')) return 'sport';
        if (str_contains($category, 'documentaire')) return 'documentary';
        if (str_contains($category, 'journal')) return 'news';
        
        return 'default';
    }

    private function getProgramIconUrl(?string $iconUrl, string $categoryType): string
    {
        $extension = ($categoryType === 'default') ? '.jpg' : '.svg';
        
        if (empty($iconUrl) || str_contains($iconUrl, $this->placeholdersBase)) {
            return $this->getBaseUrl() . $this->placeholdersBase . $categoryType . $extension;
        }

        if (!str_contains($iconUrl, $this->localImagesBase)) {
            return $this->getBaseUrl() . $this->placeholdersBase . $categoryType . $extension;
        }

        if (!str_starts_with($iconUrl, 'http')) {
            return $this->getBaseUrl() . $iconUrl;
        }

        return $iconUrl;
    }
}