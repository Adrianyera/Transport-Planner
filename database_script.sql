-- ==========================================
-- SISTEMA PLANIFICADOR DE TAREAS DE TRANSPORTISTAS
-- Base de Datos MySQL con MyDAC
-- ==========================================

-- ---------------------------------------------------
-- TABLA: usuarios (Admin, Responsables, Choferes, Oficina)
-- ---------------------------------------------------
CREATE TABLE usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    telefono VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('ADMIN', 'RESPONSABLE_ZONA', 'CHOFER', 'OFICINA') NOT NULL,
    zona_id INT,
    activo BOOLEAN DEFAULT TRUE,
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_baja TIMESTAMP NULL,
    ultimo_acceso TIMESTAMP NULL,
    intentos_fallidos INT DEFAULT 0,
    bloqueado_hasta TIMESTAMP NULL,
    configuracion_json JSON,
    foto_url VARCHAR(500),
    documento_identidad VARCHAR(50),
    licencia_conducir VARCHAR(50),
    fecha_caducidad_licencia DATE NULL,
    permisos_especiales JSON,
    notas TEXT,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_by INT,
    updated_by INT,
    -- FOREIGN KEY (zona_id) REFERENCES zonas(id),
    FOREIGN KEY (created_by) REFERENCES usuarios(id),
    FOREIGN KEY (updated_by) REFERENCES usuarios(id),
    INDEX idx_email (email),
    INDEX idx_rol_activo (rol, activo),
    INDEX idx_zona (zona_id)
);

-- ---------------------------------------------------
-- TABLA: zonas
-- ---------------------------------------------------
CREATE TABLE zonas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    color_hex VARCHAR(7),
    responsable_id INT,
    activa BOOLEAN DEFAULT TRUE,
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    poligono_geo JSON,
    horario_trabajo JSON,
    capacidad_maxima_servicios INT DEFAULT 10,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (responsable_id) REFERENCES usuarios(id),
    INDEX idx_codigo (codigo),
    INDEX idx_activa (activa)
);

-- ---------------------------------------------------
-- TABLA: clientes
-- ---------------------------------------------------
CREATE TABLE clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    nombre_comercial VARCHAR(100) NOT NULL,
    razon_social VARCHAR(200),
    nif_cif VARCHAR(20),
    tipo_cliente ENUM('EMPRESA', 'PARTICULAR') DEFAULT 'EMPRESA',
    direccion_fiscal TEXT,
    direccion_facturacion TEXT,
    telefono VARCHAR(20),
    email_facturacion VARCHAR(255),
    email_contacto VARCHAR(255),
    persona_contacto VARCHAR(100),
    activo BOOLEAN DEFAULT TRUE,
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    credito_maximo DECIMAL(12,2),
    forma_pago VARCHAR(50),
    dias_pago INT DEFAULT 30,
    notas TEXT,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_codigo (codigo),
    INDEX idx_nif_cif (nif_cif),
    INDEX idx_activo (activo)
);

-- ---------------------------------------------------
-- TABLA: servicios (Tareas/Viajes principales)
-- ---------------------------------------------------
CREATE TABLE servicios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(30) UNIQUE NOT NULL,
    tipo_servicio ENUM('TRANSPORTE', 'RECOGIDA', 'ENTREGA', 'COMBINADO') NOT NULL,
    cliente_id INT NOT NULL,
    zona_id INT,
    fecha_servicio DATE NOT NULL,
    hora_inicio TIME,
    hora_fin TIME,
    hora_tope TIME,
    estado ENUM('PENDIENTE', 'ASIGNADO', 'EN_CURSO', 'COMPLETADO', 'ANULADO', 'POSPUESTO', 'EN_PROBLEMA') DEFAULT 'PENDIENTE',
    prioridad ENUM('BAJA', 'MEDIA', 'ALTA', 'URGENTE') DEFAULT 'MEDIA',
    chofer_asignado_id INT,
    responsable_asignacion_id INT,
    fecha_asignacion TIMESTAMP NULL,
    notas_asignacion TEXT,
    direccion_origen TEXT,
    direccion_destino TEXT,
    contacto_origen VARCHAR(100),
    contacto_destino VARCHAR(100),
    telefono_origen VARCHAR(20),
    telefono_destino VARCHAR(20),
    email_origen VARCHAR(255),
    email_destino VARCHAR(255),
    mercancia_tipo VARCHAR(100),
    mercancia_peso DECIMAL(10,2),
    mercancia_volumen DECIMAL(10,2),
    mercancia_refrigerada BOOLEAN DEFAULT FALSE,
    temperatura_minima DECIMAL(5,2),
    temperatura_maxima DECIMAL(5,2),
    requiere_hielo_seco BOOLEAN DEFAULT FALSE,
    cantidad_hielo_seco DECIMAL(8,2),
    requiere_embalaje_especial BOOLEAN DEFAULT FALSE,
    tipo_embalaje VARCHAR(50),
    valor_mercancia DECIMAL(12,2),
    seguro_activo BOOLEAN DEFAULT FALSE,
    numero_albaran VARCHAR(50),
    codigo_barras_albaran VARCHAR(100),
    numero_tracking VARCHAR(50),
    aerolinea VARCHAR(50),
    numero_vuelo VARCHAR(20),
    fecha_vuelo DATETIME,
    terminal_aeropuerto VARCHAR(10),
    es_entrega_final BOOLEAN DEFAULT TRUE,
    almacen_intermedio_id INT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    creado_por INT,
    actualizado_por INT,
    version INTEGER DEFAULT 1,
    datos_adicionales JSON,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    FOREIGN KEY (zona_id) REFERENCES zonas(id),
    FOREIGN KEY (chofer_asignado_id) REFERENCES usuarios(id),
    FOREIGN KEY (responsable_asignacion_id) REFERENCES usuarios(id),
    -- FOREIGN KEY (almacen_intermedio_id) REFERENCES almacenes(id),
    FOREIGN KEY (creado_por) REFERENCES usuarios(id),
    FOREIGN KEY (actualizado_por) REFERENCES usuarios(id),
    INDEX idx_codigo (codigo),
    INDEX idx_estado (estado),
    INDEX idx_fecha (fecha_servicio),
    INDEX idx_chofer_estado (chofer_asignado_id, estado),
    INDEX idx_zona_fecha (zona_id, fecha_servicio),
    INDEX idx_cliente (cliente_id),
    INDEX idx_prioridad (prioridad),
    INDEX idx_estado_fecha (estado, fecha_servicio)
);

