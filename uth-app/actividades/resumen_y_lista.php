<?php
require __DIR__ . '/../conexion.php';

header('Content-Type: application/json');

$user_id = $_GET['user_id'] ?? null;

if (!$user_id) {
    echo json_encode(['success' => false, 'error' => 'ID de usuario requerido']);
    exit();
}

// RESUMEN GENERAL
$sqlResumen = "SELECT 
    COUNT(*) AS total_actividades,
    SUM(distancia_km) AS distancia_total,
    SUM(calorias_quemadas) AS calorias_totales,
    COALESCE(SUM(pasos), 0) AS pasos
    FROM actividades
    WHERE user_id = ?";

$stmtResumen = $conn->prepare($sqlResumen);
$stmtResumen->execute([$user_id]);
$resumen = $stmtResumen->fetch(PDO::FETCH_ASSOC);

// LISTA DETALLADA
$sqlLista = "SELECT 
    tipo_actividad,
    fecha_hora_inicio,
    distancia_km,
    calorias_quemadas,
    pasos
    FROM actividades
    WHERE user_id = ?
    ORDER BY fecha_hora_inicio DESC";

$stmtLista = $conn->prepare($sqlLista);
$stmtLista->execute([$user_id]);
$lista = $stmtLista->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    'success' => true,
    'resumen' => $resumen,
    'actividades' => $lista
]);
