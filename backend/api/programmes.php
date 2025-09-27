<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Max-Age: 3600");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../config/db.php';

$database = new Database();
$db = $database->getConnection();

$date = isset($_GET['date']) ? $_GET['date'] : date('Y-m-d');
$prime_time = isset($_GET['prime_time']) ? intval($_GET['prime_time']) : 1;

// Définition des plages horaires pour les prime times
$time_ranges = [
    1 => ['start' => '20:50:00', 'end' => '22:40:00'],
    2 => ['start' => '22:40:00', 'end' => '00:00:00'],
    3 => ['start' => '00:00:00', 'end' => '02:00:00']
];

if (!isset($time_ranges[$prime_time])) {
    http_response_code(400);
    echo json_encode(["message" => "Prime time invalide"]);
    exit;
}

$start_time = $date . ' ' . $time_ranges[$prime_time]['start'];
$end_time = date('Y-m-d', strtotime($date . ' +1 day')) . ' ' . $time_ranges[$prime_time]['end'];

$query = "
    SELECT p.*, c.display_name, c.icon_url 
    FROM programmes p 
    JOIN channels c ON p.channel_id = c.channel_id 
    WHERE p.start_time >= :start_time AND p.start_time < :end_time 
    ORDER BY c.display_name, p.start_time
";

$stmt = $db->prepare($query);
$stmt->bindParam(':start_time', $start_time);
$stmt->bindParam(':end_time', $end_time);
$stmt->execute();

$programmes = [];
while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    $programmes[] = [
        'channel' => $row['display_name'],
        'icon_url' => $row['icon_url'],
        'title' => $row['title'],
        'description' => $row['description'],
        'start_time' => $row['start_time'],
        'stop_time' => $row['stop_time'],
        'category' => $row['category'],
        'rating' => $row['rating']
    ];
}

echo json_encode([
    'date' => $date,
    'prime_time' => $prime_time,
    'programmes' => $programmes
]);
?>