-- ---------------------------------------------------
-- TABLA: servicios_adicionales
-- ---------------------------------------------------
CREATE TABLE servicios_adicionales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio_id INT NOT NULL,
    tipo_servicio_adicional ENUM('HIELO_SECO', 'REEMBALAJE', 'CAMBIO_GELES', 'DOCUMENTACION', 'ITV', 'MANTENIMIENTO', 'INSPECCION', 'OTRO') NOT NULL,
    descripcion TEXT NOT NULL,
    chofer_asignado_id INT,
    fecha_programada DATE,
    hora_programada TIME,
    duracion_estimada_minutos INT,
    estado ENUM('PENDIENTE', 'ASIGNADO', 'EN_CURSO', 'COMPLETADO', 'ANULADO') DEFAULT 'PENDIENTE',
    prioridad ENUM('BAJA', 'MEDIA', 'ALTA', 'URGENTE') DEFAULT 'MEDIA',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_completado TIMESTAMP NULL,
    notas TEXT,
    documento_url VARCHAR(500),
    foto_url VARCHAR(500),
    ubicacion_lat DECIMAL(10, 8),
    ubicacion_lng DECIMAL(11, 8),
    coste DECIMAL(10,2),
    facturable BOOLEAN DEFAULT FALSE,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (chofer_asignado_id) REFERENCES usuarios(id),
    INDEX idx_servicio (servicio_id),
    INDEX idx_tipo (tipo_servicio_adicional),
    INDEX idx_estado (estado),
    INDEX idx_fecha (fecha_programada),
    INDEX idx_chofer (chofer_asignado_id)
);

-- ---------------------------------------------------
-- TABLA: almacenes
-- ---------------------------------------------------
CREATE TABLE almacenes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    tipo ENUM('PROPIO', 'TERCEROS', 'AEROPUERTO', 'PUERTO') NOT NULL,
    direccion TEXT,
    ciudad VARCHAR(100),
    provincia VARCHAR(100),
    codigo_postal VARCHAR(10),
    pais VARCHAR(50) DEFAULT 'España',
    contacto VARCHAR(100),
    telefono VARCHAR(20),
    email VARCHAR(255),
    capacidad_maxima DECIMAL(10,2),
    temperatura_controlada BOOLEAN DEFAULT FALSE,
    zona_id INT,
    activo BOOLEAN DEFAULT TRUE,
    fecha_alta TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notas TEXT,
    ubicacion_lat DECIMAL(10, 8),
    ubicacion_lng DECIMAL(11, 8),
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (zona_id) REFERENCES zonas(id),
    INDEX idx_codigo (codigo),
    INDEX idx_tipo (tipo),
    INDEX idx_activo (activo),
    INDEX idx_zona (zona_id)
);

-- ---------------------------------------------------
-- TABLA: ubicaciones_mercancias
-- ---------------------------------------------------
CREATE TABLE ubicaciones_mercancias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio_id INT NOT NULL,
    almacen_id INT NOT NULL,
    ubicacion_exacta VARCHAR(100),
    fecha_entrada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_salida TIMESTAMP NULL,
    estado ENUM('ALMACENADA', 'EN_TRANSITO', 'ENTREGADA', 'RECUPERADA') DEFAULT 'ALMACENADA',
    chofer_entrada_id INT,
    chofer_salida_id INT,
    notas TEXT,
    documento_entrada_url VARCHAR(500),
    documento_salida_url VARCHAR(500),
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (almacen_id) REFERENCES almacenes(id),
    FOREIGN KEY (chofer_entrada_id) REFERENCES usuarios(id),
    FOREIGN KEY (chofer_salida_id) REFERENCES usuarios(id),
    INDEX idx_servicio (servicio_id),
    INDEX idx_almacen (almacen_id),
    INDEX idx_estado (estado),
    INDEX idx_fecha_entrada (fecha_entrada)
);

