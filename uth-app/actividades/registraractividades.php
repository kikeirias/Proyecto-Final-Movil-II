<?php
require __DIR__ . '/../conexion.php';
date_default_timezone_set('America/Tegucigalpa'); // Zona horaria de Honduras
$fechaActual = new DateTime(); // Ahora usará la zona horaria de Honduras
$fechaFormateada = $fechaActual->format('Y-m-d H:i:s');
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Manejar solicitudes OPTIONS para CORS
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

try {
    $input = file_get_contents('php://input');
    $data = json_decode($input, true);
    
    // Verificar si el JSON es válido
    if (json_last_error() !== JSON_ERROR_NONE) {
        throw new Exception('Formato JSON inválido: ' . json_last_error_msg());
    }

    // Validación de campos requeridos
    $requiredFields = [
        'user_id', 
        'fecha_hora_inicio', 
        'fecha_hora_fin', 
        'distancia_km', 
        'calorias_quemadas', 
        'pasos',
        'tipo_actividad'
    ];
    
    foreach ($requiredFields as $field) {
        if (!array_key_exists($field, $data)) {
            throw new Exception("El campo $field es requerido");
        }
    }
    
    // Validar formato de fechas
    $inicio = DateTime::createFromFormat('Y-m-d H:i:s', $data['fecha_hora_inicio']);
    $fin = DateTime::createFromFormat('Y-m-d H:i:s', $data['fecha_hora_fin']);
    
    if (!$inicio || !$fin) {
        throw new Exception('Formato de fecha inválido. Use YYYY-MM-DD HH:MM:SS');
    }

    // Validar que la fecha de fin sea posterior a la de inicio
    if ($fin <= $inicio) {
        throw new Exception('La fecha de fin debe ser posterior a la de inicio');
    }

    // Validar valores numéricos
    if (!is_numeric($data['distancia_km']) || $data['distancia_km'] < 0) {
        throw new Exception('La distancia debe ser un número positivo');
    }

    if (!is_numeric($data['pasos']) || $data['pasos'] < 0) {
        throw new Exception('El conteo de pasos debe ser un número positivo');
    }

    if (!is_numeric($data['calorias_quemadas']) || $data['calorias_quemadas'] < 0) {
        throw new Exception('Las calorías quemadas deben ser un número positivo');
    }

    // Verificar que el usuario existe
    $stmt = $conn->prepare("SELECT user_id FROM usuarios WHERE user_id = ?");
    $stmt->execute([$data['user_id']]);
    
    if (!$stmt->fetch()) {
        throw new Exception('Usuario no encontrado');
    }

    // Procesar datos opcionales
    $ruta_gps = isset($data['ruta_gps']) ? json_encode($data['ruta_gps']) : null;
    $ruta_inicio = $data['ruta_inicio'] ?? null;
    $ruta_fin = $data['ruta_fin'] ?? null;

    // Validar ruta GPS si está presente
    if ($ruta_gps && !json_decode($ruta_gps)) {
        throw new Exception('Formato de ruta GPS inválido');
    }

    // Insertar actividad con transacción
    $conn->beginTransaction();

    $sql = "INSERT INTO actividades (
            user_id, 
            fecha_hora_inicio, 
            fecha_hora_fin, 
            distancia_km, 
            calorias_quemadas, 
            ruta_gps, 
            pasos, 
            ruta_inicio, 
            ruta_fin, 
            tipo_actividad
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

    $stmt = $conn->prepare($sql);
    $success = $stmt->execute([
        $data['user_id'],
        $data['fecha_hora_inicio'],
        $data['fecha_hora_fin'],
        $data['distancia_km'],
        $data['calorias_quemadas'],
        $ruta_gps,
        $data['pasos'],
        $ruta_inicio,
        $ruta_fin,
        $data['tipo_actividad']
    ]);

    if (!$success) {
        throw new Exception('Error al registrar la actividad: ' . implode(' ', $stmt->errorInfo()));
    }

    $activityId = $conn->lastInsertId();
    $conn->commit();

    // Respuesta exitosa
    http_response_code(201);
    echo json_encode([
        'success' => true,
        'activity_id' => $activityId,
        'message' => 'Actividad registrada correctamente',
        'data' => [
            'user_id' => $data['user_id'],
            'distance' => $data['distancia_km'],
            'steps' => $data['pasos'],
            'calories' => $data['calorias_quemadas'],
            'duration' => $fin->diff($inicio)->format('%H:%I:%S')
        ]
    ]);

} catch (Exception $e) {
    if (isset($conn) && $conn->inTransaction()) {
        $conn->rollBack();
    }
    
    http_response_code(400);
    echo json_encode([
        'success' => false,
        'error' => $e->getMessage(),
        'request_data' => $data ?? null
    ]);
}