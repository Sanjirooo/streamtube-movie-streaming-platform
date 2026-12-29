<?php
// Import streamtube.sql otomatis, cuma kalau database masih kosong.
require __DIR__ . '/../config/database.php';
for ($i = 1; ; $i++) {
    try {
        new PDO(sprintf('mysql:host=%s;port=%s', env('MYSQLHOST', '127.0.0.1'), env('MYSQLPORT', '3306')), env('MYSQLUSER', 'root'), env('MYSQLPASSWORD'));
        break;
    } catch (PDOException $e) {
        if ($i >= 30) { fwrite(STDERR, 'MySQL tidak bisa dihubungi: ' . $e->getMessage() . "\n"); exit(1); }
        sleep(2);
    }
}
if (queryAll("SHOW TABLES LIKE 'membership_transactions'")) { echo "Database sudah ada, skip import.\n"; exit; }

$sql = file_get_contents(__DIR__ . '/../database/streamtube.sql');
$sql = preg_replace('/^(DROP DATABASE|CREATE DATABASE|USE)\b[^;]*;/mi', '', $sql);
$m = new mysqli(env('MYSQLHOST', '127.0.0.1'), env('MYSQLUSER', 'root'), env('MYSQLPASSWORD'), env('MYSQLDATABASE', 'streamtube'), (int)env('MYSQLPORT', '3306'));
$m->set_charset('utf8mb4');
$m->multi_query($sql);
while ($m->more_results()) $m->next_result();

$pass = env('ADMIN_PASSWORD');
if ($pass !== '') execute("UPDATE users SET password = ? WHERE role = 'admin'", [password_hash($pass, PASSWORD_DEFAULT)]);
echo "Import database selesai.\n";