-- ---------------------------------------------------
-- TABLA: eventos_trazabilidad
-- ---------------------------------------------------
CREATE TABLE eventos_trazabilidad (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio_id INT NOT NULL,
    tipo_evento ENUM('ASIGNACION', 'INICIO', 'RECOGIDA', 'TRANSPORTE', 'ENTREGA', 'PROBLEMA', 'ANULACION', 'POSPUESTO', 'COMPLETADO', 'CAMBIO_ESTADO', 'SERVICIO_ADICIONAL') NOT NULL,
    estado_anterior VARCHAR(30),
    estado_nuevo VARCHAR(30) NOT NULL,
    timestamp_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    timestamp_procesado TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    usuario_id INT,
    latitud DECIMAL(10, 8),
    longitud DECIMAL(11, 8),
    precision_gps DECIMAL(5, 2),
    datos_adicionales JSON,
    version_evento INTEGER DEFAULT 1,
    fuente_evento ENUM('APP_MOVIL', 'WEB', 'API_EXTERNA', 'MANUAL', 'SISTEMA') DEFAULT 'SISTEMA',
    checksum VARCHAR(64),
    notas TEXT,
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    INDEX idx_servicio_timestamp (servicio_id, timestamp_evento DESC),
    INDEX idx_timestamp (timestamp_evento DESC),
    INDEX idx_tipo_evento (tipo_evento),
    INDEX idx_usuario (usuario_id)
);

-- ---------------------------------------------------
-- TABLA: estados_actuales (Materialized View para performance)
-- ---------------------------------------------------
CREATE TABLE estados_actuales (
    servicio_id INT PRIMARY KEY,
    estado_actual VARCHAR(30) NOT NULL,
    ultimo_evento_id INT NOT NULL,
    ultima_actualizacion TIMESTAMP NOT NULL,
    ubicacion_actual_lat DECIMAL(10, 8),
    ubicacion_actual_lng DECIMAL(11, 8),
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (ultimo_evento_id) REFERENCES eventos_trazabilidad(id),
    INDEX idx_estado (estado_actual),
    INDEX idx_actualizacion (ultima_actualizacion)
);

-- ---------------------------------------------------
-- TABLA: asignaciones_servicios
-- ---------------------------------------------------
CREATE TABLE asignaciones_servicios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio_id INT NOT NULL,
    chofer_id INT NOT NULL,
    responsable_id INT NOT NULL,
    fecha_asignacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_estimada_inicio TIMESTAMP,
    fecha_estimada_fin TIMESTAMP,
    notas TEXT,
    estado_asignacion ENUM('ASIGNADO', 'EN_CURSO', 'COMPLETADO', 'REASIGNADO', 'ANULADO') DEFAULT 'ASIGNADO',
    fecha_reasignacion TIMESTAMP NULL,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_servicio_activo (servicio_id),
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (chofer_id) REFERENCES usuarios(id),
    FOREIGN KEY (responsable_id) REFERENCES usuarios(id),
    INDEX idx_chofer_fecha (chofer_id, fecha_asignacion),
    INDEX idx_responsable (responsable_id),
    INDEX idx_estado (estado_asignacion)
);

-- ---------------------------------------------------
-- TABLA: control_embalajes_geles
-- ---------------------------------------------------
CREATE TABLE control_embalajes_geles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio_id INT NOT NULL,
    tipo_accion ENUM('CAMBIO_EMbalaje', 'CAMBIO_GELES', 'REPOSICION_GELES', 'REEMBALAJE_COMPLETO') NOT NULL,
    fecha_accion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    chofer_id INT,
    temperatura_antes DECIMAL(5,2),
    temperatura_despues DECIMAL(5,2),
    cantidad_geles_anterior INT,
    cantidad_geles_nueva INT,
    tipo_embalaje_anterior VARCHAR(50),
    tipo_embalaje_nuevo VARCHAR(50),
    fecha_caducidad_nueva DATETIME,
    foto_antes_url VARCHAR(500),
    foto_despues_url VARCHAR(500),
    documento_acreditativo_url VARCHAR(500),
    notas TEXT,
    coste DECIMAL(10,2),
    facturable BOOLEAN DEFAULT FALSE,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (chofer_id) REFERENCES usuarios(id),
    INDEX idx_servicio (servicio_id),
    INDEX idx_fecha (fecha_accion),
    INDEX idx_tipo (tipo_accion)
);

-- ---------------------------------------------------
-- TABLA: documentos_adjuntos
-- ---------------------------------------------------
CREATE TABLE documentos_adjuntos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    servicio_id INT,
    servicio_adicional_id INT,
    tipo_documento ENUM('ALBARAN', 'FACTURA', 'FOTO', 'VIDEO', 'DOCUMENTO', 'FIRMA', 'OTRO') NOT NULL,
    nombre_archivo VARCHAR(255) NOT NULL,
    archivo_url VARCHAR(500) NOT NULL,
    archivo_size INT,
    archivo_mime_type VARCHAR(100),
    descripcion TEXT,
    fecha_subida TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    subido_por INT,
    version INTEGER DEFAULT 1,
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    FOREIGN KEY (servicio_adicional_id) REFERENCES servicios_adicionales(id),
    FOREIGN KEY (subido_por) REFERENCES usuarios(id),
    INDEX idx_servicio (servicio_id),
    INDEX idx_tipo (tipo_documento),
    INDEX idx_fecha (fecha_subida)
);

