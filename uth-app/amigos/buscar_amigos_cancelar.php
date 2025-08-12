<?php
require __DIR__ . '/../conexion.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;

if ($userId <= 0) {
    echo json_encode([
        'success' => false,
        'error' => 'Parámetro user_id inválido'
    ]);
    exit();
}

try {
    // CONSULTA OPTIMIZADA (usa parámetros posicionales para evitar HY093)
    $sql = "
        SELECT 
            u.user_id AS id,
            u.nombre,
            u.email,
            u.foto_perfil
        FROM usuarios u
        INNER JOIN amigos a ON u.user_id = a.amigo_id
        WHERE a.user_id = ?
          AND u.user_id != ?
        LIMIT 50
    ";

    $stmt = $conn->prepare($sql);
    $stmt->execute([$userId, $userId]);  // <-- Así se evita HY093

    $amigos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Formatear respuesta (manteniendo el formato que necesitas)
    echo json_encode([
        'success' => true,
        'amigos' => array_map(function($amigo) {
            return [
                'id' => (int)$amigo['id'],
                'nombre' => $amigo['nombre'],
                'email' => $amigo['email'],
                'foto_perfil' => $amigo['foto_perfil'] // Se devuelve tal cual está en la BD
            ];
        }, $amigos)
    ]);

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'error' => 'Error en la base de datos',
        'system_error' => $e->getMessage(),
        'query_debug' => $sql  // Para diagnóstico (eliminar en producción)
    ]);
}
?>