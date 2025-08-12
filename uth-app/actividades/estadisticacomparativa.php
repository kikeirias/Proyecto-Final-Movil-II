<?php
require __DIR__ . '/../conexion.php';
date_default_timezone_set('America/Tegucigalpa'); // Zona horaria de Honduras

header('Content-Type: application/json');

$user_id = $_GET['user_id'] ?? null;
if (!$user_id) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'ID de usuario requerido']);
    exit();
}

try {
    $currentDate = new DateTime();
    
    // Comparativas
    $comparisonData = [
        'day' => comparePeriods($conn, $user_id, $currentDate, 'day'),
        'week' => comparePeriods($conn, $user_id, $currentDate, 'week'),
        'month' => comparePeriods($conn, $user_id, $currentDate, 'month')
    ];
    
    echo json_encode([
        'success' => true,
        'data' => $comparisonData
    ]);

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Error en la base de datos',
        'details' => $e->getMessage()
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Error general',
        'details' => $e->getMessage()
    ]);
}

/**
 * Compara el periodo actual con el anterior
 */
function comparePeriods($conn, $user_id, $currentDate, $type) {
    $currentPeriod = clone $currentDate;
    $previousPeriod = clone $currentDate;
    
    // Definir el periodo anterior según el tipo
    switch ($type) {
        case 'day':
            $previousPeriod->modify('-1 day');
            break;
        case 'week':
            $previousPeriod->modify('-1 week');
            break;
        case 'month':
            $previousPeriod->modify('-1 month');
            break;
    }
    
    // Obtener datos
    $currentData = getPeriodData($conn, $user_id, $currentPeriod, $type);
    $previousData = getPeriodData($conn, $user_id, $previousPeriod, $type);
    
    // Determinar si hay datos en ambos periodos
    $currentHasData = $currentData['total_actividades'] > 0;
    $previousHasData = $previousData['total_actividades'] > 0;
    
    // Inicializar diferencias y porcentajes
    $differences = [
        'total_actividades' => null,
        'distancia_total' => null,
        'calorias_totales' => null,
        'pasos' => null
    ];
    
    $percentages = [
        'total_actividades_change' => null,
        'distancia_total_change' => null,
        'calorias_totales_change' => null,
        'pasos_change' => null
    ];
    
    // Calcular diferencias solo si ambos periodos tienen datos
    if ($currentHasData && $previousHasData) {
        $differences = [
            'total_actividades' => $currentData['total_actividades'] - $previousData['total_actividades'],
            'distancia_total' => $currentData['distancia_total'] - $previousData['distancia_total'],
            'calorias_totales' => $currentData['calorias_totales'] - $previousData['calorias_totales'],
            'pasos' => $currentData['pasos'] - $previousData['pasos']
        ];
        
        // Calcular porcentajes evitando división por cero
        foreach ($differences as $key => $difference) {
            $base = $previousData[$key] != 0 ? $previousData[$key] : 1;
            $percentages[$key.'_change'] = round(($difference / $base) * 100, 2);
        }
    }
    
    return [
        'current_period' => [
            'start_date' => $currentPeriod->format('Y-m-d'),
            'has_data' => $currentHasData,
            'data' => $currentData
        ],
        'previous_period' => [
            'start_date' => $previousPeriod->format('Y-m-d'),
            'has_data' => $previousHasData,
            'data' => $previousData
        ],
        'comparison_available' => $currentHasData && $previousHasData,
        'differences' => $differences,
        'percent_changes' => $percentages,
        'message' => getComparisonMessage($currentHasData, $previousHasData, $type)
    ];
}

/**
 * Genera mensajes descriptivos según la disponibilidad de datos
 */
function getComparisonMessage($currentHasData, $previousHasData, $type) {
    $periodNames = [
        'day' => ['current' => 'hoy', 'previous' => 'ayer'],
        'week' => ['current' => 'esta semana', 'previous' => 'la semana pasada'],
        'month' => ['current' => 'este mes', 'previous' => 'el mes pasado']
    ];
    
    if (!$currentHasData && !$previousHasData) {
        return "No hay datos disponibles ni para {$periodNames[$type]['current']} ni para {$periodNames[$type]['previous']}.";
    }
    
    if (!$currentHasData) {
        return "No hay datos disponibles para {$periodNames[$type]['current']}, pero hay datos para {$periodNames[$type]['previous']}.";
    }
    
    if (!$previousHasData) {
        return "No hay datos disponibles para {$periodNames[$type]['previous']}, pero hay datos para {$periodNames[$type]['current']}.";
    }
    
    return "Comparación disponible entre {$periodNames[$type]['current']} y {$periodNames[$type]['previous']}.";
}

/**
 * Obtiene los datos de actividades para un periodo específico
 */
function getPeriodData($conn, $user_id, $date, $type) {
    $startDate = clone $date;
    $endDate = clone $date;
    
    switch ($type) {
        case 'day':
            $startDate->setTime(0, 0, 0);
            $endDate->setTime(23, 59, 59);
            break;
        case 'week':
            // Corrección para semana: desde el lunes hasta el domingo de la misma semana
            $startDate->modify('Monday this week')->setTime(0, 0, 0);
            $endDate->modify('Sunday this week')->setTime(23, 59, 59);
            
            // Para la semana anterior, ya estamos pasando una fecha que es 1 semana antes
            // por el modify('-1 week') en la función comparePeriods
            break;
        case 'month':
            $startDate->modify('first day of this month')->setTime(0, 0, 0);
            $endDate->modify('last day of this month')->setTime(23, 59, 59);
            break;
    }
    
    $sql = "SELECT 
                COUNT(*) AS total_actividades,
                COALESCE(SUM(distancia_km), 0) AS distancia_total,
                COALESCE(SUM(calorias_quemadas), 0) AS calorias_totales,
                COALESCE(SUM(pasos), 0) AS pasos
            FROM actividades
            WHERE user_id = ?
            AND fecha_hora_inicio BETWEEN ? AND ?";
    
    $stmt = $conn->prepare($sql);
    $stmt->execute([
        $user_id,
        $startDate->format('Y-m-d H:i:s'),
        $endDate->format('Y-m-d H:i:s')
    ]);
    
    $result = $stmt->fetch(PDO::FETCH_ASSOC);
    
    return [
        'total_actividades' => (int)$result['total_actividades'],
        'distancia_total' => (float)$result['distancia_total'],
        'calorias_totales' => (float)$result['calorias_totales'],
        'pasos' => (int)$result['pasos']
    ];
}
?>