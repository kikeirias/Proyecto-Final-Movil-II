<?php
require __DIR__ . '/../conexion.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$data = json_decode(file_get_contents("php://input"), true);
$userId = $data['user_id'] ?? 0;
$amigoId = $data['amigo_id'] ?? 0;

if (empty($userId) || empty($amigoId)) {
    echo json_encode(['success' => false, 'error' => 'Datos incompletos']);
    exit();
}

try {
    $stmt = $conn->prepare("
        INSERT INTO amigos (user_id, amigo_id)
        VALUES (:user_id, :amigo_id)
    ");
    $stmt->execute([
        ':user_id' => $userId,
        ':amigo_id' => $amigoId
    ]);

    echo json_encode(['success' => true]);
} catch (PDOException $e) {
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
?>
