<?php
require __DIR__ . '/../conexion.php';
// Establecer zona horaria (solo una vez es suficiente)
date_default_timezone_set('America/Tegucigalpa');
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$userId = $_GET['user_id'] ?? 0;

try {
    $stmt = $conn->prepare("
    SELECT 
        u.user_id as id, 
        u.nombre, 
        u.email, 
        u.foto_perfil, 
        u.pais,
        a.fecha_amistad
    FROM (
        -- Amigos que TÚ agregaste (tú eres user_id)
        SELECT amigo_id as user_id, fecha_amistad 
        FROM amigos 
        WHERE user_id = ? AND amistad_activa = 1
        
        UNION
        
        -- Usuarios que TE agregaron (tú eres amigo_id)
        SELECT user_id as user_id, fecha_amistad 
        FROM amigos 
        WHERE amigo_id = ? AND amistad_activa = 1
    ) a
    JOIN usuarios u ON a.user_id = u.user_id
    ORDER BY a.fecha_amistad DESC
");
$stmt->execute([$userId, $userId]);
    $amigos = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Procesamiento de imágenes (igual que en tu endpoint anterior)
    $base_url = 'http://' . $_SERVER['HTTP_HOST'] . dirname(dirname($_SERVER['SCRIPT_NAME'])) . '/';
    
    $resultado = array_map(function($amigo) use ($base_url) {
        // ... (mismo código de procesamiento de imagen que en tu endpoint anterior)
        return [
            'id' => (int)$amigo['id'],
            'nombre' => $amigo['nombre'],
            'email' => $amigo['email'],
            'pais' => $amigo['pais'],
            'foto_perfil' => $amigo['foto_perfil'] ?? null,
            'fecha_amistad' => $amigo['fecha_amistad']
        ];
    }, $amigos);

    echo json_encode([
        'success' => true,
        'usuarios' => $resultado
    ]);

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'error' => 'Error al obtener amigos',
        'details' => $e->getMessage()
    ]);
}