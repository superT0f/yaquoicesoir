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
        $startDate = $date . ' 19:00:00';
        $endDate = Carbon::parse($date)->addDay()->format('Y-m-d') . ' 06:00:00';

        $allProgrammes = Programme::with('channel')
            ->selectRaw('programmes.*, channels.display_name, channels.icon_url as channel_icon,
                TIMESTAMPDIFF(MINUTE, programmes.start_time, programmes.stop_time) as duration_minutes')
            ->join('channels', 'programmes.channel_id', '=', 'channels.channel_id')
            ->where('programmes.start_time', '>=', $startDate)
            ->where('programmes.start_time', '<=', $endDate)
            ->whereRaw('TIMESTAMPDIFF(MINUTE, programmes.start_time, programmes.stop_time) >= 40')
            ->orderBy('channels.display_name')
            ->orderBy('programmes.start_time')
            ->get();

        $groupedByChannel = $allProgrammes->groupBy('channel_id');
        $finalProgrammes = [];

        foreach ($groupedByChannel as $channelId => $channelProgs) {
            // 1. Find the main Prime Time (Slot 1)
            // We look for the first program starting between 20:30 and 22:15
            $slot1 = $channelProgs->first(function ($p) {
                $hour = (int) Carbon::parse($p->start_time)->format('H');
                $min = (int) Carbon::parse($p->start_time)->format('i');
                $time = $hour + ($min / 60);
                return $time >= 20.5 && $time <= 22.25;
            });

            // If not found, take the first one after 20:00
            if (!$slot1) {
                $slot1 = $channelProgs->first(function ($p) {
                    return (int) Carbon::parse($p->start_time)->format('H') >= 20;
                });
            }

            // If still not found, take the very first one
            if (!$slot1) {
                $slot1 = $channelProgs->first();
            }

            if (!$slot1) continue;

            $finalProgrammes[] = $this->formatProgrammeData($slot1, 1, $slot1->importance_score);

            // 2. Find Slot 2 (next one)
            $remaining = $channelProgs->filter(fn($p) => $p->start_time > $slot1->start_time);
            $slot2 = $remaining->first();
            
            if ($slot2) {
                $finalProgrammes[] = $this->formatProgrammeData($slot2, 2, $slot2->importance_score);
                
                // 3. Find Slot 3 (next one)
                $remaining2 = $remaining->filter(fn($p) => $p->start_time > $slot2->start_time);
                $slot3 = $remaining2->first();
                if ($slot3) {
                    $finalProgrammes[] = $this->formatProgrammeData($slot3, 3, $slot3->importance_score);
                }
            }
        }

        return [
            'date' => $date,
            'programmes' => $finalProgrammes,
        ];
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