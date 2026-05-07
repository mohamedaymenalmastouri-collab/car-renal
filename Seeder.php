<?php
// ═══════════════════════════════════════════════════════════
//  Car Rental — Database Seeder
//  Place in your project root and run once:
//    - Browser : http://localhost/seeder.php
//    - Terminal: php seeder.php
//  DELETE this file from your server after running it!
// ═══════════════════════════════════════════════════════════

// ── Config (same as db.php) ───────────────────────────────
define('DB_HOST',    'localhost');
define('DB_NAME',    'car_rental');
define('DB_USER',    'root');       // ← your MySQL username
define('DB_PASS',    '');           // ← your MySQL password
define('DB_CHARSET', 'utf8mb4');

$isCLI = php_sapi_name() === 'cli';
$nl    = $isCLI ? "\n" : "<br>\n";

function log_msg(string $msg, string $type = 'info', bool $isCLI = false): void {
    $icons = ['info' => '•', 'ok' => '✓', 'error' => '✗', 'title' => '══'];
    $icon  = $icons[$type] ?? '•';
    if ($isCLI) {
        echo "$icon  $msg\n";
    } else {
        $colors = ['ok' => '#27ae60', 'error' => '#e74c3c', 'title' => '#df641c', 'info' => '#555'];
        $color  = $colors[$type] ?? '#555';
        echo "<p style='font-family:monospace;color:$color;margin:4px 0'>$icon &nbsp;$msg</p>\n";
    }
}

// ── HTML wrapper (browser only) ───────────────────────────
if (!$isCLI) {
    echo '<!DOCTYPE html><html><head><meta charset="UTF-8">
    <title>DB Seeder</title>
    <style>
      body{font-family:Arial,sans-serif;background:#0e0e0e;color:#eee;padding:2rem;max-width:700px;margin:auto}
      h1{color:#df641c;font-size:1.8rem;margin-bottom:1.5rem}
      .box{background:#1a1a1a;border:1px solid #333;border-radius:8px;padding:1.5rem;margin-bottom:1rem}
      .done{background:#1a2e1a;border-color:#27ae60}
    </style></head><body>
    <h1>🚗 Car Rental — DB Seeder</h1><div class="box">';
}

log_msg('Car Rental Database Seeder', 'title', $isCLI);
log_msg('Starting...', 'info', $isCLI);

// ── Connect (without selecting a DB first so we can create it) ──
try {
    $pdo = new PDO(
        "mysql:host=" . DB_HOST . ";charset=" . DB_CHARSET,
        DB_USER, DB_PASS,
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
    log_msg('Connected to MySQL', 'ok', $isCLI);
} catch (PDOException $e) {
    log_msg('Connection failed: ' . $e->getMessage(), 'error', $isCLI);
    exit(1);
}

// ── Run a SQL file statement by statement ─────────────────
function runSQLFile(PDO $pdo, string $file, bool $isCLI): void {
    if (!file_exists($file)) {
        log_msg("File not found: $file", 'error', $isCLI);
        return;
    }

    $sql        = file_get_contents($file);
    // Remove comments and split on semicolons
    $sql        = preg_replace('/--[^\n]*\n/', "\n", $sql);
    $statements = array_filter(
        array_map('trim', explode(';', $sql)),
        fn($s) => $s !== ''
    );

    foreach ($statements as $stmt) {
        try {
            $pdo->exec($stmt);
        } catch (PDOException $e) {
            log_msg('SQL error: ' . $e->getMessage(), 'error', $isCLI);
            log_msg('Statement: ' . substr($stmt, 0, 80) . '…', 'info', $isCLI);
        }
    }
}

// ── STEP 1 — Create DB & tables ───────────────────────────
log_msg('Creating database and tables...', 'info', $isCLI);
runSQLFile($pdo, __DIR__ . '/schema.sql', $isCLI);
log_msg('Schema applied', 'ok', $isCLI);

// Select the database
$pdo->exec('USE ' . DB_NAME);

// ── STEP 2 — Check if already seeded ─────────────────────
$count = $pdo->query('SELECT COUNT(*) FROM department')->fetchColumn();
if ((int)$count > 0) {
    log_msg('Tables already have data — skipping seed to avoid duplicates.', 'info', $isCLI);
} else {
    log_msg('Inserting seed data...', 'info', $isCLI);
    runSQLFile($pdo, __DIR__ . '/seed.sql', $isCLI);
    log_msg('Seed data inserted', 'ok', $isCLI);
}

// ── STEP 3 — Summary ─────────────────────────────────────
$tables = ['department', 'agents', 'customers', 'cars', 'bookings'];
log_msg('', 'info', $isCLI);
log_msg('Row counts:', 'title', $isCLI);
foreach ($tables as $table) {
    $n = $pdo->query("SELECT COUNT(*) FROM `$table`")->fetchColumn();
    log_msg(str_pad($table, 15) . " → $n rows", 'ok', $isCLI);
}

if (!$isCLI) {
    echo '</div><div class="box done">';
}

log_msg('', 'info', $isCLI);
log_msg('Done! Delete seeder.php from your server now.', 'title', $isCLI);

if (!$isCLI) {
    echo '</div></body></html>';
}