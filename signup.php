<?php
require_once __DIR__ . '/db.php';

// ── Only accept POST ──────────────────────────────────────
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: index1.html');
    exit;
}

// ── Collect & sanitise input ──────────────────────────────
$username  = trim($_POST['username']  ?? '');
$email     = trim($_POST['email']     ?? '');
$phone     = trim($_POST['phone']     ?? '');
$dob       = trim($_POST['date']      ?? '');
$password  = $_POST['password']       ?? '';
$confirm   = $_POST['confirmPassword']?? '';

// ── Validation ────────────────────────────────────────────
$errors = [];

if ($username === '' || strlen($username) < 3) {
    $errors[] = 'Username must be at least 3 characters.';
}
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    $errors[] = 'Invalid email address.';
}
if ($phone === '') {
    $errors[] = 'Phone number is required.';
}
if ($dob === '' || !strtotime($dob)) {
    $errors[] = 'Valid date of birth is required.';
}
if (strlen($password) < 8) {
    $errors[] = 'Password must be at least 8 characters.';
}
if ($password !== $confirm) {
    $errors[] = 'Passwords do not match.';
}

if (!empty($errors)) {
    $msg = urlencode(implode(' ', $errors));
    header("Location: index1.html?error=$msg");
    exit;
}

// ── Check for duplicate username / email ──────────────────
$pdo  = getDB();
$stmt = $pdo->prepare(
    'SELECT id FROM agents WHERE username = :u OR email = :e LIMIT 1'
);
$stmt->execute([':u' => $username, ':e' => $email]);

if ($stmt->fetch()) {
    $msg = urlencode('Username or email already exists.');
    header("Location: index1.html?error=$msg");
    exit;
}

// In signup.php
if (!preg_match('/[A-Z]/', $password) || !preg_match('/[0-9]/', $password) || !preg_match('/[^a-zA-Z\d]/', $password)) {
    $errors[] = 'Password must include uppercase, numbers, and special characters.';
}

try {
    $insert->execute([
        ':username' => $username,
        ':email'    => $email,
        ':phone'    => $phone,
        ':dob'      => $dob,
        ':hash'     => $hash,
    ]);
} catch (PDOException $e) {
    error_log('Signup insert failed: ' . $e->getMessage());
    $msg = urlencode('Registration failed. Please try again.');
    header("Location: index1.html?error=$msg");
    exit;
}

// ── Success ───────────────────────────────────────────────
$msg = urlencode('Account created! You can now log in.');
header("Location: index1.html?success=$msg");
exit;

