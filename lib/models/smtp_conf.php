<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json");

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

require 'vendor/autoload.php';

$data = json_decode(file_get_contents("php://input"), true);

if (!$data) {
echo json_encode(['success' => false, 'message' => 'No data received']);
exit;
}

// Load SMTP config
$smtp_config = include 'smtp_config.php';

$mail = new PHPMailer(true);
try {
$mail->isSMTP();
$mail->Host = $smtp_config['host'];
$mail->SMTPAuth = true;
$mail->Username = $smtp_config['username'];
$mail->Password = $smtp_config['password'];
$mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
$mail->Port = $smtp_config['port'];

$mail->setFrom($smtp_config['from_email'], $smtp_config['from_name']);
$mail->addAddress($smtp_config['to_email']);

$mail->isHTML(true);
$mail->Subject = "Customer Support - " . $data['subject'];
$mail->Body = "
<strong>Name:</strong> {$data['name']}<br>
<strong>Email:</strong> {$data['email']}<br>
<strong>Phone:</strong> {$data['phone']}<br>
<strong>Category:</strong> {$data['category']}<br>
<strong>Message:</strong><br>{$data['message']}
";

$mail->send();
echo json_encode(['success' => true]);
} catch (Exception $e) {
echo json_encode(['success' => false, 'message' => $mail->ErrorInfo]);
}
