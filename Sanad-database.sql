-- 1. CATEGORIES
CREATE TABLE Categories (
    category_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL
);
-- 2. SERVICES
CREATE TABLE Services (
    service_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    category_id INTEGER NOT NULL,
    description TEXT,

    CONSTRAINT fk_service_category
        FOREIGN KEY (category_id)
        REFERENCES Categories(category_id)
);
-- 3. PROVIDERS
CREATE TABLE Providers (
    provider_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE,
    specialization VARCHAR(100),
    experience INTEGER CHECK (experience >= 0),
    description TEXT,
    address TEXT
);
-- 4. PROVIDER_SERVICES
CREATE TABLE Provider_Services (
    provider_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,

    PRIMARY KEY (provider_id, service_id),

    FOREIGN KEY (provider_id)
        REFERENCES Providers(provider_id),

    FOREIGN KEY (service_id)
        REFERENCES Services(service_id)
);
-- 5. WILAYAS
CREATE TABLE Wilayas (
    wilaya_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    wilaya_name VARCHAR(100) UNIQUE NOT NULL
);
-- 6. COMMUNES
CREATE TABLE Communes (
    commune_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    commune_name VARCHAR(100) NOT NULL,
    wilaya_id INTEGER NOT NULL,

    FOREIGN KEY (wilaya_id)
        REFERENCES Wilayas(wilaya_id),

    UNIQUE (commune_name, wilaya_id)
);
-- 7. PATIENTS
CREATE TABLE Patients (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    age INTEGER CHECK (age > 0),
    gender VARCHAR(20),
    phone VARCHAR(20) NOT NULL,
    medical_notes TEXT
);
-- 8. BOOKINGS
CREATE TABLE Bookings (
    booking_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    patient_id INTEGER NOT NULL,
    provider_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    commune_id INTEGER NOT NULL,

    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,

    status VARCHAR(30) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending', 'Approved', 'Rejected', 'Cancelled', 'Completed')),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (patient_id)
        REFERENCES Patients(patient_id),

    FOREIGN KEY (provider_id)
        REFERENCES Providers(provider_id),

    FOREIGN KEY (service_id)
        REFERENCES Services(service_id),

    FOREIGN KEY (commune_id)
        REFERENCES Communes(commune_id)
);


-- Insert Categories

INSERT INTO Categories (category_name)
VALUES
('Medical Care'),
('Daily Care');


-- Insert Services

INSERT INTO Services
(service_name, category_id, description)
VALUES
('Doctor Home Visit', 1,
 'A doctor visits the elderly patient at home.'),

('Nursing Care', 1,
 'Professional nursing assistance at home.'),

('Physical Therapy', 1,
 'Physical therapy sessions at home.'),

('Companionship', 2,
 'A companion provides support and company.'),

('Meal Preparation', 2,
 'Preparation of healthy meals.');

ALTER TABLE Providers
ADD COLUMN commune_id INTEGER;

ALTER TABLE Providers
ADD CONSTRAINT fk_provider_commune
FOREIGN KEY (commune_id)
REFERENCES Communes(commune_id);

INSERT INTO Providers
(full_name, phone, specialization, experience, description, commune_id)
VALUES
(
    'Sarah Amrani',
    '0550123456',
    'Home-care Companion',
    7,
    'Experienced companion providing daily support for elderly people.',
    (SELECT commune_id FROM Communes
     WHERE commune_name = 'El Khroub' LIMIT 1)
),
(
    'Leila Hamidi',
    '0660123456',
    'Home-care Companion',
    5,
    'Professional companion providing elderly care at home.',
    (SELECT commune_id FROM Communes
     WHERE commune_name = 'Constantine' LIMIT 1)
),
(
    'Amine Karim',
    '0770123456',
    'Meal Preparation',
    6,
    'Experienced in preparing healthy meals for elderly people.',
    (SELECT commune_id FROM Communes
     WHERE commune_name = 'Hydra' LIMIT 1)
);

SELECT
    p.provider_id,
    p.full_name,
    p.specialization,
    c.commune_name
FROM Providers p
JOIN Communes c
ON p.commune_id = c.commune_id;

INSERT INTO Services
(service_name, category_id, description)

SELECT 'Doctor Home Visit', category_id,
       'Medical consultation at the elderly patient home.'
FROM Categories WHERE category_name = 'Medical Care'

UNION ALL

SELECT 'Nursing Care', category_id,
       'Professional nursing services at home.'
FROM Categories WHERE category_name = 'Medical Care'

UNION ALL

SELECT 'Physical Therapy', category_id,
       'Physical rehabilitation sessions at home.'
FROM Categories WHERE category_name = 'Medical Care'

UNION ALL

SELECT 'Companionship', category_id,
       'Companionship and emotional support for elderly people.'
FROM Categories WHERE category_name = 'Daily Care'

UNION ALL

SELECT 'Meal Preparation', category_id,
       'Preparation of healthy meals for elderly people.'
FROM Categories WHERE category_name = 'Daily Care';

SELECT 'Providers' AS table_name, COUNT(*) AS total
FROM Providers

UNION ALL

SELECT 'Services', COUNT(*)
FROM Services

UNION ALL

SELECT 'Provider_Services', COUNT(*)
FROM Provider_Services;