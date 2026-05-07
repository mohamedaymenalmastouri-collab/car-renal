<?php
header('Content-Type: application/json');

// 1. Database Connection
$host = 'localhost';
$db   = 'car_rental_db';
$user = 'root';
$pass = '';

require_once 'db.php';
try {
    $pdo = getDB();
} catch (Exception $e) {
    echo json_encode(['ok' => false, 'msg' => 'Database error']);
    exit;
}

$action = $_POST['action'] ?? '';

// 2. Action Routing
switch ($action) {
    case 'get_data':
        // Fetch Customers
        $stmtC = $pdo->query("SELECT id, first_name, last_name, email, is_blocked FROM customers");
        $customers = $stmtC->fetchAll(PDO::FETCH_ASSOC);

        // Fetch Agents
        $stmtA = $pdo->query("SELECT id, username, role, is_active FROM agents");
        $agents = $stmtA->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode([
            'ok' => true,
            'customers' => $customers,
            'agents' => $agents
        ]);
        break;

    case 'block_customer':
        $id = $_POST['id'];
        $reason = $_POST['reason'];
        $stmt = $pdo->prepare("UPDATE customers SET is_blocked = 1, blocked_reason = ? WHERE id = ?");
        $success = $stmt->execute([$reason, $id]);
        
        echo json_encode(['ok' => $success, 'msg' => $success ? 'User blocked' : 'Error']);
        break;

    default:
        echo json_encode(['ok' => false, 'msg' => 'Invalid action']);
        break;
}
?>