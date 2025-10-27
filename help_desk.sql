-- ======================================
-- Base de Datos: help_desk 
-- ======================================

DROP DATABASE IF EXISTS help_desk;
CREATE DATABASE help_desk
    WITH OWNER = postgres
         ENCODING = 'UTF8'
         LC_COLLATE = 'es-PE'
         LC_CTYPE   = 'es-PE'
         TABLESPACE = pg_default
         CONNECTION LIMIT = -1;

\c help_desk;

CREATE SCHEMA IF NOT EXISTS helpdesk;
SET search_path TO helpdesk;

CREATE TABLE rol (
    id SERIAL PRIMARY KEY,
    nombre TEXT UNIQUE NOT NULL
);

CREATE TABLE usuario (
    id SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    correo TEXT UNIQUE NOT NULL,
    contrasena TEXT NOT NULL,
    rol_id INT NOT NULL REFERENCES rol(id) ON UPDATE CASCADE ON DELETE RESTRICT,
    activo INT NOT NULL DEFAULT 1,
    creado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE local (
    id SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL
);

CREATE TABLE producto (
    id SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    categoria TEXT NOT NULL DEFAULT 'Electrónicos'
);

CREATE TABLE percance (
    id SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL
);

CREATE TABLE valoracion (
    id SERIAL PRIMARY KEY,
    puntaje INT NOT NULL CHECK (puntaje BETWEEN 1 AND 5),
    descripcion TEXT
);

CREATE TABLE ticket (
    id SERIAL PRIMARY KEY,
    docente_id INT REFERENCES usuario(id) ON UPDATE CASCADE ON DELETE SET NULL,
    soporte_id INT REFERENCES usuario(id) ON UPDATE CASCADE ON DELETE SET NULL,
    producto_id INT REFERENCES producto(id) ON UPDATE CASCADE ON DELETE SET NULL,
    percance_id INT REFERENCES percance(id) ON UPDATE CASCADE ON DELETE SET NULL,
    local_id INT REFERENCES local(id) ON UPDATE CASCADE ON DELETE SET NULL,
    valoracion_id INT REFERENCES valoracion(id) ON UPDATE CASCADE ON DELETE SET NULL,
    titulo TEXT NOT NULL,
    descripcion TEXT,
    estado TEXT NOT NULL DEFAULT 'pendiente',
    creado_en TIMESTAMPTZ NOT NULL DEFAULT now(),
    atendido_en TIMESTAMPTZ,  
    resuelto_en TIMESTAMPTZ    
);

CREATE TABLE comentario_ticket (
    id SERIAL PRIMARY KEY,
    ticket_id INT REFERENCES ticket(id) ON UPDATE CASCADE ON DELETE CASCADE,
    usuario_id INT REFERENCES usuario(id) ON UPDATE CASCADE ON DELETE SET NULL,
    comentario TEXT NOT NULL,
    creado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO rol (nombre) VALUES ('admin'), ('jefatura'), ('soporte'), ('docente');

INSERT INTO local (nombre) VALUES ('Inicial'), ('Primaria'), ('Secundaria'), ('Administración');

INSERT INTO producto (nombre) VALUES 
 ('Impresora'),
 ('Proyector'),
 ('Pizarra Electrónica'),
 ('Computadora de Salón'),
 ('Computadora de Sala de Profesores'),
 ('MacBook de Estudiante');

INSERT INTO percance (nombre) VALUES 
 ('Mala conexión'),
 ('Falla de equipo'),
 ('No enciende'),
 ('Configuración incorrecta'),
 ('Requiere mantenimiento');

INSERT INTO valoracion (puntaje, descripcion) VALUES
 (1, 'Muy malo'),
 (2, 'Malo'),
 (3, 'Regular'),
 (4, 'Bueno'),
 (5, 'Muy bueno');

INSERT INTO usuario (nombre, correo, contrasena, rol_id, activo) 
VALUES 
 ('Administrador', 'admin@elcarmen.edu.pe', 'utp123', 1, 1),
 ('Jefatura TI', 'jefatura@elcarmen.edu.pe', 'utp123', 2, 1),
 ('Juan Gomez', 'juan.gomez@elcarmen.edu.pe', 'utp123', 3, 1),
 ('Marquitos', 'marquitos@elcarmen.edu.pe', 'utp123', 3, 1),
 ('Ana Torres', 'ana.torres@elcarmen.edu.pe', 'utp123', 4, 1),
 ('Luis Paredes', 'luis.paredes@elcarmen.edu.pe', 'utp123', 4, 1);

INSERT INTO ticket (titulo, descripcion, docente_id, soporte_id, producto_id, percance_id, local_id, estado, creado_en)
VALUES
 ('Proyector no enciende', 'Intenté varias veces y no responde.', 5, 3, 2, 2, 1, 'en_progreso', now() - interval '2 hours'),
 ('Computadora lenta', 'Tarda en iniciar sesión.', 6, 4, 4, 3, 3, 'pendiente', now() - interval '1 hour');

INSERT INTO comentario_ticket (ticket_id, usuario_id, comentario)
VALUES
 (1, 3, 'Se revisó el cable de energía y se reemplazó.'),
 (1, 5, 'Confirmo que ya funciona correctamente.'),
 (2, 4, 'Se realizará limpieza del sistema operativo.');

UPDATE ticket SET valoracion_id = 5 WHERE id = 1;

-- Función y trigger para fijar timestamps automáticos cuando cambia el estado
CREATE OR REPLACE FUNCTION helpdesk.fn_ticket_set_timestamps()
RETURNS trigger AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        -- Si se marca como "en_progreso" y antes no lo estaba, fijar atendido_en si no existe
        IF NEW.estado = 'en_progreso' AND (OLD.estado IS DISTINCT FROM 'en_progreso') THEN
            IF NEW.atendido_en IS NULL THEN
                NEW.atendido_en := now();
            END IF;
        END IF;

        -- Si se marca como "resuelto" y antes no lo estaba, fijar resuelto_en si no existe
        IF NEW.estado = 'resuelto' AND (OLD.estado IS DISTINCT FROM 'resuelto') THEN
            IF NEW.resuelto_en IS NULL THEN
                NEW.resuelto_en := now();
            END IF;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ticket_set_timestamps
BEFORE UPDATE ON ticket
FOR EACH ROW
EXECUTE FUNCTION helpdesk.fn_ticket_set_timestamps();

-- Ejemplo: marcar el ticket 1 como resuelto (esto llenará resuelto_en automáticamente)
UPDATE ticket SET estado = 'resuelto' WHERE id = 1;

-- SELECT id, titulo, estado, creado_en, atendido_en, resuelto_en FROM ticket ORDER BY id;
