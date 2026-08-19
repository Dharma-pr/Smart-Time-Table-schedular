<?php
// Enhanced Timetable API with better error handling and logging
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');
header('Access-Control-Allow-Headers: Content-Type');

// Enable error logging
ini_set('display_errors', 0);
ini_set('log_errors', 1);
error_reporting(E_ALL);

// Database configuration
$servername = "localhost";
$username = "root";
$password = ""; // Set your DB password
$dbname = "smart_timetable";

// Log function
function logMessage($message, $level = 'INFO') {
    $logFile = __DIR__ . '/api.log';
    $timestamp = date('Y-m-d H:i:s');
    $logEntry = "[$timestamp] [$level] $message" . PHP_EOL;
    file_put_contents($logFile, $logEntry, FILE_APPEND | LOCK_EX);
}

// Create connection with error handling
try {
    $conn = new mysqli($servername, $username, $password, $dbname);

    if ($conn->connect_error) {
        logMessage("Database connection failed: " . $conn->connect_error, 'ERROR');
        http_response_code(500);
        echo json_encode([
            "error" => "Database connection failed",
            "details" => "Could not connect to the timetable database",
            "timestamp" => date('Y-m-d H:i:s')
        ]);
        exit();
    }

    logMessage("Database connection established successfully");
} catch (Exception $e) {
    logMessage("Exception during database connection: " . $e->getMessage(), 'ERROR');
    http_response_code(500);
    echo json_encode([
        "error" => "Database connection failed",
        "details" => "An unexpected error occurred",
        "timestamp" => date('Y-m-d H:i:s')
    ]);
    exit();
}

// Validate parameters
$type = $_GET['type'] ?? '';
$id = $_GET['id'] ?? '';

logMessage("API Request - Type: $type, ID: $id");

if (!$type || !$id) {
    logMessage("Missing required parameters - Type: '$type', ID: '$id'", 'WARNING');
    http_response_code(400);
    echo json_encode([
        "error" => "Missing required parameters",
        "details" => "Both 'type' and 'id' parameters are required",
        "usage" => "GET /api/get_timetable.php?type=teacher&id=T001 or GET /api/get_timetable.php?type=student&id=S001",
        "timestamp" => date('Y-m-d H:i:s')
    ]);
    exit();
}

// Validate type parameter
if (!in_array($type, ['teacher', 'student'])) {
    logMessage("Invalid type parameter: '$type'", 'WARNING');
    http_response_code(400);
    echo json_encode([
        "error" => "Invalid type parameter",
        "details" => "Type must be either 'teacher' or 'student'",
        "received" => $type,
        "timestamp" => date('Y-m-d H:i:s')
    ]);
    exit();
}

try {
    if ($type === 'teacher') {
        $stmt = $conn->prepare("
            SELECT
                ts.day_of_week,
                ts.start_time,
                ts.end_time,
                c.course_name,
                c.course_code,
                r.room_name,
                cl.class_name,
                t.name as teacher_name,
                ts.class_id,
                ts.course_id,
                ts.teacher_id,
                ts.room_id
            FROM timetable_slots ts
            JOIN courses c ON ts.course_id = c.course_id
            JOIN rooms r ON ts.room_id = r.room_id
            JOIN classes cl ON ts.class_id = cl.class_id
            JOIN teachers t ON ts.teacher_id = t.teacher_id
            WHERE ts.teacher_id = ?
            ORDER BY FIELD(ts.day_of_week, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'), ts.start_time
        ");

        if (!$stmt) {
            throw new Exception("Failed to prepare teacher query: " . $conn->error);
        }

        $stmt->bind_param("s", $id);
        logMessage("Executing teacher timetable query for ID: $id");

    } elseif ($type === 'student') {
        // First get student's class_id
        $stmtClass = $conn->prepare("SELECT class_id, name FROM students WHERE student_id = ?");
        if (!$stmtClass) {
            throw new Exception("Failed to prepare student lookup query: " . $conn->error);
        }

        $stmtClass->bind_param("s", $id);
        $stmtClass->execute();
        $resultClass = $stmtClass->get_result();

        if ($resultClass->num_rows === 0) {
            logMessage("Student not found: $id", 'WARNING');
            http_response_code(404);
            echo json_encode([
                "error" => "Student not found",
                "details" => "No student found with ID: $id",
                "timestamp" => date('Y-m-d H:i:s')
            ]);
            $stmtClass->close();
            $conn->close();
            exit();
        }

        $rowClass = $resultClass->fetch_assoc();
        $class_id = $rowClass['class_id'];
        $student_name = $rowClass['name'];
        $stmtClass->close();

        logMessage("Found student: $student_name (ID: $id) in class: $class_id");

        $stmt = $conn->prepare("
            SELECT
                ts.day_of_week,
                ts.start_time,
                ts.end_time,
                c.course_name,
                c.course_code,
                r.room_name,
                t.name as teacher_name,
                cl.class_name,
                ts.class_id,
                ts.course_id,
                ts.teacher_id,
                ts.room_id
            FROM timetable_slots ts
            JOIN courses c ON ts.course_id = c.course_id
            JOIN rooms r ON ts.room_id = r.room_id
            JOIN teachers t ON ts.teacher_id = t.teacher_id
            JOIN classes cl ON ts.class_id = cl.class_id
            WHERE ts.class_id = ?
            ORDER BY FIELD(ts.day_of_week, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'), ts.start_time
        ");

        if (!$stmt) {
            throw new Exception("Failed to prepare student timetable query: " . $conn->error);
        }

        $stmt->bind_param("s", $class_id);
        logMessage("Executing student timetable query for class: $class_id");
    }

    // Execute the query
    if (!$stmt->execute()) {
        throw new Exception("Query execution failed: " . $stmt->error);
    }

    $result = $stmt->get_result();
    $timetable = [];

    if ($result->num_rows === 0) {
        logMessage("No timetable data found for $type: $id", 'INFO');
        echo json_encode([
            "message" => "No timetable data found",
            "details" => "No classes scheduled for the specified $type",
            "data" => [],
            "timestamp" => date('Y-m-d H:i:s')
        ]);
    } else {
        while ($row = $result->fetch_assoc()) {
            // Format time for better display
            $row['start_time'] = date('H:i', strtotime($row['start_time']));
            $row['end_time'] = date('H:i', strtotime($row['end_time']));
            $timetable[] = $row;
        }

        logMessage("Successfully retrieved " . count($timetable) . " timetable entries for $type: $id");

        echo json_encode([
            "success" => true,
            "data" => $timetable,
            "count" => count($timetable),
            "type" => $type,
            "id" => $id,
            "timestamp" => date('Y-m-d H:i:s')
        ]);
    }

    $stmt->close();

} catch (Exception $e) {
    logMessage("Exception in timetable retrieval: " . $e->getMessage(), 'ERROR');
    http_response_code(500);
    echo json_encode([
        "error" => "Internal server error",
        "details" => "An error occurred while retrieving timetable data",
        "timestamp" => date('Y-m-d H:i:s')
    ]);
} finally {
    if (isset($conn)) {
        $conn->close();
        logMessage("Database connection closed");
    }
}
?>
