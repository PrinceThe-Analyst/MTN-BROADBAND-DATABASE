-- ============================================================
-- MTN Broadband Database  |  MySQL 8.x
-- 15 tables, 16 foreign key relationships
-- Run the whole script in MySQL Workbench (Query > Execute All)
-- ============================================================

-- creating a database
CREATE DATABASE mtn_broadband;

USE mtn_broadband;

-- creating tables in the database

-- creating customers table


CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone_number VARCHAR(20),
    customer_type VARCHAR(20) NOT NULL,
    registration_date DATE NOT NULL,
    account_status VARCHAR(20) DEFAULT 'Active'
);

-- creating customer addresses table


CREATE TABLE customer_addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_type VARCHAR(30) NOT NULL,
    street_address VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    postal_code VARCHAR(15),
    country VARCHAR(50) NOT NULL DEFAULT 'Nigeria',

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

-- creating broadband plan table


CREATE TABLE broadband_plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(100) NOT NULL,
    data_allowance_gb DECIMAL(10,2) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    validity_days INT NOT NULL,
    speed_mbps DECIMAL(10,2),
    plan_status VARCHAR(20) DEFAULT 'Available'
);
 
-- creating subscriptions table
 
CREATE TABLE subscriptions (
    subscription_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    plan_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    subscription_status VARCHAR(20) DEFAULT 'Active',
    auto_renewal BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    FOREIGN KEY (plan_id)
        REFERENCES broadband_plans(plan_id)
);

-- creating payments table


CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    subscription_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_method VARCHAR(30) NOT NULL,
    transaction_reference VARCHAR(100) UNIQUE,
    payment_status VARCHAR(20) DEFAULT 'Pending',

    FOREIGN KEY (subscription_id)
        REFERENCES subscriptions(subscription_id)
);

-- creating the devices table


CREATE TABLE devices (
    device_id INT AUTO_INCREMENT PRIMARY KEY,
    device_type VARCHAR(50) NOT NULL,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) UNIQUE NOT NULL,
    mac_address VARCHAR(50) UNIQUE,
    device_status VARCHAR(30) DEFAULT 'Available',
    purchase_date DATE
);

-- creating customer devices table


CREATE TABLE customer_devices (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    device_id INT NOT NULL,
    assignment_date DATE NOT NULL,
    return_date DATE,
    assignment_status VARCHAR(30) DEFAULT 'Assigned',

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    FOREIGN KEY (device_id)
        REFERENCES devices(device_id)
);

-- creating data_usage table


CREATE TABLE data_usage (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    subscription_id INT NOT NULL,
    usage_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    download_usage_gb DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    upload_usage_gb DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_usage_gb DECIMAL(10,2) NOT NULL DEFAULT 0.00,

    FOREIGN KEY (subscription_id)
        REFERENCES subscriptions(subscription_id)
);

-- creating network_towers table


CREATE TABLE network_towers (
    tower_id INT AUTO_INCREMENT PRIMARY KEY,
    tower_name VARCHAR(100) NOT NULL,
    tower_code VARCHAR(50) UNIQUE NOT NULL,
    location VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    tower_status VARCHAR(30) DEFAULT 'Active',
    installation_date DATE
);

-- creating coverage_areas table


CREATE TABLE coverage_areas (
    coverage_id INT AUTO_INCREMENT PRIMARY KEY,
    tower_id INT NOT NULL,
    area_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    coverage_type VARCHAR(30) NOT NULL,
    signal_strength VARCHAR(30),
    coverage_status VARCHAR(30) DEFAULT 'Available',

    FOREIGN KEY (tower_id)
        REFERENCES network_towers(tower_id)
);

-- creating network_outages table


CREATE TABLE network_outages (
    outage_id INT AUTO_INCREMENT PRIMARY KEY,
    tower_id INT NOT NULL,
    outage_type VARCHAR(50) NOT NULL,
    outage_description TEXT,
    start_time DATETIME NOT NULL,
    end_time DATETIME,
    outage_status VARCHAR(30) DEFAULT 'Investigating',
    severity_level VARCHAR(20) NOT NULL,

    FOREIGN KEY (tower_id)
        REFERENCES network_towers(tower_id)
);

-- creating support_tickets table


CREATE TABLE support_tickets (
    ticket_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    staff_id INT,
    issue_category VARCHAR(50) NOT NULL,
    issue_description TEXT,
    priority_level VARCHAR(20) DEFAULT 'Medium',
    ticket_status VARCHAR(30) DEFAULT 'Open',
    date_created TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_resolved TIMESTAMP,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- creating support_staff table


CREATE TABLE support_staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    department VARCHAR(50),
    job_role VARCHAR(50),
    employment_status VARCHAR(20) DEFAULT 'Active'
);


-- creating installation_records table

CREATE TABLE installation_records (
    installation_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_id INT NOT NULL,
    technician_id INT,
    device_id INT,
    installation_date DATE NOT NULL,
    completion_date DATE,
    installation_status VARCHAR(30) DEFAULT 'Pending',
    installation_fee DECIMAL(10,2) DEFAULT 0.00,
    installation_notes TEXT,
    
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),
    FOREIGN KEY (address_id)
        REFERENCES customer_addresses(address_id),
    FOREIGN KEY (device_id)
        REFERENCES devices(device_id)
);

-- creating service technicians table

CREATE TABLE service_technicians (
    technician_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    specialization VARCHAR(50),
    tower_id INT,
    hire_date DATE,
    employment_status VARCHAR(20) DEFAULT 'Active',
    FOREIGN KEY (tower_id)
        REFERENCES network_towers(tower_id)
);

ALTER TABLE installation_records
ADD FOREIGN KEY (technician_id)
REFERENCES service_technicians(technician_id);

-- linking support tickets to support staff
ALTER TABLE support_tickets
ADD FOREIGN KEY (staff_id)
REFERENCES support_staff(staff_id);

-- optional check: list every foreign key relationship (expects 16 rows)

SELECT
    table_name,
    column_name,
    referenced_table_name,
    referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'mtn_broadband'
  AND referenced_table_name IS NOT NULL
ORDER BY table_name;
