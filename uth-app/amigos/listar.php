<?php
require __DIR__ . '/../conexion.php';

header('Content-Type: application/json');

$user_id = $_GET['id'] ?? null;

if (!$user_id || !is_numeric($user_id)) {
    echo json_encode(['success' => false, 'error' => 'Se requiere un ID de usuario válido']);
    exit();
}

try {
    $sql = "SELECT 
                u.foto_perfil,
                u.pais,
                u.user_id,
                CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
                a.fecha_amistad
            FROM amigos a
            JOIN usuarios u ON a.amigo_id = u.user_id
            WHERE a.user_id = ? AND a.amistad_activa = 1
            ORDER BY a.fecha_amistad DESC";

    $stmt = $conn->prepare($sql);
    $stmt->execute([$user_id]);
    $amigos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $resultado = array_map(function($amigo) {
        return [
            'foto' => $amigo['foto_perfil'] ? base64_encode($amigo['foto_perfil']) : null,
            'pais' => $amigo['pais'],
            'id' => (int)$amigo['user_id'],
            'nombre' => $amigo['nombre_completo'],
            'fecha' => $amigo['fecha_amistad']
        ];
    }, $amigos);

    echo json_encode([
        'success' => true,
        'amigos' => $resultado,
        'total' => count($resultado)
    ]);

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'error' => 'Error al obtener amigos',
        'detalles' => $e->getMessage()
    ]);
}
?>
