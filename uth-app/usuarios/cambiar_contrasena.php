<?php
header('Content-Type: application/json; charset=utf-8');
require __DIR__ . '/../conexion.php';

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception("Método no permitido", 405);
    }

    $user_id = $_POST['user_id'] ?? null;
    $actual = $_POST['actual'] ?? null;
    $nueva = $_POST['nueva'] ?? null;

    if (!$user_id || !$actual || !$nueva) {
        throw new Exception("Campos requeridos", 400);
    }

    $stmt = $conn->prepare("SELECT password_hash FROM usuarios WHERE user_id = ?");
    $stmt->execute([$user_id]);
    $usuario = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$usuario || !password_verify($actual, $usuario['password_hash'])) {
        throw new Exception("La contraseña actual no es válida", 401);
    }

    $nuevoHash = password_hash($nueva, PASSWORD_BCRYPT);
    $stmt = $conn->prepare("UPDATE usuarios SET password_hash = ? WHERE user_id = ?");
    $stmt->execute([$nuevoHash, $user_id]);

    echo json_encode(['success' => true, 'message' => 'Contraseña actualizada.']);
} catch (Exception $e) {
    http_response_code($e->getCode() >= 400 ? $e->getCode() : 500);
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
?>
