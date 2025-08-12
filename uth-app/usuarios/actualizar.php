<?php
header('Content-Type: application/json; charset=utf-8');
require __DIR__ . '/../conexion.php';

date_default_timezone_set('America/Tegucigalpa');

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        throw new Exception("Método no permitido", 405);
    }

    $user_id = $_POST['user_id'] ?? null;
    $nombre = $_POST['nombre'] ?? null;
    $email = $_POST['email'] ?? null;
    $password = $_POST['password'] ?? null;
    $pais = $_POST['pais'] ?? null;
    $peso_kg = $_POST['peso_kg'] ?? null;

    if (!$user_id || !$nombre || !$email || !$pais) {
        throw new Exception("Campos obligatorios incompletos", 400);
    }

    if (!is_numeric($peso_kg)) {
        throw new Exception("El peso debe ser numérico", 400);
    }

    // Comprobar si el email ya está en uso por otro usuario
    $stmt = $conn->prepare("SELECT COUNT(*) FROM usuarios WHERE email = ? AND user_id != ?");
    $stmt->execute([$email, $user_id]);
    if ($stmt->fetchColumn() > 0) {
        throw new Exception("El email ya está en uso por otro usuario", 409);
    }

    $foto_perfil = null;
    if (isset($_FILES['foto_perfil']) && $_FILES['foto_perfil']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['foto_perfil'];
        $allowedTypes = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/gif' => 'gif'];

        $finfo = finfo_open(FILEINFO_MIME_TYPE);
        $mime = finfo_file($finfo, $file['tmp_name']);
        finfo_close($finfo);

        if (!array_key_exists($mime, $allowedTypes)) {
            throw new Exception("Formato de imagen no válido", 400);
        }

        if ($file['size'] > 5 * 1024 * 1024) {
            throw new Exception("La imagen no debe superar los 5MB", 400);
        }

        $binario = file_get_contents($file['tmp_name']);
        $foto_perfil = 'data:' . $mime . ';base64,' . base64_encode($binario);
    }

    if (!empty($password)) {
        $password_hash = password_hash($password, PASSWORD_BCRYPT);
        $sql = "UPDATE usuarios 
                SET nombre = ?, email = ?, password_hash = ?, pais = ?, peso_kg = ?" . ($foto_perfil ? ", foto_perfil = ?" : "") . " 
                WHERE user_id = ?";
        $params = [$nombre, $email, $password_hash, $pais, $peso_kg];
    } else {
        $sql = "UPDATE usuarios 
                SET nombre = ?, email = ?, pais = ?, peso_kg = ?" . ($foto_perfil ? ", foto_perfil = ?" : "") . " 
                WHERE user_id = ?";
        $params = [$nombre, $email, $pais, $peso_kg];
    }

    if ($foto_perfil) {
        $params[] = $foto_perfil;
    }
    $params[] = $user_id;

    $stmt = $conn->prepare($sql);
    $stmt->execute($params);

    echo json_encode([
        'success' => true,
        'message' => 'Usuario actualizado correctamente'
    ], JSON_UNESCAPED_UNICODE);

} catch (Exception $e) {
    http_response_code($e->getCode() >= 400 ? $e->getCode() : 500);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage(),
        'trace' => $e->getTraceAsString()
    ], JSON_UNESCAPED_UNICODE);
}
?>
