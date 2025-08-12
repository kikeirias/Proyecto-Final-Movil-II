<?php
header('Content-Type: application/json; charset=utf-8');
require __DIR__ . '/../conexion.php';

date_default_timezone_set('America/Tegucigalpa');
ini_set('upload_max_filesize', '10M');
ini_set('post_max_size', '12M');

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception("Método no permitido", 405);
    }

    $inputJSON = file_get_contents('php://input');
    $input = json_decode($inputJSON, true);

    $nombre = $_POST['nombre'] ?? $input['nombre'] ?? null;
    $email = $_POST['email'] ?? $input['email'] ?? null;
    $password = $_POST['password'] ?? $input['password'] ?? null;
    $pais = $_POST['pais'] ?? $input['pais'] ?? null;
    $peso_kg = $_POST['peso_kg'] ?? $input['peso_kg'] ?? 0.0;

    if (empty($nombre) || empty($email) || empty($password) || empty($pais)) {
        throw new Exception("Todos los campos son requeridos", 400);
    }

    if (!is_numeric($peso_kg)) {
        throw new Exception("El peso debe ser un valor numérico", 400);
    }

    $foto_perfil = null;
    if (isset($_FILES['foto_perfil']) && $_FILES['foto_perfil']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['foto_perfil'];

        $allowedTypes = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/gif' => 'gif'];
        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mime = finfo_file($finfo, $file['tmp_name']);
        finfo_close($finfo);

        if (!array_key_exists($mime, $allowedTypes)) {
            throw new Exception("Solo se permiten imágenes JPEG, PNG o GIF", 400);
        }

        if ($file['size'] > 5 * 1024 * 1024) {
            throw new Exception("La imagen no debe exceder 5MB", 400);
        }

        $binario = file_get_contents($file['tmp_name']);
        $foto_perfil = 'data:' . $mime . ';base64,' . base64_encode($binario);
    }

    $stmt = $conn->prepare("SELECT COUNT(*) FROM usuarios WHERE email = ?");
    $stmt->execute([$email]);
    if ($stmt->fetchColumn() > 0) {
        throw new Exception("El email ya está registrado", 409);
    }

    $hash = password_hash($password, PASSWORD_BCRYPT);

    $stmt = $conn->prepare("INSERT INTO usuarios 
        (nombre, email, password_hash, pais, foto_perfil, peso_kg) 
        VALUES (?, ?, ?, ?, ?, ?)");

    $stmt->execute([
        $nombre,
        $email,
        $hash,
        $pais,
        $foto_perfil ?? '',
        floatval($peso_kg)
    ]);

    $userId = $conn->lastInsertId();

    echo json_encode([
        'success' => true,
        'user_id' => $userId,
        'email' => $email,
        'foto_perfil_preview' => $foto_perfil,
        'peso_kg' => floatval($peso_kg),
        'message' => "Registro exitoso."
    ], JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {
    http_response_code($e->getCode() >= 400 ? $e->getCode() : 500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage(),
        'details' => $e->getTraceAsString()
    ], JSON_UNESCAPED_UNICODE);
}
?>
