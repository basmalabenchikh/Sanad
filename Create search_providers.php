
<?php
require_once "db.php";

header("Content-Type: application/json; charset=UTF-8");

$wilaya = $_GET['wilaya'] ?? '';
$commune = $_GET['commune'] ?? '';

if ($wilaya === '' || $commune === '') {
    echo json_encode([]);
    exit;
}

$sql = "
    SELECT DISTINCT
        p.provider_id,
        p.full_name,
        p.specialization,
        p.experience,
        p.description,
        s.service_name,
        s.fixed_price
    FROM providers p
    JOIN communes cm
        ON p.commune_id = cm.commune_id
    JOIN wilayas w
        ON cm.wilaya_id = w.wilaya_id
    JOIN provider_services ps
        ON p.provider_id = ps.provider_id
    JOIN services s
        ON ps.service_id = s.service_id
    JOIN categories cat
        ON s.category_id = cat.category_id
    WHERE w.wilaya_name = $1
      AND cm.commune_name = $2
      AND cat.category_name = 'Daily Care'
    ORDER BY p.full_name
";

$result = pg_query_params($conn, $sql, [$wilaya, $commune]);

if (!$result) {
    http_response_code(500);
    echo json_encode(["error" => pg_last_error($conn)]);
    exit;
}

$providers = [];

while ($row = pg_fetch_assoc($result)) {
    $providers[] = $row;
}

echo json_encode($providers);
?>
