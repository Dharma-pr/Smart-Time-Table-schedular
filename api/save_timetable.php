<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

$servername = "localhost";
$username = "root";
$password = ""; // Set your DB password
$dbname = "smart_timetable";

// Create connection
$conn = new mysqli($servername, $username, $password, $dbname);
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed"]);
    exit();
}

// Get POST data
$data = json_decode(file_get_contents('php://input'), true);
if (!$data || !isset($data['timetable'])) {
    http_response_code(400);
    echo json_encode(["error" => "Invalid input data"]);
    exit();
}

$timetable = $data['timetable'];

// Clear existing timetable_slots before inserting new data
$conn->query("DELETE FROM timetable_slots");

// Prepare insert statement
$stmt = $conn->prepare("INSERT INTO timetable_slots (class_id, course_id, teacher_id, room_id, day_of_week, start_time, end_time) VALUES (?, ?, ?, ?, ?, ?, ?)");
if (!$stmt) {
    http_response_code(500);
    echo json_encode(["error" => "Failed to prepare statement"]);
    exit();
}

foreach ($timetable as $slot) {
    // Validate required fields
    if (!isset($slot['ClassID'], $slot['CourseID'], $slot['TeacherID'], $slot['RoomID'], $slot['Day'], $slot['StartTime'], $slot['EndTime'])) {
        continue; // skip invalid slot
    }
    $class_id = $slot['ClassID'];
    $course_id = $slot['CourseID'];
    $teacher_id = $slot['TeacherID'];
    $room_id = $slot['RoomID'];
    $day_of_week = $slot['Day'];
    $start_time = $slot['StartTime'];
    $end_time = $slot['EndTime'];

    $stmt->bind_param("sssssss", $class_id, $course_id, $teacher_id, $room_id, $day_of_week, $start_time, $end_time);
    $stmt->execute();
}
$stmt->close();
$conn->close();
echo json_encode(["success" => true, "message" => "Timetable saved successfully"]);
?>
