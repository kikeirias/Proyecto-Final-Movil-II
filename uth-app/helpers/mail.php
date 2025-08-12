<?php
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

require_once __DIR__ . '/../PHPMailer/src/PHPMailer.php';
require_once __DIR__ . '/../PHPMailer/src/SMTP.php';
require_once __DIR__ . '/../PHPMailer/src/Exception.php';

function enviarEmail($destino, $asunto, $mensaje) {
    $mail = new PHPMailer(true);
    
    try {
        // Configuración SMTP
        $mail->isSMTP();
        $mail->Host = 'smtp.gmail.com';
        $mail->SMTPAuth = true;
        $mail->Username = 'amilcaririas@gmail.com';
        $mail->Password = 'bdgn lree xqzd embw';
        $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
        $mail->Port = 587;

        // Remitente y destinatario
        $mail->setFrom('amilcaririas@gmail.com', 'UTH Running App');
        $mail->addAddress($destino);

        // Contenido HTML
        $mail->isHTML(true);
        $mail->Subject = $asunto;
        $mail->Body = "
        <html>
        <body>
            <h2>UTH Running App</h2>
            <p>$mensaje</p>
            <footer>© " . date('Y') . " UTH Running App</footer>
        </body>
        </html>";

        return $mail->send(); // Retorna true o false (sin mensajes)

    } catch (Exception $e) {
        error_log("Error PHPMailer: " . $e->getMessage()); // Registra el error sin mostrarlo
        return false;
    }
}