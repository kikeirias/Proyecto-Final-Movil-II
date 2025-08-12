<?php
require __DIR__ . '/../conexion.php';
require __DIR__ . '/../helpers/mail.php';

header('Content-Type: application/json');

// Cambiado para aceptar GET
$data = $_GET;

if (empty($data['email'])) {
    echo json_encode([
        'success' => false,
        'message' => 'Email es requerido'
    ]);
    exit();
}

$email = $data['email'];

// Cambiado para verificar solo la existencia del email
$sql_check = "SELECT 1 FROM usuarios WHERE email = ?";
$stmt_check = $conn->prepare($sql_check);
$stmt_check->execute([$email]);

if ($stmt_check->rowCount() == 0) {
    echo json_encode([
        'success' => false,
        'message' => 'Email no registrado'
    ]);
    exit();
}

$nueva_password = bin2hex(random_bytes(4));
$password_hash = password_hash($nueva_password, PASSWORD_BCRYPT);

$sql = "UPDATE usuarios SET password_hash = ? WHERE email = ?";
$stmt = $conn->prepare($sql);
$stmt->execute([$password_hash, $email]);

if ($stmt->rowCount() > 0) {
    $asunto = "Recuperación de contraseña Gimnasio Forcé";
    $mensaje = "Tu nueva contraseña  es: $nueva_password\n\nPor seguridad, conservala en un lugar seguro.";

    if (enviarEmail($email, $asunto, $mensaje)) {
        echo json_encode([
            'success' => true,
            'message' => 'Se ha enviado una nueva contraseña a tu correo'
        ]);
    } else {
        echo json_encode([
            'success' => false,
            'message' => 'Error al enviar el correo'
        ]);
    }
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Error al actualizar la contraseña'
    ]);
}
?>
