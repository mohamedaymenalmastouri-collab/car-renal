<?php
session_start();
if (!isset($_SESSION['agent_id'])) {
    header('Location: index1.html'); // Redirect to login if not logged in
    exit;
}
?>