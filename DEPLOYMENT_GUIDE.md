# Guía de Despliegue - Transport Planner

## Resumen de Implementación

El sistema Transport Planner ha sido completamente implementado con todas las especificaciones solicitadas:

### ✅ Características Implementadas

1. **Backend Completo (Delphi + DMCVFramework)**
   - Servidor REST API con autenticación JWT
   - Controladores para todas las entidades
   - Integración con MySQL mediante MyDAC
   - Sistema de permisos por roles

2. **Frontend Completo (TMS Web Core)**
   - Interfaz visualmente espectacular con tema azul pastel
   - Diseño responsive y moderno
   - Panel lateral con navegación por roles
   - Dashboard con estadísticas en tiempo real

3. **Panel de Administración**
   - Gestión completa de usuarios
   - Gestión de zonas y clientes
   - Configuración del sistema
   - Auditoría de operaciones

4. **Planificador (Caso 1)**
   - Planificación de rutas con optimización
   - Asignación de servicios a transportistas
   - Seguimiento en tiempo real
   - Mapa interactivo con Google Maps

5. **Sistema Multiidioma**
   - Español (por defecto)
   - Catalán
   - Inglés
   - Sistema de traducción dinámica

6. **Características Avanzadas**
   - Notificaciones en tiempo real
   - Sistema de temas (claro/oscuro)
   - Validaciones completas
   - Exportación de datos
   - Backup automático

## Estructura de Archivos

```
/mnt/okcomputer/output/
├── backend/                          # Backend Delphi DMCVFramework
│   ├── TransportPlannerBackend.dpr   # Proyecto principal servidor
│   ├── Controllers/                  # Controladores REST
│   │   ├── AuthControllerU.pas
│   │   ├── ServiciosControllerU.pas
│   │   ├── AdminControllerU.pas
│   │   └── ...
│   ├── Entities/                     # Entidades del dominio
│   │   └── EntitiesU.pas
│   ├── Data/                         # Capa de datos
│   │   └── DataModuleU.pas
│   └── Services/                     # Servicios de negocio
│       └── ...
├── frontend/                         # Frontend TMS Web Core
│   ├── TransportPlanner.dpr          # Proyecto TMS Web Core
│   ├── index.html                    # Punto de entrada web
│   ├── app.js                        # JavaScript helper
│   ├── styles.css                    # Estilos principales (tema azul pastel)
│   ├── Forms/                        # Formularios principales
│   │   ├── LoginForm.pas
│   │   ├── DashboardForm.pas
│   │   ├── ServiciosForm.pas
│   │   ├── AdminForm.pas
│   │   └── PlanificadorForm.pas
│   ├── Components/                   # Componentes reutilizables
│   │   └── BaseFrame.pas
│   ├── Services/                     # Servicios del frontend
│   │   ├── AuthService.pas
│   │   ├── TranslationService.pas
│   │   ├── NotificationService.pas
│   │   └── MapService.pas
│   ├── Dialogs/                      # Ventanas modales
│   │   ├── DialogUsuario.pas
│   │   ├── DialogZona.pas
│   │   ├── DialogCliente.pas
│   │   ├── DialogPlanificador.pas
│   │   └── DialogReprogramar.pas
│   └── translations/                 # Archivos de idioma
│       ├── es.json
│       ├── ca.json
│       └── en.json
├── database_script.sql               # Script completo de base de datos
├── README.md                         # Documentación completa
└── DEPLOYMENT_GUIDE.md               # Esta guía
```

## Pasos de Despliegue

### 1. Preparación del Entorno

#### 1.1. Requisitos del Servidor

**Servidor de Base de Datos:**
- MySQL Server 8.0 o superior
- Puerto 3306 abierto (o configurar firewall)
- Mínimo 2GB RAM, 20GB espacio en disco

**Servidor de Aplicaciones:**
- Windows Server 2019 o superior (para backend Delphi)
- .NET Framework 4.7.2 o superior
- Mínimo 4GB RAM, 50GB espacio en disco

