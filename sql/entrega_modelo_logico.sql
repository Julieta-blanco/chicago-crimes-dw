
CREATE DATABASE IF NOT EXISTS chicago_crimes_dw;
USE chicago_crimes_dw;

DROP TABLE IF EXISTS fact_crimenes;
DROP TABLE IF EXISTS dim_ubicacion;
DROP TABLE IF EXISTS dim_tipo_delito;
DROP TABLE IF EXISTS dim_geografia;
DROP TABLE IF EXISTS dim_tiempo;



-- Dimensión: Tiempo
CREATE TABLE dim_tiempo (
    id_tiempo INT AUTO_INCREMENT PRIMARY KEY,
    fecha_hora DATETIME NOT NULL,
    fecha DATE NOT NULL,
    anio INT NOT NULL,
    trimestre INT NOT NULL,
    mes INT NOT NULL,
    nombre_mes VARCHAR(20) NOT NULL,
    dia INT NOT NULL,
    dia_semana_num INT NOT NULL,
    dia_semana VARCHAR(20) NOT NULL,
    hora INT NOT NULL
);

-- Dimensión: Geografía
CREATE TABLE dim_geografia (
    id_geografia INT AUTO_INCREMENT PRIMARY KEY,
    district INT,
    ward INT,
    community_area VARCHAR(50), 
    community_area_nombre VARCHAR(100)
);

-- Dimensión: Tipo de Delito
CREATE TABLE dim_tipo_delito (
    id_tipo_delito INT AUTO_INCREMENT PRIMARY KEY,
    primary_type VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    iucr VARCHAR(20),
    fbi_code VARCHAR(20),
    tipo_fbi VARCHAR(50) NOT NULL
);

-- Dimensión: Ubicación
CREATE TABLE dim_ubicacion (
    id_ubicacion INT AUTO_INCREMENT PRIMARY KEY,
    location_description VARCHAR(255) NOT NULL,
    categoria_ubicacion VARCHAR(100) NOT NULL
);


-- Tabla de Hechos: Crímenes
CREATE TABLE fact_crimenes (
    id_crimen INT AUTO_INCREMENT PRIMARY KEY,
    case_number VARCHAR(50) NOT NULL,    
    id_tiempo INT NOT NULL,
    id_geografia INT NOT NULL,
    id_tipo_delito INT NOT NULL,
    id_ubicacion INT NOT NULL,
    arrest TINYINT(1) NOT NULL,          
    domestic TINYINT(1) NOT NULL,        
    
   
    CONSTRAINT fk_fact_tiempo 
        FOREIGN KEY (id_tiempo) REFERENCES dim_tiempo(id_tiempo),
        
    CONSTRAINT fk_fact_geografia 
        FOREIGN KEY (id_geografia) REFERENCES dim_geografia(id_geografia),
        
    CONSTRAINT fk_fact_tipo_delito 
        FOREIGN KEY (id_tipo_delito) REFERENCES dim_tipo_delito(id_tipo_delito),
        
    CONSTRAINT fk_fact_ubicacion 
        FOREIGN KEY (id_ubicacion) REFERENCES dim_ubicacion(id_ubicacion)
);