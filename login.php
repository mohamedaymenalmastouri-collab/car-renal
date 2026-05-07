<?php
require_once __DIR__ . '/db.php';
session_start();

if (isset($_SESSION['agent_id'])) {
    header('Location: dashboard.html');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: index1.html');
    exit;
}

$username = trim($_POST['username'] ?? '');
$password = $_POST['password']      ?? '';

if ($username === '' || $password === '') {
    header('Location: index1.html?error=' . urlencode('Please fill in all fields.'));
    exit;
}

$pdo  = getDB();
$stmt = $pdo->prepare(
    'SELECT id, username, password_hash, is_active
     FROM agents WHERE username = :username LIMIT 1'
);
$stmt->execute([':username' => $username]);
$agent = $stmt->fetch();

if (!$agent || !password_verify($password, $agent['password_hash'])) {
    header('Location: index1.html?error=' . urlencode('Invalid username or password.'));
    exit;
}

if (!(int)$agent['is_active']) {
    header('Location: index1.html?error=' . urlencode('Your account is disabled. Contact an administrator.'));
    exit;
}

session_regenerate_id(true);
$_SESSION['agent_id']       = $agent['id'];
$_SESSION['agent_username'] = $agent['username'];

header('Location: dashboard.html');
exit;

// Log the user in automatically
session_start();
$_SESSION['agent_id'] = $pdo->lastInsertId();
$_SESSION['agent_username'] = $username;

// Redirect to dashboard
header('Location: dashboard.html');
exit;