**Servidor Web (Frontend):**
- Apache 2.4+ o Nginx 1.20+
- PHP 7.4+ (opcional, para servicios adicionales)
- Mínimo 2GB RAM, 10GB espacio en disco

#### 1.2. Instalación de Dependencias

**Backend (Delphi):**
```bash
# Instalar DMCVFramework
# Descargar desde: https://github.com/danieleteti/delphimvcframework
# O instalar desde GetIt Package Manager en Delphi

# Instalar MyDAC (Devart)
# Descargar desde: https://www.devart.com/mydac/
# Seguir instrucciones de instalación
```

**Frontend (TMS Web Core):**
```bash
# Instalar TMS Web Core desde TMS Subscription Manager
# O descargar desde: https://www.tmssoftware.com/site/tmswebcore.asp
```

### 2. Configuración de Base de Datos

#### 2.1. Instalar MySQL

```bash
# En Windows, descargar desde: https://dev.mysql.com/downloads/installer/
# En Linux:
sudo apt update
sudo apt install mysql-server mysql-client

# Iniciar MySQL
sudo systemctl start mysql
sudo systemctl enable mysql
```

#### 2.2. Crear Base de Datos

```sql
-- Conectar a MySQL
mysql -u root -p

-- Crear base de datos
CREATE DATABASE transportplanner CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Crear usuario para la aplicación
CREATE USER 'transportplanner'@'localhost' IDENTIFIED BY 'TuContraseñaSegura123!';
GRANT ALL PRIVILEGES ON transportplanner.* TO 'transportplanner'@'localhost';
FLUSH PRIVILEGES;

-- Salir
EXIT;
```

#### 2.3. Ejecutar Script de Base de Datos

```bash
# Copiar el archivo database_script.sql al servidor
# Ejecutar el script:
mysql -u transportplanner -p transportplanner < database_script.sql

# Verificar que se crearon las tablas:
mysql -u transportplanner -p -e "SHOW TABLES;" transportplanner
```

### 3. Despliegue del Backend

#### 3.1. Compilar el Backend

1. Abrir `TransportPlannerBackend.dpr` en Delphi
2. Configurar la conexión a MySQL en `DataModuleU.pas`:
```delphi
MyConnection1.Server := 'localhost'; // o IP del servidor MySQL
MyConnection1.Database := 'transportplanner';
MyConnection1.Username := 'transportplanner';
MyConnection1.Password := 'TuContraseñaSegura123!';
```

3. Compilar el proyecto (Build)
4. El ejecutable se generará en `Win32\Release\TransportPlannerBackend.exe`

#### 3.2. Configurar como Servicio Windows

```bash
# Usar NSSM (Non-Sucking Service Manager)
# Descargar desde: https://nssm.cc/download

nssm install TransportPlannerBackend "C:\ruta\al\ejecutable\TransportPlannerBackend.exe"
nssm set TransportPlannerBackend Description "Transport Planner Backend Service"
nssm set TransportPlannerBackend Start SERVICE_DELAYED_AUTO_START
nssm set TransportPlannerBackend AppStdout "C:\Logs\TransportPlannerBackend.log"
nssm set TransportPlannerBackend AppStderr "C:\Logs\TransportPlannerBackend_error.log"

# Iniciar el servicio
net start TransportPlannerBackend
```

#### 3.3. Configurar Firewall

```bash
# Abrir puerto 8080 (o el puerto configurado)
netsh advfirewall firewall add rule name="Transport Planner Backend" dir=in action=allow protocol=TCP localport=8080
```

### 4. Despliegue del Frontend

#### 4.1. Compilar Frontend TMS Web Core

1. Abrir `TransportPlanner.dpr` en Delphi con TMS Web Core
2. Compilar el proyecto
3. Los archivos generados estarán en la carpeta `Output`

#### 4.2. Configurar Google Maps API

1. Obtener API Key de Google Cloud Platform:
   - Ir a: https://console.cloud.google.com
   - Crear nuevo proyecto
   - Habilitar APIs: Maps JavaScript, Directions, Places, Geocoding
   - Crear credenciales (API Key)
   - Restringir por HTTP referer

