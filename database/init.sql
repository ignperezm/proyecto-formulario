-- Crear base de datos
CREATE DATABASE FormulariosDB;
GO

USE FormulariosDB;
GO

-- Tabla de campos del formulario
CREATE TABLE FormFields (
    id INT IDENTITY(1,1) PRIMARY KEY,
    fieldId VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    label VARCHAR(200) NOT NULL,
    type VARCHAR(50) NOT NULL,
    required BIT DEFAULT 0,
    placeholder VARCHAR(200),
    defaultValue VARCHAR(500),
    [order] INT DEFAULT 0
);

-- Tabla de opciones (para selects y radios)
CREATE TABLE FieldOptions (
    id INT IDENTITY(1,1) PRIMARY KEY,
    fieldId VARCHAR(50) NOT NULL,
    optionValue VARCHAR(100) NOT NULL,
    optionLabel VARCHAR(200) NOT NULL,
    [order] INT DEFAULT 0,
    FOREIGN KEY (fieldId) REFERENCES FormFields(fieldId)
);

-- formulario de contratación
INSERT INTO FormFields (fieldId, name, label, type, required, placeholder, [order]) VALUES
('nombre', 'nombreCompleto', 'Nombre completo', 'text', 1, 'Ej: Juan Pérez González', 1),
('rut', 'rut', 'RUT', 'text', 1, '12.345.678-9', 2),
('direccion', 'direccion', 'Dirección', 'text', 1, 'Calle Falsa 123', 3),
('comuna', 'comuna', 'Comuna', 'select', 1, NULL, 4),
('email', 'email', 'Correo electrónico', 'email', 1, 'ejemplo@correo.com', 5),
('telefono', 'telefono', 'Teléfono de contacto', 'tel', 1, '+56 9 1234 5678', 6),
('tipoServicio', 'tipoServicio', 'Tipo de servicio', 'radio', 1, NULL, 7),
('comentarios', 'comentarios', 'Comentarios adicionales', 'textarea', 0, 'Algo que quieras agregar...', 8),
('terminos', 'aceptaTerminos', 'Acepto los términos y condiciones', 'checkbox', 1, NULL, 9);

-- opciones para Comuna
INSERT INTO FieldOptions (fieldId, optionValue, optionLabel, [order]) VALUES
('comuna', 'santiago', 'Santiago', 1),
('comuna', 'providencia', 'Providencia', 2),
('comuna', 'las-condes', 'Las Condes', 3),
('comuna', 'nunoa', 'Ñuñoa', 4),
('comuna', 'vitacura', 'Vitacura', 5);

-- opciones tipo de servicio
INSERT INTO FieldOptions (fieldId, optionValue, optionLabel, [order]) VALUES
('tipoServicio', 'fibra-500', 'Internet Fibra 500 Mbps', 1),
('tipoServicio', 'fibra-1000', 'Internet Fibra 1 Gbps', 2),
('tipoServicio', 'fibra-1500', 'Internet Fibra 1.5 Gbps', 3);