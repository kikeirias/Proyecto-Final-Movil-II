<?php
require __DIR__ . '/../conexion.php';

$user_id = $_GET['user_id'] ?? null;

if(!$user_id) {
    echo json_encode(['error' => 'ID de usuario es requerido']);
    exit();
}

$sql = "SELECT user_id, nombre, email, pais, foto_perfil , peso_kg
        FROM usuarios 
        WHERE user_id = ?";

$stmt = $conn->prepare($sql);
$stmt->execute([$user_id]);
$perfil = $stmt->fetch(PDO::FETCH_ASSOC);

if($perfil) {
    echo json_encode($perfil);
} else {
    echo json_encode(['error' => 'Usuario no encontrado']);
}
?>