<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include 'db.php';

$id = $_POST['id'] ?? '';
$eq_name = $_POST['eq_name'] ?? '';
$num = $_POST['num'] ?? 0;
$detail = $_POST['detail'] ?? '';

if (empty($id) || empty($eq_name)) {
    echo json_encode(["status" => "error", "message" => "ข้อมูลไม่ครบถ้วน"]);
    exit;
}

try {
    $sql = "UPDATE equipment SET eq_name = :eq_name, num = :num, detail = :detail WHERE id = :id";
    $stmt = $conn->prepare($sql);
    
    $stmt->bindParam(':id', $id, PDO::PARAM_INT);
    $stmt->bindParam(':eq_name', $eq_name);
    $stmt->bindParam(':num', $num);
    $stmt->bindParam(':detail', $detail);
    
    $stmt->execute();
    
    if ($stmt->rowCount() > 0) {
        echo json_encode(["status" => "success", "message" => "แก้ไขแล้ว"]);
    } else {
        echo json_encode(["status" => "error", "message" => "ไม่มีการเปลี่ยนแปลง"]);
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => "Error: " . $e->getMessage()]);
}
?>