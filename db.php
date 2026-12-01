
<?php

$host = "localhost";
$port = "5432";
$dbname = "sanad_db";
$user = "postgres";
$password = "14022004uC80";

$conn = pg_connect(
    "host=$host port=$port dbname=$dbname user=$user password=$password"
);

if (!$conn) {
    die("Database connection failed!");
}

echo "Database connected successfully!";
?>
