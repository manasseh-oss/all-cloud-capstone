-- Capstone Project Sample SQL Dump
-- This is a sample dump file. Replace with your actual data.

CREATE DATABASE IF NOT EXISTS capstone_db;

USE capstone_db;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO
    users (name, email)
VALUES (
        'John Doe',
        'john@example.com'
    ),
    (
        'Jane Smith',
        'jane@example.com'
    ),
    (
        'Bob Johnson',
        'bob@example.com'
    ),
    (
        'Alice Brown',
        'alice@example.com'
    ),
    (
        'Charlie Wilson',
        'charlie@example.com'
    );

-- Add more tables and data as needed for your application