-- ---------------------------------------------------
-- TABLA: notificaciones
-- ---------------------------------------------------
CREATE TABLE notificaciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    tipo_notificacion ENUM('ASIGNACION', 'RECORDATORIO', 'PROBLEMA', 'ESTADO', 'URGENTE', 'SISTEMA') NOT NULL,
    titulo VARCHAR(200) NOT NULL,
    mensaje TEXT NOT NULL,
    servicio_id INT,
    leida BOOLEAN DEFAULT FALSE,
    fecha_envio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_lectura TIMESTAMP NULL,
    canal ENUM('EMAIL', 'PUSH', 'SMS', 'WEB', 'TODOS') DEFAULT 'WEB',
    prioridad ENUM('BAJA', 'MEDIA', 'ALTA', 'URGENTE') DEFAULT 'MEDIA',
    datos_adicionales JSON,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    FOREIGN KEY (servicio_id) REFERENCES servicios(id),
    INDEX idx_usuario (usuario_id),
    INDEX idx_leida (leida),
    INDEX idx_fecha (fecha_envio),
    INDEX idx_servicio (servicio_id)
);

-- ---------------------------------------------------
-- TABLA: configuracion_sistema
-- ---------------------------------------------------
CREATE TABLE configuracion_sistema (
    id INT AUTO_INCREMENT PRIMARY KEY,
    clave VARCHAR(100) UNIQUE NOT NULL,
    valor TEXT,
    tipo_dato ENUM('STRING', 'NUMBER', 'BOOLEAN', 'JSON', 'DATE') DEFAULT 'STRING',
    descripcion TEXT,
    categoria VARCHAR(50),
    editable BOOLEAN DEFAULT TRUE,
    visible BOOLEAN DEFAULT TRUE,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by INT,
    FOREIGN KEY (updated_by) REFERENCES usuarios(id),
    INDEX idx_clave (clave),
    INDEX idx_categoria (categoria)
);

-- ---------------------------------------------------
-- TABLA: diccionarios
-- ---------------------------------------------------
CREATE TABLE diccionarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(50) NOT NULL,
    idioma VARCHAR(10) NOT NULL,
    texto VARCHAR(500) NOT NULL,
    categoria VARCHAR(50),
    descripcion TEXT,
    activo BOOLEAN DEFAULT TRUE,
    version INTEGER DEFAULT 1,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_codigo_idioma (codigo, idioma),
    INDEX idx_codigo (codigo),
    INDEX idx_idioma (idioma),
    INDEX idx_categoria (categoria)
);

-- ---------------------------------------------------
-- TABLA: logs_auditoria
-- ---------------------------------------------------
CREATE TABLE logs_auditoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT,
    tabla_afectada VARCHAR(100) NOT NULL,
    id_registro INT NOT NULL,
    tipo_operacion ENUM('INSERT', 'UPDATE', 'DELETE', 'SELECT') NOT NULL,
    datos_anteriores JSON,
    datos_nuevos JSON,
    fecha_operacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    user_agent TEXT,
    session_id VARCHAR(255),
    notas TEXT,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    INDEX idx_usuario (usuario_id),
    INDEX idx_tabla (tabla_afectada),
    INDEX idx_fecha (fecha_operacion),
    INDEX idx_operacion (tipo_operacion)
);

-- ---------------------------------------------------
-- TABLA: sesiones_web
-- ---------------------------------------------------
CREATE TABLE sesiones_web (
    id VARCHAR(255) PRIMARY KEY,
    usuario_id INT NOT NULL,
    user_agent TEXT,
    ip_address VARCHAR(45),
    fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_ultima_accion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dispositivo VARCHAR(50),
    navegador VARCHAR(50),
    token_refresh VARCHAR(512),
    token_access VARCHAR(512),
    estado ENUM('ACTIVA', 'EXPIRADA', 'INVALIDADA', 'BLOQUEADA') DEFAULT 'ACTIVA',
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id),
    INDEX idx_usuario_estado (usuario_id, estado),
    INDEX idx_token_refresh (token_refresh),
    INDEX idx_fecha_ultima_accion (fecha_ultima_accion)
);

-- ---------------------------------------------------
-- INSERTS DE DATOS INICIALES
-- ---------------------------------------------------

-- Zonas
INSERT INTO zonas (codigo, nombre, descripcion, color_hex) VALUES
('ZONA_NORTE', 'Zona Norte', 'Zona norte de España', '#4A90E2'),
('ZONA_SUR', 'Zona Sur', 'Zona sur de España', '#F5A623'),
('ZONA_ESTE', 'Zona Este', 'Zona este de España', '#7ED321'),
('ZONA_OESTE', 'Zona Oeste', 'Zona oeste de España', '#BD10E0');

