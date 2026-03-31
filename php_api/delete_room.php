<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include 'db.php';

if (isset($_POST['id'])) {
    $id = $_POST['id'];

    try {
        // ใช้ PDO prepared statement เพื่อป้องกัน SQL Injection
        $sql = "DELETE FROM equipment WHERE id = :id";
        $stmt = $conn->prepare($sql);
        $stmt->bindParam(':id', $id, PDO::PARAM_INT);
        $stmt->execute();
        
        if ($stmt->rowCount() > 0) {
            echo json_encode(["status" => "success", "message" => "ลบข้อมูลสำเร็จ"]);
        } else {
            echo json_encode(["status" => "error", "message" => "ไม่พบข้อมูลที่ต้องการลบ"]);
        }
    } catch (PDOException $e) {
        echo json_encode(["status" => "error", "message" => "เกิดข้อผิดพลาด: " . $e->getMessage()]);
    }
} else {
    echo json_encode(["status" => "error", "message" => "ไม่มีการส่ง ID มา"]);
}
?>