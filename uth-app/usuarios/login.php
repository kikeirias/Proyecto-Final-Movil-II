<?php
header('Content-Type: application/json; charset=utf-8');
require __DIR__ . '/../conexion.php';

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception("Método no permitido", 405);
    }

    $inputJSON = file_get_contents('php://input');
    $input = json_decode($inputJSON, true);

    $email = $_POST['email'] ?? $input['email'] ?? null;
    $password = $_POST['password'] ?? $input['password'] ?? null;

    if (!$email || !$password) {
        throw new Exception("Correo y contraseña son requeridos", 400);
    }

    $stmt = $conn->prepare("SELECT * FROM usuarios WHERE email = ?");
    $stmt->execute([$email]);
    $usuario = $stmt->fetch(PDO::FETCH_ASSOC);

    if (!$usuario || !password_verify($password, $usuario['password_hash'])) {
        throw new Exception("Credenciales incorrectas", 401);
    }

    unset($usuario['password_hash']); // No enviar el hash al cliente

    echo json_encode([
        'success' => true,
        'perfil' => $usuario
    ], JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {
    http_response_code($e->getCode() >= 400 ? $e->getCode() : 500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}
?>
