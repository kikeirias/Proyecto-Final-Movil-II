<?php 
require __DIR__ . '/../conexion.php';

date_default_timezone_set('America/Tegucigalpa'); // Honduras
$fechaActual = new DateTime(); // Ahora usará la zona horaria de Honduras
$fechaFormateada = $fechaActual->format('Y-m-d H:i:s');
header('Content-Type: application/json');

$user_id = $_GET['user_id'] ?? null;
$year = $_GET['year'] ?? date('Y');

if (!$user_id) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'ID de usuario requerido']);
    exit();
}

try {
    $sql = "SELECT 
                MONTH(a.fecha_hora_inicio) AS mes,
                COUNT(*) AS total_actividades,
                SUM(a.distancia_km) AS distancia_total,
                SUM(a.calorias_quemadas) AS calorias_totales,
                COALESCE(SUM(a.pasos), 0) AS pasos
            FROM actividades a
            WHERE a.user_id = ? 
            AND YEAR(a.fecha_hora_inicio) = ?
            GROUP BY mes
            ORDER BY mes";

    $stmt = $conn->prepare($sql);
    $stmt->execute([$user_id, $year]);
    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $actividad_por_mes = array_map(function($row) {
        return [
            'mes' => (int)$row['mes'],
            'total_actividades' => (int)$row['total_actividades'],
            'distancia_total' => (float)$row['distancia_total'],
            'calorias_totales' => (float)$row['calorias_totales'],
            'pasos' => (int)$row['pasos']
        ];
    }, $result);

    echo json_encode([
        'success' => true,
        'data' => $actividad_por_mes
    ]);

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Error en la base de datos',
        'details' => $e->getMessage()
    ]);
}
?>