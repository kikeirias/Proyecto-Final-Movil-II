<?php
require __DIR__ . '/../conexion.php';

$data = json_decode(file_get_contents("php://input"), true);

if(empty($data['codigo'])) {
    echo json_encode(['error' => 'Código de verificación es requerido']);
    exit();
}

$sql = "UPDATE usuarios SET verificado = 1 WHERE codigo_verificacion = ?";
$stmt = $conn->prepare($sql);
$stmt->execute([$data['codigo']]);

if($stmt->rowCount() > 0) {
    echo json_encode(['success' => true]);
} else {
    echo json_encode(['error' => 'Código de verificación inválido']);
}
?>