<?php
require __DIR__ . '/../conexion.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;
$friendId = isset($_GET['friend_id']) ? (int)$_GET['friend_id'] : 0;

if ($userId <= 0 || $friendId <= 0) {
    echo json_encode(['success' => false, 'error' => 'IDs inválidos']);
    exit();
}

try {
    // 1. Verificar EXACTAMENTE cómo está almacenada la relación
    $debugSql = "SELECT * FROM amigos WHERE 
                (user_id = ? AND amigo_id = ?) OR
                (user_id = ? AND amigo_id = ?)";
    
    $debugStmt = $conn->prepare($debugSql);
    $debugStmt->execute([$userId, $friendId, $friendId, $userId]);
    $existingRelations = $debugStmt->fetchAll(PDO::FETCH_ASSOC);

    if (empty($existingRelations)) {
        echo json_encode([
            'success' => false,
            'error' => 'Relación no encontrada',
            'debug' => [
                'query' => $debugSql,
                'params' => [$userId, $friendId, $friendId, $userId],
                'suggested_fix' => 'Verifica si la relación está almacenada solo en una dirección'
            ]
        ]);
        exit();
    }

    // 2. Eliminar relación (considerando que puede estar en una sola dirección)
    $deleteSql = "DELETE FROM amigos WHERE 
                 (user_id = ? AND amigo_id = ?)";
    
    $deleteStmt = $conn->prepare($deleteSql);
    $deleteStmt->execute([$userId, $friendId]);
    $rowsDeleted = $deleteStmt->rowCount();

    // 3. Intentar eliminar la dirección inversa por si acaso
    $deleteStmt->execute([$friendId, $userId]);
    $rowsDeleted += $deleteStmt->rowCount();

    if ($rowsDeleted > 0) {
        echo json_encode([
            'success' => true,
            'message' => 'Relación eliminada',
            'details' => [
                'relations_found' => $existingRelations,
                'rows_deleted' => $rowsDeleted
            ]
        ]);
    } else {
        echo json_encode([
            'success' => false,
            'error' => 'No se pudo eliminar a pesar de encontrar relaciones',
            'debug_data' => $existingRelations
        ]);
    }

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'error' => 'Error en la base de datos',
        'system_error' => $e->getMessage(),
        'query' => isset($deleteSql) ? $deleteSql : $debugSql
    ]);
}
?>