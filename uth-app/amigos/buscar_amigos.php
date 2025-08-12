<?php
require __DIR__ . '/../conexion.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$correo = $_GET['correo'] ?? '';
$userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;

if (empty($correo) || $userId <= 0) {
    echo json_encode([
        'success' => false,
        'error' => 'Parámetros inválidos'
    ]);
    exit();
}

try {
    $sql = "
        SELECT 
            u.user_id AS id,
            u.nombre,
            u.email,
            u.foto_perfil
        FROM usuarios u
        WHERE u.email LIKE :correo
          AND u.user_id != :user_id
          AND u.user_id NOT IN (
              SELECT amigo_id FROM amigos WHERE user_id = :user_id_2
          )
        LIMIT 50
    ";

    $stmt = $conn->prepare($sql);
    $stmt->bindValue(':correo', '%' . $correo . '%', PDO::PARAM_STR);
    $stmt->bindValue(':user_id', $userId, PDO::PARAM_INT);
    $stmt->bindValue(':user_id_2', $userId, PDO::PARAM_INT);
    $stmt->execute();

    $amigos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $amigos = array_map(function($amigo) {
        return [
            'id' => (int)$amigo['id'],
            'nombre' => $amigo['nombre'],
            'email' => $amigo['email'],
            'foto_perfil' => $amigo['foto_perfil'] // ya viene con data:image/... base64
        ];
    }, $amigos);

    echo json_encode([
        'success' => true,
        'amigos' => $amigos
    ]);

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'error' => 'Error en base de datos',
        'system_error' => $e->getMessage()
    ]);
}
