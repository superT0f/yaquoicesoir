<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/db.php';
$local_images_base = '/assets/images/progs/';
$placeholders_base = '/assets/images/placeholders/';
$base_url = 'https://yaquoicesoir.prigent.site';
$database = new Database();
$db = $database->getConnection();

$date = isset($_GET['date']) ? $_GET['date'] : date('Y-m-d');

// Define the three prime time slots
$prime_time_slots = [
    1 => ['start' => $date . ' 20:35:00', 'end' => $date . ' 22:00:00'],
    2 => ['start' => $date . ' 22:00:00', 'end' => date('Y-m-d', strtotime($date . ' +1 day')) . ' 00:00:00'],
    3 => ['start' => date('Y-m-d', strtotime($date . ' +1 day')) . ' 00:00:00', 'end' => date('Y-m-d', strtotime($date . ' +1 day')) . ' 02:00:00']
];

// Base URL for placeholder images
$base_url = 'https://yaquoicesoir.prigent.site';
$placeholder_path = '/assets/placeholders/';

$all_prime_time_programmes = [];

foreach ($prime_time_slots as $slot => $time_range) {
    $query = "
    SELECT p.*, c.display_name, c.icon_url as channel_icon,
           TIMESTAMPDIFF(MINUTE, p.start_time, p.stop_time) as duration_minutes,
           CASE 
               WHEN p.category LIKE '%Film%' THEN 5
               WHEN p.category LIKE '%Série%' THEN 4
               WHEN p.category LIKE '%Documentaire%' THEN 3
               WHEN p.category LIKE '%Sport%' THEN 4
               WHEN p.category LIKE '%Journal%' THEN 1
               ELSE 2
           END as category_weight
    FROM programmes p 
    JOIN channels c ON p.channel_id = c.channel_id 
    WHERE p.start_time >= :start_time 
      AND p.start_time < :end_time 
      AND TIMESTAMPDIFF(MINUTE, p.start_time, p.stop_time) >= 40
    ORDER BY c.display_name, p.start_time
";

    $stmt = $db->prepare($query);
    $stmt->bindParam(':start_time', $time_range['start']);
    $stmt->bindParam(':end_time', $time_range['end']);
    $stmt->execute();

    $programmes = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Select ONE main programme per channel for this time slot
    $slotProgrammes = [];
    $channelProgrammes = [];

    // Group by channel
    foreach ($programmes as $programme) {
        $channelId = $programme['channel_id'];
        if (!isset($channelProgrammes[$channelId])) {
            $channelProgrammes[$channelId] = [];
        }
        $channelProgrammes[$channelId][] = $programme;
    }

    // For each channel, select the most important programme for this slot
    foreach ($channelProgrammes as $channelId => $programmes) {
        $bestProgramme = null;
        $bestScore = -1;

        foreach ($programmes as $programme) {
            // Calculate importance score
            $score = 0;

            // Score based on duration (max 5 points)
            $duration = $programme['duration_minutes'];
            $durationScore = min($duration / 10, 5);

            // Score based on category
            $categoryScore = $programme['category_weight'];

            // Time bonus for prime time positioning
            $startHour = date('H:i', strtotime($programme['start_time']));
            $timeBonus = 0;
            if ($slot === 1 && $startHour >= '20:35' && $startHour <= '21:30') {
                $timeBonus = 3;
            } elseif ($slot === 2 && $startHour >= '22:00' && $startHour <= '23:00') {
                $timeBonus = 2;
            } elseif ($slot === 3 && $startHour >= '00:00' && $startHour <= '01:00') {
                $timeBonus = 1;
            }

            // Total score
            $score = $durationScore + $categoryScore + $timeBonus;

            if ($score > $bestScore) {
                $bestScore = $score;
                $bestProgramme = $programme;
            }
        }

        if ($bestProgramme) {
            // Determine category for placeholder image
            $category_type = 'default';
            if (stripos($bestProgramme['category'], 'Film') !== false) {
                $category_type = 'film';
            } elseif (stripos($bestProgramme['category'], 'Série') !== false) {
                $category_type = 'series';
            } elseif (stripos($bestProgramme['category'], 'Sport') !== false) {
                $category_type = 'sport';
            } elseif (stripos($bestProgramme['category'], 'Documentaire') !== false) {
                $category_type = 'documentary';
            } elseif (stripos($bestProgramme['category'], 'Journal') !== false) {
                $category_type = 'news';
            }

            // Check if program icon exists, otherwise use category-based placeholder
            $program_icon_url = $bestProgramme['icon_url'];
            // Check if it's already a local image
            if (empty($program_icon_url) || strpos($program_icon_url, $placeholders_base) !== false) {
                // Already using placeholder or empty
                $program_icon_url = $base_url . $placeholders_base . $category_type . '.jpg';
            } elseif (strpos($program_icon_url, $local_images_base) === false) {
                // It's an external URL, but we should have downloaded it by now
                // For now, use category-based placeholder
                $program_icon_url = $base_url . $placeholders_base . $category_type . '.jpg';
            }

            // If the URL doesn't start with base_url, prepend it
            if (!empty($program_icon_url) && strpos($program_icon_url, 'http') !== 0) {
                $program_icon_url = $base_url . $program_icon_url;
            }

            $slotProgrammes[] = [
                'prime_time_slot' => $slot,
                'channel' => $bestProgramme['display_name'],
                'channel_id' => $bestProgramme['channel_id'],
                'icon_url' => $bestProgramme['channel_icon'],
                'title' => $bestProgramme['title'],
                'description' => $bestProgramme['description'],
                'start_time' => $bestProgramme['start_time'],
                'stop_time' => $bestProgramme['stop_time'],
                'category' => $bestProgramme['category'],
                'rating' => $bestProgramme['rating'],
                'duration_minutes' => $bestProgramme['duration_minutes'],
                'program_icon_url' => $program_icon_url, // Now with fallback
                'category_type' => $category_type,
                'importance_score' => $bestScore,
                'has_original_image' => !empty($bestProgramme['icon_url']) // Flag to indicate if original image exists
            ];
        }
    }

    $all_prime_time_programmes = array_merge($all_prime_time_programmes, $slotProgrammes);
}

echo json_encode([
    'date' => $date,
    'programmes' => $all_prime_time_programmes
]);