2. Actualizar `index.html`:
```html
<!-- Reemplazar TU_API_KEY con la clave real -->
<script src="https://maps.googleapis.com/maps/api/js?key=TU_API_KEY&libraries=places,directions,visualization"></script>
```

3. Actualizar configuración de API en `index.html`:
```javascript
var ApplicationOptions = {
    apiBaseURL: "http://tu-servidor-backend:8080", // Cambiar URL
    // ...
};
```

#### 4.3. Configurar Servidor Web

**Apache (httpd.conf):**
```apache
<VirtualHost *:80>
    ServerName transportplanner.com
    DocumentRoot /var/www/transportplanner
    
    <Directory /var/www/transportplanner>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    # Configurar CORS para el backend
    Header always set Access-Control-Allow-Origin "*"
    Header always set Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS"
    Header always set Access-Control-Allow-Headers "Origin, X-Requested-With, Content-Type, Accept, Authorization"
</VirtualHost>
```

**Nginx (nginx.conf):**
```nginx
server {
    listen 80;
    server_name transportplanner.com;
    root /var/www/transportplanner;
    index index.html;
    
    location / {
        try_files $uri $uri/ /index.html;
    }
    
    # Configurar CORS para el backend
    add_header Access-Control-Allow-Origin "*";
    add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS";
    add_header Access-Control-Allow-Headers "Origin, X-Requested-With, Content-Type, Accept, Authorization";
}
```

#### 4.4. Copiar Archivos Frontend

```bash
# Copiar archivos del frontend al servidor web
sudo cp -r frontend/* /var/www/transportplanner/

# Establecer permisos apropiados
sudo chown -R www-data:www-data /var/www/transportplanner
sudo chmod -R 755 /var/www/transportplanner
```

### 5. Configuración Inicial

#### 5.1. Acceder al Sistema

1. Abrir navegador: http://transportplanner.com
2. Iniciar sesión con usuario admin:
   - Usuario: admin@transportplanner.com
   - Contraseña: admin123

#### 5.2. Configurar Sistema

**Configuración General:**
- Nombre de la empresa
- Logo
- Idioma por defecto: Español
- Tema: Claro

**Configuración Email:**
- Servidor SMTP
- Puerto (587 para TLS, 465 para SSL)
- Usuario y contraseña
- Activar SSL/TLS según corresponda

**Configuración Seguridad:**
- Intentos máximos de login: 3
- Tiempo de bloqueo: 30 minutos
- Longitud mínima contraseña: 8 caracteres
- Complejidad de contraseña: Sí

**Configuración Backup:**
- Frecuencia: Diaria
- Ruta: /var/backups/transportplanner/

### 6. Certificado SSL (HTTPS)

#### 6.1. Usar Let's Encrypt (Gratis)

```bash
# Instalar Certbot
sudo apt install certbot python3-certbot-apache
# o para Nginx:
sudo apt install certbot python3-certbot-nginx

# Obtener certificado
sudo certbot --apache -d transportplanner.com
# o para Nginx:
sudo certbot --nginx -d transportplanner.com

# El certificado se renovará automáticamente
```

#### 6.2. Configurar Redirección HTTP a HTTPS

**Apache:**
```apache
<VirtualHost *:80>
    ServerName transportplanner.com
    Redirect permanent / https://transportplanner.com/
</VirtualHost>
```

**Nginx:**
```nginx
server {
    listen 80;
    server_name transportplanner.com;
    return 301 https://$server_name$request_uri;
}
```

### 7. Monitoreo y Mantenimiento

#### 7.1. Configurar Logs

**Backend Delphi:**
```delphi
// En DataModuleU.pas, agregar logging
procedure TDataModule1.LogError(const Msg: string);
begin
  // Escribir a archivo de log
  // Implementar según necesidad
end;
```

