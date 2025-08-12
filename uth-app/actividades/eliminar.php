<?php
require __DIR__ . '/../conexion.php';

$data = json_decode(file_get_contents("php://input"), true);

if(empty($data['user_id']) || empty($data['activity_id'])) {
    echo json_encode(['error' => 'Datos incompletos']);
    exit();
}

// Verificar que la actividad pertenece al usuario
$sql_check = "SELECT user_id FROM actividades WHERE activity_id = ?";
$stmt_check = $conn->prepare($sql_check);
$stmt_check->execute([$data['activity_id']]);
$owner_id = $stmt_check->fetchColumn();

if($owner_id != $data['user_id']) {
    echo json_encode(['error' => 'No tienes permiso para eliminar esta actividad']);
    exit();
}

// Eliminar actividad
$sql = "DELETE FROM actividades WHERE activity_id = ?";
$stmt = $conn->prepare($sql);
$stmt->execute([$data['activity_id']]);

if($stmt->rowCount() > 0) {
    echo json_encode(['success' => true, 'message' => 'Actividad eliminada']);
} else {
    echo json_encode(['error' => 'No se pudo eliminar la actividad']);
}
?>