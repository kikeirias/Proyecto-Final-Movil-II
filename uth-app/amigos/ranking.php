<?php
require __DIR__ . '/../conexion.php';
// Establecer zona horaria
date_default_timezone_set('America/Tegucigalpa');
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

$user_id = $_GET['user_id'] ?? null;

if (!$user_id) {
    echo json_encode(['success' => false, 'error' => 'ID de usuario requerido']);
    exit();
}

$sql = "WITH user_total AS (
            -- Primero calculamos la distancia total del usuario actual
            SELECT COALESCE(SUM(distancia_km), 0) AS user_distancia
            FROM actividades 
            WHERE user_id = ?
        ),
        amigos_stats AS (
            SELECT 
                u.user_id,
                u.foto_perfil,
                u.pais,
                u.nombre,
                COALESCE(SUM(a.pasos), 0) AS total_pasos,
                COALESCE(SUM(a.distancia_km), 0) AS total_distancia_km,
                COALESCE(SUM(a.calorias_quemadas), 0) AS total_calorias_quemadas,
                COUNT(a.activity_id) AS total_actividades,
                MAX(a.fecha_hora_inicio) AS ultima_actividad
            FROM 
                usuarios u
            LEFT JOIN 
                actividades a ON u.user_id = a.user_id
            WHERE 
                u.user_id IN (
                    SELECT amigo_id FROM amigos WHERE user_id = ? AND amistad_activa = 1
                    UNION
                    SELECT user_id FROM amigos WHERE amigo_id = ? AND amistad_activa = 1
                    UNION
                    SELECT ? -- incluir al usuario actual en el ranking
                )
            GROUP BY 
                u.user_id, u.foto_perfil, u.pais, u.nombre
        )
        SELECT 
            ROW_NUMBER() OVER (ORDER BY total_distancia_km DESC) AS ranking,
            s.user_id,
            s.foto_perfil,
            s.pais,
            s.nombre,
            s.total_pasos,
            s.total_distancia_km,
            s.total_calorias_quemadas,
            s.total_actividades,
            s.ultima_actividad,
            CASE 
                WHEN s.total_distancia_km > 0 THEN (ut.user_distancia / s.total_distancia_km) * 100
                ELSE 0
            END AS porcentaje_comparacion
        FROM 
            amigos_stats s
        CROSS JOIN
            user_total ut
        ORDER BY 
            ranking";

try {
    $stmt = $conn->prepare($sql);
    $stmt->execute([$user_id, $user_id, $user_id, $user_id]);
    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // Construir URL base para las imágenes
    $base_url = 'http://' . $_SERVER['HTTP_HOST'] . dirname(dirname($_SERVER['SCRIPT_NAME'])) . '/';
    
    $ranking_amigos = array_map(function($amigo) use ($base_url, $user_id) {
        // Construir URL completa para la foto si no está vacía
        if (!empty($amigo['foto_perfil'])) {
            // Si ya es una URL completa, dejarla como está
            if (filter_var($amigo['foto_perfil'], FILTER_VALIDATE_URL)) {
                // No hacer nada, ya es URL completa
            } 
            // Si empieza con uploads, construir URL completa
            elseif (strpos($amigo['foto_perfil'], 'uploads/') === 0) {
                $amigo['foto_perfil'] = $base_url . $amigo['foto_perfil'];
            }
            // Si es base64, dejarlo como está
            elseif (strpos($amigo['foto_perfil'], 'data:image') === 0) {
                // No hacer nada, ya está en base64
            }
        }
        
        $amigo['ranking'] = (int)$amigo['ranking'];
        $amigo['total_pasos'] = (int)$amigo['total_pasos'];
        $amigo['total_distancia_km'] = (float)$amigo['total_distancia_km'];
        $amigo['total_calorias_quemadas'] = (float)$amigo['total_calorias_quemadas'];
        $amigo['total_actividades'] = (int)$amigo['total_actividades'];
        $amigo['porcentaje_comparacion'] = (float)$amigo['porcentaje_comparacion'];
        $amigo['es_usuario_actual'] = ($amigo['user_id'] == $user_id); // marcar si es el propio usuario

        return $amigo;
    }, $result);

    echo json_encode([
        'success' => true,
        'data' => $ranking_amigos,
        'count' => count($ranking_amigos),
        'image_base_url' => $base_url // Para debug
    ]);

} catch (PDOException $e) {
    echo json_encode([
        'success' => false,
        'error' => 'Error en la base de datos',
        'details' => $e->getMessage()
    ]);
}
?>