-- Usuarios administrativos (password: Admin123!)
INSERT INTO usuarios (codigo, nombre, apellidos, email, password_hash, rol, activo) VALUES
('ADMIN001', 'Administrador', 'Sistema', 'admin@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'ADMIN', TRUE),
('RESP001', 'Carlos', 'Gómez', 'carlos.gomez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'RESPONSABLE_ZONA', TRUE),
('RESP002', 'María', 'López', 'maria.lopez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'RESPONSABLE_ZONA', TRUE);

-- Choferes (password: Chofer123!)
INSERT INTO usuarios (codigo, nombre, apellidos, email, password_hash, rol, zona_id, activo) VALUES
('CHOF001', 'Juan', 'Pérez', 'juan.perez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'CHOFER', 1, TRUE),
('CHOF002', 'Pedro', 'Sánchez', 'pedro.sanchez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'CHOFER', 1, TRUE),
('CHOF003', 'Antonio', 'Martínez', 'antonio.martinez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'CHOFER', 2, TRUE),
('CHOF004', 'Luis', 'García', 'luis.garcia@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'CHOFER', 2, TRUE);

-- Usuarios de oficina (password: Oficina123!)
INSERT INTO usuarios (codigo, nombre, apellidos, email, password_hash, rol, activo) VALUES
('OFIC001', 'Ana', 'Rodríguez', 'ana.rodriguez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'OFICINA', TRUE),
('OFIC002', 'Laura', 'Fernández', 'laura.fernandez@transporte.com', '$2y$10$KkYxiWWk3QJ3lX4pH8pOeO1Qz5e8N6v3G3Y4P5O7Q8R9S0T1U2V3W4X5Y6Z', 'OFICINA', TRUE);

-- Clientes
INSERT INTO clientes (codigo, nombre_comercial, razon_social, nif_cif, telefono, email_contacto, persona_contacto) VALUES
('CLI001', 'Farmacias Plaza', 'Farmacias Plaza S.L.', 'B12345678', '912345678', 'contacto@farmaciasplaza.com', 'José Ramón'),
('CLI002', 'Laboratorios Beta', 'Laboratorios Beta S.A.', 'A87654321', '916543210', 'pedidos@laboratoriosbeta.com', 'Carmen'),
('CLI003', 'Distribuciones Gamma', 'Distribuciones Gamma S.L.', 'B11111111', '915555555', 'info@distribucionesgamma.com', 'Manuel');

-- Almacenes
INSERT INTO almacenes (codigo, nombre, tipo, direccion, ciudad, provincia, contacto, telefono, zona_id) VALUES
('ALM001', 'Almacén Central Madrid', 'PROPIO', 'Calle Mayor 123', 'Madrid', 'Madrid', 'Fernando', '912223344', 1),
('ALM002', 'Almacén Barcelona', 'PROPIO', 'Avenida Diagonal 456', 'Barcelona', 'Barcelona', 'Marta', '933334455', 3),
('ALM003', 'Terminal Aeropuerto MAD', 'AEROPUERTO', 'Terminal 4', 'Madrid', 'Madrid', 'Airport Staff', '912345678', 1);

-- Configuración del sistema
INSERT INTO configuracion_sistema (clave, valor, tipo_dato, descripcion, categoria) VALUES
('MAX_SERVICIOS_POR_CHOFER', '10', 'NUMBER', 'Máximo número de servicios por chofer por día', 'LÍMITES'),
('TIEMPO_MAX_ENTRE_ACTUALIZACIONES', '30', 'NUMBER', 'Tiempo máximo en minutos entre actualizaciones de estado', 'SEGURIDAD'),
('REQUIERE_GPS_PARA_SERVICIOS', 'true', 'BOOLEAN', 'Requiere GPS activo para servicios con trazabilidad', 'SEGURIDAD'),
('DIAS_MANTENER_HISTORIAL', '1825', 'NUMBER', 'Días que se mantienen los registros de historial (5 años)', 'AUDITORÍA'),
('CARGA_PAGINA_DEFAULT', '50', 'NUMBER', 'Número de registros por página por defecto', 'UI'),
('IDIOMA_DEFAULT', 'es', 'STRING', 'Idioma por defecto del sistema', 'INTERNACIONALIZACIÓN'),
('ZONA_HORARIA', 'Europe/Madrid', 'STRING', 'Zona horaria del sistema', 'SISTEMA'),
('FORMATO_FECHA', 'DD/MM/YYYY', 'STRING', 'Formato de fecha por defecto', 'INTERNACIONALIZACIÓN'),
('FORMATO_HORA', 'HH:mm', 'STRING', 'Formato de hora por defecto', 'INTERNACIONALIZACIÓN'),
('MENSAJES_PUSH_ACTIVOS', 'true', 'BOOLEAN', 'Sistema de notificaciones push activo', 'NOTIFICACIONES'),
('EMAIL_NOTIFICACIONES', 'sistema@transporte.com', 'STRING', 'Email remitente de notificaciones', 'CORREO'),
('TEMA_DEFAULT', 'claro', 'STRING', 'Tema visual por defecto (claro/oscuro)', 'UI'),
('COLORES_PRINCIPALES', '{"primario": "#5B9BD5", "secundario": "#70AD47", "advertencia": "#FFC000", "error": "#C5504B", "info": "#264478"}', 'JSON', 'Colores principales del tema', 'UI'),
('LOGO_EMPRESA_URL', '/assets/logo.png', 'STRING', 'URL del logo de la empresa', 'UI'),
('NOMBRE_EMPRESA', 'Transportes Logísticos S.A.', 'STRING', 'Nombre comercial de la empresa', 'EMPRESA'),
('CIF_EMPRESA', 'A12345678', 'STRING', 'CIF de la empresa', 'EMPRESA'),
('TELEFONO_EMPRESA', '912345678', 'STRING', 'Teléfono de contacto de la empresa', 'EMPRESA'),
('DIRECCION_EMPRESA', 'Calle Transporte 123, Madrid', 'STRING', 'Dirección fiscal de la empresa', 'EMPRESA');

-- Diccionarios (Multiidioma - Español, Catalán, Inglés)
INSERT INTO diccionarios (codigo, idioma, texto, categoria, descripcion) VALUES
-- Títulos principales
('TITULO_SISTEMA', 'es', 'Planificador de Tareas de Transporte', 'TÍTULO', 'Título principal del sistema'),
('TITULO_SISTEMA', 'ca', 'Planificador de Tasques de Transport', 'TÍTULO', 'Títol principal del sistema'),
('TITULO_SISTEMA', 'en', 'Transport Task Planner', 'TÍTULO', 'Main system title'),

-- Menú principal
('MENU_DASHBOARD', 'es', 'Panel de Control', 'MENÚ', 'Dashboard del sistema'),
('MENU_DASHBOARD', 'ca', 'Panell de Control', 'MENÚ', 'Dashboard del sistema'),
('MENU_DASHBOARD', 'en', 'Dashboard', 'MENÚ', 'System dashboard'),

('MENU_SERVICIOS', 'es', 'Servicios', 'MENÚ', 'Gestión de servicios'),
('MENU_SERVICIOS', 'ca', 'Serveis', 'MENÚ', 'Gestió de serveis'),
('MENU_SERVICIOS', 'en', 'Services', 'MENÚ', 'Service management'),

('MENU_CHOFERES', 'es', 'Choferes', 'MENÚ', 'Gestión de choferes'),
('MENU_CHOFERES', 'ca', 'Xofers', 'MENÚ', 'Gestió de xofers'),
('MENU_CHOFERES', 'en', 'Drivers', 'MENÚ', 'Driver management'),

('MENU_CONFIGURACION', 'es', 'Configuración', 'MENÚ', 'Configuración del sistema'),
('MENU_CONFIGURACION', 'ca', 'Configuració', 'MENÚ', 'Configuració del sistema'),
('MENU_CONFIGURACION', 'en', 'Configuration', 'MENÚ', 'System configuration'),

-- Estados
('ESTADO_PENDIENTE', 'es', 'Pendiente', 'ESTADO', 'Estado pendiente'),
('ESTADO_PENDIENTE', 'ca', 'Pendent', 'ESTADO', 'Estat pendent'),
('ESTADO_PENDIENTE', 'en', 'Pending', 'ESTADO', 'Pending state'),

('ESTADO_EN_CURSO', 'es', 'En Curso', 'ESTADO', 'Estado en curso'),
('ESTADO_EN_CURSO', 'ca', 'En Curs', 'ESTADO', 'Estat en curs'),
('ESTADO_EN_CURSO', 'en', 'In Progress', 'ESTADO', 'In progress state'),

('ESTADO_COMPLETADO', 'es', 'Completado', 'ESTADO', 'Estado completado'),
('ESTADO_COMPLETADO', 'ca', 'Completat', 'ESTADO', 'Estat completat'),
('ESTADO_COMPLETADO', 'en', 'Completed', 'ESTADO', 'Completed state'),

-- Botones
('BTN_NUEVO', 'es', 'Nuevo', 'BOTÓN', 'Botón nuevo'),
('BTN_NUEVO', 'ca', 'Nou', 'BOTÓN', 'Botó nou'),
('BTN_NUEVO', 'en', 'New', 'BOTÓN', 'New button'),

('BTN_EDITAR', 'es', 'Editar', 'BOTÓN', 'Botón editar'),
('BTN_EDITAR', 'ca', 'Editar', 'BOTÓN', 'Botó editar'),
('BTN_EDITAR', 'en', 'Edit', 'BOTÓN', 'Edit button'),

('BTN_ELIMINAR', 'es', 'Eliminar', 'BOTÓN', 'Botón eliminar'),
('BTN_ELIMINAR', 'ca', 'Eliminar', 'BOTÓN', 'Botó eliminar'),
('BTN_ELIMINAR', 'en', 'Delete', 'BOTÓN', 'Delete button'),

('BTN_GUARDAR', 'es', 'Guardar', 'BOTÓN', 'Botón guardar'),
('BTN_GUARDAR', 'ca', 'Guardar', 'BOTÓN', 'Botó guardar'),
('BTN_GUARDAR', 'en', 'Save', 'BOTÓN', 'Save button'),

('BTN_CANCELAR', 'es', 'Cancelar', 'BOTÓN', 'Botón cancelar'),
('BTN_CANCELAR', 'ca', 'Cancel·lar', 'BOTÓN', 'Botó cancel·lar'),
('BTN_CANCELAR', 'en', 'Cancel', 'BOTÓN', 'Cancel button'),

-- Mensajes
('MSJ_CONFIRMACION_GUARDAR', 'es', '¿Desea guardar los cambios?', 'MENSAJE', 'Mensaje confirmación guardar'),
('MSJ_CONFIRMACION_GUARDAR', 'ca', 'Voleu guardar els canvis?', 'MENSAJE', 'Missatge confirmació guardar'),
('MSJ_CONFIRMACION_GUARDAR', 'en', 'Do you want to save changes?', 'MENSAJE', 'Save confirmation message'),

('MSJ_OPERACION_EXITOSA', 'es', 'Operación realizada correctamente', 'MENSAJE', 'Mensaje operación exitosa'),
('MSJ_OPERACION_EXITOSA', 'ca', 'Operació realitzada correctament', 'MENSAJE', 'Missatge operació exitosa'),
('MSJ_OPERACION_EXITOSA', 'en', 'Operation completed successfully', 'MENSAJE', 'Successful operation message'),

-- Validaciones
('VAL_CAMPO_REQUERIDO', 'es', 'Este campo es requerido', 'VALIDACIÓN', 'Validación campo requerido'),
('VAL_CAMPO_REQUERIDO', 'ca', 'Aquest camp és obligatori', 'VALIDACIÓN', 'Validació camp obligatori'),
('VAL_CAMPO_REQUERIDO', 'en', 'This field is required', 'VALIDACIÓN', 'Required field validation');

-- ---------------------------------------------------
-- PROCEDIMIENTOS ALMACENADOS
-- ---------------------------------------------------

DELIMITER //

-- Procedimiento para obtener servicios por estado y zona
CREATE PROCEDURE GetServiciosPorEstadoZona(
    IN p_estado VARCHAR(20),
    IN p_zona_id INT
)
BEGIN
    SELECT s.*, 
           c.nombre_comercial as cliente_nombre,
           u.nombre as chofer_nombre,
           u.apellidos as chofer_apellidos,
           z.nombre as zona_nombre
    FROM servicios s
    LEFT JOIN clientes c ON s.cliente_id = c.id
    LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id
    LEFT JOIN zonas z ON s.zona_id = z.id
    WHERE s.estado = p_estado
    AND (p_zona_id IS NULL OR s.zona_id = p_zona_id)
    ORDER BY s.fecha_servicio DESC, s.prioridad DESC;
END //

-- Procedimiento para asignar servicio a chofer
CREATE PROCEDURE AsignarServicioAChofer(
    IN p_servicio_id INT,
    IN p_chofer_id INT,
    IN p_responsable_id INT,
    IN p_notas TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Actualizar el servicio
    UPDATE servicios 
    SET chofer_asignado_id = p_chofer_id,
        responsable_asignacion_id = p_responsable_id,
        fecha_asignacion = NOW(),
        estado = 'ASIGNADO',
        actualizado_por = p_responsable_id,
        version = version + 1
    WHERE id = p_servicio_id;
    
    -- Crear asignación
    INSERT INTO asignaciones_servicios 
    (servicio_id, chofer_id, responsable_id, notas, fecha_asignacion)
    VALUES (p_servicio_id, p_chofer_id, p_responsable_id, p_notas, NOW());
    
    -- Registrar evento de trazabilidad
    INSERT INTO eventos_trazabilidad 
    (servicio_id, tipo_evento, estado_anterior, estado_nuevo, usuario_id, notas)
    VALUES (p_servicio_id, 'ASIGNACION', 'PENDIENTE', 'ASIGNADO', p_responsable_id, p_notas);
    
    -- Actualizar estado actual
    INSERT INTO estados_actuales (servicio_id, estado_actual, ultimo_evento_id, ultima_actualizacion)
    VALUES (p_servicio_id, 'ASIGNADO', LAST_INSERT_ID(), NOW())
    ON DUPLICATE KEY UPDATE
    estado_actual = 'ASIGNADO',
    ultimo_evento_id = LAST_INSERT_ID(),
    ultima_actualizacion = NOW();
    
    COMMIT;
END //

-- Procedimiento para cambiar estado de servicio
CREATE PROCEDURE CambiarEstadoServicio(
    IN p_servicio_id INT,
    IN p_nuevo_estado VARCHAR(20),
    IN p_usuario_id INT,
    IN p_notas TEXT,
    IN p_latitud DECIMAL(10,8),
    IN p_longitud DECIMAL(11,8)
)
BEGIN
    DECLARE v_estado_anterior VARCHAR(20);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Obtener estado anterior
    SELECT estado INTO v_estado_anterior 
    FROM servicios 
    WHERE id = p_servicio_id;
    
    -- Actualizar servicio
    UPDATE servicios 
    SET estado = p_nuevo_estado,
        actualizado_por = p_usuario_id,
        version = version + 1,
        fecha_actualizacion = NOW()
    WHERE id = p_servicio_id;
    
    -- Registrar evento
    INSERT INTO eventos_trazabilidad 
    (servicio_id, tipo_evento, estado_anterior, estado_nuevo, usuario_id, latitud, longitud, notas)
    VALUES (p_servicio_id, 'CAMBIO_ESTADO', v_estado_anterior, p_nuevo_estado, p_usuario_id, p_latitud, p_longitud, p_notas);
    
    -- Actualizar estado actual
    INSERT INTO estados_actuales (servicio_id, estado_actual, ultimo_evento_id, ultima_actualizacion)
    VALUES (p_servicio_id, p_nuevo_estado, LAST_INSERT_ID(), NOW())
    ON DUPLICATE KEY UPDATE
    estado_actual = p_nuevo_estado,
    ultimo_evento_id = LAST_INSERT_ID(),
    ultima_actualizacion = NOW();
    
    COMMIT;
END //

-- Procedimiento para obtener dashboard data
CREATE PROCEDURE GetDashboardData(
    IN p_usuario_id INT,
    IN p_rol VARCHAR(50),
    IN p_zona_id INT
)
BEGIN
    -- Servicios por estado
    SELECT estado, COUNT(*) as total
    FROM servicios 
    WHERE (p_rol = 'ADMIN' OR zona_id = p_zona_id)
    AND fecha_servicio = CURDATE()
    GROUP BY estado;
    
    -- Servicios por chofer (si es responsable o admin)
    IF p_rol IN ('ADMIN', 'RESPONSABLE_ZONA') THEN
        SELECT u.nombre, u.apellidos, COUNT(s.id) as total_servicios
        FROM usuarios u
        LEFT JOIN servicios s ON u.id = s.chofer_asignado_id AND s.estado IN ('ASIGNADO', 'EN_CURSO') AND s.fecha_servicio = CURDATE()
        WHERE u.rol = 'CHOFER' AND u.activo = TRUE
        AND (p_rol = 'ADMIN' OR u.zona_id = p_zona_id)
        GROUP BY u.id, u.nombre, u.apellidos;
    END IF;
    
    -- Servicios urgentes de hoy
    SELECT COUNT(*) as urgentes_hoy
    FROM servicios 
    WHERE prioridad = 'URGENTE' 
    AND fecha_servicio = CURDATE()
    AND estado IN ('PENDIENTE', 'ASIGNADO')
    AND (p_rol = 'ADMIN' OR zona_id = p_zona_id);
END //

DELIMITER ;

-- ---------------------------------------------------
-- TRIGGERS PARA AUDITORÍA
-- ---------------------------------------------------

DELIMITER //

-- Trigger para auditoría de servicios
CREATE TRIGGER trg_servicios_auditoria
AFTER INSERT OR UPDATE OR DELETE ON servicios
FOR EACH ROW
BEGIN
    DECLARE v_tipo_operacion VARCHAR(10);
    DECLARE v_datos_anteriores JSON;
    DECLARE v_datos_nuevos JSON;
    
    IF NEW.id IS NULL THEN
        SET v_tipo_operacion = 'DELETE';
        SET v_datos_anteriores = JSON_OBJECT(
            'id', OLD.id,
            'codigo', OLD.codigo,
            'estado', OLD.estado,
            'chofer_asignado_id', OLD.chofer_asignado_id
        );
    ELSEIF OLD.id IS NULL THEN
        SET v_tipo_operacion = 'INSERT';
        SET v_datos_nuevos = JSON_OBJECT(
            'id', NEW.id,
            'codigo', NEW.codigo,
            'estado', NEW.estado,
            'chofer_asignado_id', NEW.chofer_asignado_id
        );
    ELSE
        SET v_tipo_operacion = 'UPDATE';
        SET v_datos_anteriores = JSON_OBJECT(
            'id', OLD.id,
            'codigo', OLD.codigo,
            'estado', OLD.estado,
            'chofer_asignado_id', OLD.chofer_asignado_id
        );
        SET v_datos_nuevos = JSON_OBJECT(
            'id', NEW.id,
            'codigo', NEW.codigo,
            'estado', NEW.estado,
            'chofer_asignado_id', NEW.chofer_asignado_id
        );
    END IF;
    
    INSERT INTO logs_auditoria (
        usuario_id, tabla_afectada, id_registro, tipo_operacion, 
        datos_anteriores, datos_nuevos, fecha_operacion
    ) VALUES (
        COALESCE(NEW.actualizado_por, NEW.creado_por, OLD.actualizado_por, OLD.creado_por),
        'servicios',
        COALESCE(NEW.id, OLD.id),
        v_tipo_operacion,
        v_datos_anteriores,
        v_datos_nuevos,
        NOW()
    );
END //

-- Trigger para actualizar versiones
CREATE TRIGGER trg_servicios_version
BEFORE UPDATE ON servicios
FOR EACH ROW
BEGIN
    SET NEW.version = OLD.version + 1;
    SET NEW.fecha_actualizacion = NOW();
END //

DELIMITER ;

-- ---------------------------------------------------
-- ÍNDICES ADICIONALES PARA PERFORMANCE
-- ---------------------------------------------------

CREATE INDEX idx_servicios_completo ON servicios(fecha_servicio, estado, prioridad, zona_id);
CREATE INDEX idx_eventos_completo ON eventos_trazabilidad(servicio_id, tipo_evento, timestamp_evento);
CREATE INDEX idx_asignaciones_completo ON asignaciones_servicios(chofer_id, estado_asignacion, fecha_asignacion);