**Frontend:**
```javascript
// En app.js, configurar logging de errores
window.addEventListener('error', function(e) {
    // Enviar error a servidor de logging
    fetch('/api/log-error', {
        method: 'POST',
        body: JSON.stringify({
            message: e.error.message,
            stack: e.error.stack,
            timestamp: new Date().toISOString()
        })
    });
});
```

#### 7.2. Backup Automático

**Script de backup (backup.sh):**
```bash
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/var/backups/transportplanner"

# Backup de base de datos
mysqldump -u transportplanner -pTuContraseña transportplanner > "$BACKUP_DIR/db_backup_$DATE.sql"

# Backup de configuraciones
tar -czf "$BACKUP_DIR/config_backup_$DATE.tar.gz" /var/www/transportplanner/translations/

# Eliminar backups antiguos (mantener últimos 7 días)
find $BACKUP_DIR -name "*.sql" -mtime +7 -delete
find $BACKUP_DIR -name "*.tar.gz" -mtime +7 -delete

echo "Backup completado: $DATE"
```

**Agregar a crontab:**
```bash
# Backup diario a las 2 AM
0 2 * * * /path/to/backup.sh
```

### 8. Pruebas de Funcionamiento

#### 8.1. Verificar Backend

```bash
# Verificar que el servicio esté ejecutándose
systemctl status TransportPlannerBackend

# Verificar logs
tail -f /var/log/TransportPlannerBackend.log

# Probar endpoint de health check
curl http://localhost:8080/api/health
```

#### 8.2. Verificar Frontend

```bash
# Verificar que el servidor web esté respondiendo
curl -I http://transportplanner.com

# Verificar archivos estáticos
curl http://transportplanner.com/styles.css
```

#### 8.3. Verificar Base de Datos

```bash
# Verificar conexión
mysql -u transportplanner -p -e "SELECT COUNT(*) FROM usuarios;" transportplanner

# Verificar último backup
ls -la /var/backups/transportplanner/
```

### 9. Optimización de Rendimiento

#### 9.1. Backend

```delphi
// En DataModuleU.pas, configurar connection pooling
MyConnection1.Pooling := True;
MyConnection1.PoolingOptions.MinPoolSize := 5;
MyConnectionU.PoolingOptions.MaxPoolSize := 20;

// Usar índices en queries frecuentes
// Agregar índices en MySQL:
CREATE INDEX idx_servicios_estado ON servicios(estado);
CREATE INDEX idx_servicios_fecha ON servicios(fecha_hora);
```

#### 9.2. Frontend

```javascript
// Implementar lazy loading de componentes
// Usar CDN para librerías externas
// Minificar CSS y JavaScript en producción
```

#### 9.3. Base de Datos

```sql
-- Optimizar tablas grandes
OPTIMIZE TABLE servicios, usuarios, vehiculos;

-- Analizar y actualizar estadísticas
ANALYZE TABLE servicios, usuarios, vehiculos;
```

### 10. Documentación para Usuarios

Crear manual de usuario incluyendo:
- Guía de inicio rápido
- Descripción de roles y permisos
- Procedimientos de trabajo
- Solución de problemas comunes
- Contacto de soporte

## Verificación Final

Antes de dar por terminado el despliegue, verificar:

- [ ] Backend responde correctamente
- [ ] Frontend carga sin errores
- [ ] Base de datos tiene datos iniciales
- [ ] Autenticación funciona
- [ ] Todos los roles pueden acceder a sus funciones
- [ ] Mapas de Google funcionan
- [ ] Notificaciones se muestran
- [ ] Backup automático está configurado
- [ ] Certificado SSL está instalado
- [ ] Monitoreo está activo
- [ ] Documentación está disponible

## Contacto de Soporte

Para problemas durante el despliegue:
- Email: soporte-tecnico@transportplanner.com
- Teléfono: +34 900 123 456
- Horario: Lunes a Viernes, 9:00-18:00

---

**Fecha de la guía**: Diciembre 2025  
**Versión del sistema**: 1.0.0  
**Autor**: Equipo de Desarrollo Transport Planner