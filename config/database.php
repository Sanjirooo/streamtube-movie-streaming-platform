<?php
// Dibaca dari environment variable (Railway). Default-nya cocok buat XAMPP lokal.
date_default_timezone_set('Asia/Jakarta');

function env(string $key, string $default = ''): string {
    $v = getenv($key);
    return $v === false ? $default : $v;
}

function db(): PDO {
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf('mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
            env('MYSQLHOST', '127.0.0.1'), env('MYSQLPORT', '3306'), env('MYSQLDATABASE', 'streamtube'));
        try {
            $pdo = new PDO($dsn, env('MYSQLUSER', 'root'), env('MYSQLPASSWORD', ''), [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]);
            // sql_mode disamain dengan bawaan XAMPP
            $pdo->exec("SET time_zone = '+07:00', sql_mode = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION'");
        } catch (PDOException $e) {
            error_log('DB connection failed: ' . $e->getMessage());
            http_response_code(500);
            exit('Database connection failed.');
        }
    }
    return $pdo;
}

function runQuery(string $sql, array $params = []): PDOStatement {
    $params = array_map(fn($p) => is_bool($p) ? (int)$p : $p, array_values($params));
    $stmt = db()->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}

function queryAll($sql, $params = []) {
    return runQuery($sql, $params)->fetchAll();
}

function querySingle($sql, $params = []) {
    return runQuery($sql, $params)->fetch() ?: null;
}

function execute($sql, $params = []) {
    try {
        $stmt = runQuery($sql, $params);
        return ['success' => true, 'insert_id' => (int)db()->lastInsertId(), 'affected_rows' => $stmt->rowCount()];
    } catch (PDOException $e) {
        error_log('Query failed: ' . $e->getMessage());
        return ['success' => false, 'insert_id' => 0, 'affected_rows' => 0, 'error' => 'Query failed'];
    }
}

function assetUrl(?string $path, string $fallback, bool $fromAdmin): string {
    $path = trim((string)$path);
    if ($path === '') return htmlspecialchars($fallback, ENT_QUOTES);
    if (!preg_match('#^https?://#i', $path) && $fromAdmin) $path = '../' . ltrim($path, '/');
    return htmlspecialchars($path, ENT_QUOTES);
}

function getMoviePoster($movie, $fromAdmin = false) {
    return assetUrl($movie['poster'] ?? '', 'https://placehold.co/400x600/e50914/ffffff?text=Poster', $fromAdmin);
}

function getMovieBanner($movie, $fromAdmin = false) {
    return assetUrl(($movie['banner'] ?? '') ?: ($movie['poster'] ?? ''), 'https://placehold.co/1920x1080/141414/ffffff?text=Streamtube', $fromAdmin);
}

function getHeroBanner($slide, $fromAdmin = false) {
    return assetUrl($slide['banner'] ?? '', 'https://placehold.co/1920x1080/141414/ffffff?text=Streamtube', $fromAdmin);
}

function getUserAvatar($user, $fromAdmin = false) {
    $fallback = 'https://ui-avatars.com/api/?name=' . urlencode($user['name'] ?? 'User') . '&background=e50914&color=fff';
    return assetUrl($user['avatar'] ?? '', $fallback, $fromAdmin);
}

function hasActiveMembership($user) {
    if (($user['membership_status'] ?? 'none') !== 'active') return false;
    $exp = $user['membership_expired_at'] ?? null;
    return !$exp || strtotime($exp) > time();
}

function getMembershipName($user) {
    return hasActiveMembership($user) ? ($user['membership_name'] ?? 'Member') : 'Regular';
}

function getMembershipBadge($user) {
    $slug = hasActiveMembership($user) ? ($user['membership_slug'] ?? 'regular') : 'regular';
    return '<span class="membership-badge membership-' . htmlspecialchars($slug) . '">' . htmlspecialchars(getMembershipName($user)) . '</span>';
}

function getUserDisplayName($user) {
    $name = htmlspecialchars($user['name'] ?? 'User');
    if (!hasActiveMembership($user)) return $name;
    return $name . ' <span class="membership-name-inline">(' . htmlspecialchars(getMembershipName($user)) . ')</span>';
}
