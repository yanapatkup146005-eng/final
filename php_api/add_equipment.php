<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// ใช้ไฟล์ condb.php ที่คุณมีอยู่แล้วเพื่อความง่ายและเป็นมาตรฐานเดียวกัน
include 'db.php'; 

try {
    // รับค่าจาก $_POST
    $room_name = $_POST['eq_name'] ?? '';
    $capacity  = $_POST['num'] ?? 0;
    $location  = $_POST['detail'] ?? '';
    $image_name = "";

    // จัดการรูปภาพ
    if (isset($_FILES['image']) && $_FILES['image']['error'] == 0) {
        $target_dir = "images/";
        if (!file_exists($target_dir)) {
            mkdir($target_dir, 0777, true);
        }
        
        $extension = pathinfo($_FILES["image"]["name"], PATHINFO_EXTENSION);
        $image_name = time() . "_" . uniqid() . "." . $extension;
        $target_file = $target_dir . $image_name;

        move_uploaded_file($_FILES["image"]["tmp_name"], $target_file);
    }

    // ใช้ PDO ตามใน condb.php ของคุณ
    $sql = "INSERT INTO equipment (eq_name, num, detail, image) VALUES (?, ?, ?, ?)";
    $stmt = $conn->prepare($sql);
    $stmt->execute([$room_name, $capacity, $location, $image_name]);

    echo json_encode(["status" => "success"]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>