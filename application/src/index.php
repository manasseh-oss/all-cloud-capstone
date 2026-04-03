<?php
// Capstone PHP Application
// Connects to MySQL database and displays data

// Retrieve database credentials from AWS Secrets Manager
require 'vendor/autoload.php'; // Assuming AWS SDK is installed

use Aws\SecretsManager\SecretsManagerClient;
use Aws\Exception\AwsException;

$client = new SecretsManagerClient([
    'version' => 'latest',
    'region' => getenv('AWS_REGION') ?: 'us-east-1',
]);

$secretName = 'capstone-db-credentials';

try {
    $result = $client->getSecretValue([
        'SecretId' => $secretName,
    ]);
} catch (AwsException $e) {
    echo "Error retrieving secret: " . $e->getAwsErrorMessage();
    exit;
}

$secret = json_decode($result['SecretString'], true);
$dbUser = $secret['username'];
$dbPass = $secret['password'];

// Database connection details (from environment or config)
$dbHost = getenv('DB_HOST') ?: 'localhost';
$dbPort = getenv('DB_PORT') ?: '3306';
$dbName = getenv('DB_NAME') ?: 'capstone_db';

// Connect to MySQL
$conn = new mysqli($dbHost, $dbUser, $dbPass, $dbName, $dbPort);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Query to fetch data (assuming a 'users' table)
$sql = "SELECT id, name, email FROM users LIMIT 10";
$result = $conn->query($sql);

?>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Capstone PHP Application</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
        }

        table {
            border-collapse: collapse;
            width: 100%;
        }

        th,
        td {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: left;
        }

        th {
            background-color: #f2f2f2;
        }
    </style>
</head>

<body>
    <h1>Capstone Project - PHP Application</h1>
    <p>This application demonstrates connectivity to a MySQL database in a highly available AWS environment.</p>

    <?php if ($result->num_rows > 0): ?>
        <h2>Users Data</h2>
        <table>
            <tr>
                <th>ID</th>
                <th>Name</th>
                <th>Email</th>
            </tr>
            <?php while ($row = $result->fetch_assoc()): ?>
                <tr>
                    <td><?php echo htmlspecialchars($row['id']); ?></td>
                    <td><?php echo htmlspecialchars($row['name']); ?></td>
                    <td><?php echo htmlspecialchars($row['email']); ?></td>
                </tr>
            <?php endwhile; ?>
        </table>
    <?php else: ?>
        <p>No data found. Please ensure the database has been populated with the SQL dump.</p>
    <?php endif; ?>

    <p>Application is running on: <?php echo gethostname(); ?></p>
</body>

</html>

<?php
$conn->close();
?>