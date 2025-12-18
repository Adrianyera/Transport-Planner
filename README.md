# Transport Planner

Sistema de Gestión de Transporte Completo - Delphi DMCVFramework + TMS Web Core + MySQL

## Características Principales

- **Backend**: Delphi con DMCVFramework (REST API)
- **Frontend**: TMS Web Core (Aplicación Web)
- **Base de Datos**: MySQL con MyDAC
- **Multi-idioma**: Español, Catalán, Inglés
- **Diseño Visual**: Tema azul pastel con interfaz espectacular
- **Autenticación**: JWT con roles (Admin, Planificador, Transportista)
- **Panel de Administración**: Configuración completa del sistema
- **Planificación de Rutas**: Con Google Maps
- **Seguimiento en Tiempo Real**: De servicios y vehículos

## Requisitos del Sistema

### Backend (Delphi)
- Delphi 10.4 Sydney o superior
- DMCVFramework
- MyDAC (MySQL Data Access Components)
- MySQL Server 8.0 o superior

### Frontend (TMS Web Core)
- TMS Web Core 2.x o superior
- Google Chrome, Firefox, Safari, Edge (navegadores modernos)

### Base de Datos
- MySQL Server 8.0+
- MySQL Workbench (recomendado para gestión)

## Instalación

### 1. Base de Datos

1.1. Instalar MySQL Server 8.0 o superior

1.2. Crear la base de datos:
```sql
CREATE DATABASE transportplanner CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

1.3. Ejecutar el script de base de datos:
```bash
mysql -u root -p transportplanner < database_script.sql
```

1.4. Verificar que todas las tablas se hayan creado correctamente

### 2. Backend (Delphi)

2.1. Abrir el proyecto `TransportPlannerBackend.dpr` en Delphi

2.2. Configurar las dependencias:
- DMCVFramework (instalar desde GetIt o manualmente)
- MyDAC (instalar desde Devart)

2.3. Configurar la conexión a la base de datos en `DataModuleU.pas`:
```delphi
// Ajustar estos parámetros según tu configuración
MyConnection1.Server := 'localhost';
MyConnection1.Database := 'transportplanner';
MyConnection1.Username := 'root';
MyConnection1.Password := 'tu_contraseña';
```

2.4. Compilar y ejecutar el servidor:
- Compilar el proyecto
- El servidor se ejecutará en `http://localhost:8080`

### 3. Frontend (TMS Web Core)

3.1. Abrir el proyecto `TransportPlanner.dpr` en Delphi con TMS Web Core instalado

3.2. Configurar la URL del backend en `index.html`:
```javascript
var ApplicationOptions = {
    apiBaseURL: "http://localhost:8080", // Ajustar según necesidad
    // ...
};
```

3.3. Configurar la API key de Google Maps en `index.html`:
```html
<script src="https://maps.googleapis.com/maps/api/js?key=TU_API_KEY&libraries=places,directions,visualization"></script>
```

3.4. Compilar el proyecto TMS Web Core

3.5. Los archivos generados estarán en la carpeta `Output`

### 4. Despliegue

4.1. **Backend**: El ejecutable Delphi se puede desplegar como servicio Windows o en IIS con ISAPI

4.2. **Frontend**: Los archivos HTML, CSS y JS pueden servirse desde:
- Un servidor web (Apache, Nginx, IIS)
- Servicio de archivos estáticos (CDN)
- Servidor integrado de Delphi

## Configuración

### Configuración del Sistema

Acceder al panel de administración con el usuario admin:
- Usuario: admin@transportplanner.com
- Contraseña: admin123

Configurar los siguientes parámetros:

1. **Información de la Empresa**:
   - Nombre de la empresa
   - Logo
   - Idioma por defecto
   - Tema (claro/oscuro)

2. **Configuración de Email**:
   - Servidor SMTP
   - Puerto
   - Usuario y contraseña
   - SSL/TLS

3. **Seguridad**:
   - Intentos máximos de login
   - Tiempo de bloqueo
   - Longitud mínima de contraseña
   - Complejidad de contraseña

4. **Backup**:
   - Frecuencia de backup
   - Ruta de almacenamiento

### Configuración de Google Maps

Obtener una API key de Google Cloud Platform:

1. Ir a [Google Cloud Console](https://console.cloud.google.com)
2. Crear un nuevo proyecto
3. Habilitar las APIs:
   - Maps JavaScript API
   - Directions API
   - Places API
   - Geocoding API
4. Crear credenciales (API Key)
5. Restringir la API key por HTTP referer
6. Actualizar la API key en `index.html`

## Estructura del Proyecto

```
TransportPlanner/
├── backend/
│   ├── TransportPlannerBackend.dpr    // Proyecto principal del servidor
│   ├── Controllers/                   // Controladores REST
│   │   ├── AuthControllerU.pas
│   │   ├── ServiciosControllerU.pas
│   │   ├── AdminControllerU.pas
│   │   └── ...
│   ├── Entities/                      // Clases de entidades
│   │   └── EntitiesU.pas
│   ├── Data/                          // Capa de datos
│   │   └── DataModuleU.pas
│   └── Services/                      // Servicios de negocio
│       └── ...
├── frontend/
│   ├── TransportPlanner.dpr          // Proyecto TMS Web Core
│   ├── index.html                    // Punto de entrada web
│   ├── app.js                        // JavaScript helper
│   ├── styles.css                    // Estilos principales
│   ├── Forms/                        // Formularios principales
│   │   ├── LoginForm.pas
│   │   ├── DashboardForm.pas
│   │   ├── ServiciosForm.pas
│   │   ├── AdminForm.pas
│   │   └── PlanificadorForm.pas
│   ├── Components/                   // Componentes reutilizables
│   │   └── BaseFrame.pas
│   ├── Services/                     // Servicios del frontend
│   │   ├── AuthService.pas
│   │   ├── TranslationService.pas
│   │   ├── NotificationService.pas
│   │   └── MapService.pas
│   ├── Dialogs/                      // Ventanas modales
│   │   └── DialogUsuario.pas
│   └── translations/                 // Archivos de idioma
│       ├── es.json
│       ├── ca.json
│       └── en.json
├── database_script.sql               // Script de base de datos
└── README.md                         // Este archivo
```

## Uso del Sistema

### Roles de Usuario

1. **Administrador**:
   - Acceso completo al sistema
   - Gestión de usuarios y permisos
   - Configuración del sistema
   - Auditoría y reportes

2. **Planificador**:
   - Planificación de rutas
   - Asignación de servicios
   - Seguimiento de servicios
   - Gestión de clientes

3. **Transportista**:
   - Ver servicios asignados
   - Actualizar estado de servicios
   - Ver ruta en mapa
   - Reportar incidencias

4. **Supervisor**:
   - Monitoreo de servicios
   - Reportes de rendimiento
   - Gestión de incidencias

### Flujo de Trabajo Principal

1. **Creación de Servicio**:
   - Planificador crea nuevo servicio
   - Asigna cliente, origen, destino
   - Especifica fecha, hora y prioridad

2. **Planificación**:
   - Planificador asigna transportista
   - Asigna vehículo apropiado
   - Optimiza ruta si hay múltiples servicios

3. **Ejecución**:
   - Transportista recibe servicio asignado
   - Actualiza estado: Pendiente → En Progreso → Completado
   - Sistema registra tiempos y ubicaciones

4. **Seguimiento**:
   - Visualización en tiempo real en mapa
   - Reportes de progreso
   - Alertas de incidencias

### Funcionalidades Avanzadas

- **Optimización de Rutas**: Algoritmo para minimizar distancia y tiempo
- **Geocodificación**: Conversión de direcciones a coordenadas
- **Cálculo de Tiempos**: Estimación basada en tráfico en tiempo real
- **Notificaciones**: Alertas por email y en la aplicación
- **Backup Automático**: Según la frecuencia configurada
- **Auditoría**: Registro de todas las operaciones

## Solución de Problemas

### Problemas de Conexión

**Error**: "Cannot connect to MySQL server"
- Verificar que MySQL esté ejecutándose
- Comprobar credenciales de conexión
- Verificar firewall y puertos

**Error**: "API not responding"
- Verificar que el servidor Delphi esté ejecutándose
- Comprobar configuración de CORS
- Verificar logs del servidor

### Problemas de Autenticación

**Error**: "Invalid token"
- Limpiar cache del navegador
- Volver a iniciar sesión
- Verificar configuración JWT

**Error**: "Unauthorized access"
- Verificar permisos del usuario
- Verificar roles y permisos en base de datos

### Problemas de Rendimiento

**Lentitud en el frontend**:
- Optimizar consultas SQL
- Implementar paginación
- Usar caché de datos cuando sea posible

**Lentitud en el backend**:
- Optimizar queries MySQL
- Implementar índices en tablas grandes
- Usar conexiones pooled

## Seguridad

### Recomendaciones de Seguridad

1. **HTTPS**: Siempre usar HTTPS en producción
2. **Validación**: Validar todos los inputs del usuario
3. **SQL Injection**: Usar parámetros en todas las consultas
4. **XSS**: Sanitizar todos los outputs
5. **CSRF**: Implementar protección CSRF
6. **Contraseñas**: Usar bcrypt para hash de contraseñas
7. **Tokens JWT**: Configurar expiración apropiada
8. **CORS**: Restringir orígenes permitidos
9. **Rate Limiting**: Implementar límites de peticiones
10. **Logs**: Registrar todos los accesos y operaciones

### Configuración de Seguridad

En `AdminControllerU.pas`, configurar:
- Intentos máximos de login: 3-5
- Tiempo de bloqueo: 15-30 minutos
- Longitud mínima de contraseña: 8-12 caracteres
- Complejidad de contraseña: requerir mayúsculas, minúsculas, números y símbolos

## Mantenimiento

### Tareas de Mantenimiento Regular

1. **Diario**:
   - Verificar logs de errores
   - Monitorear rendimiento
   - Revisar servicios pendientes

2. **Semanal**:
   - Revisar estadísticas de uso
   - Verificar integridad de datos
   - Actualizar estados de vehículos

3. **Mensual**:
   - Generar reportes de rendimiento
   - Revisar permisos de usuarios
   - Optimizar base de datos
   - Verificar backups

### Backup y Recuperación

**Backup Automático**:
- Configurar en panel de administración
- Incluir base de datos y archivos de configuración
- Probar restauración regularmente

**Backup Manual**:
```bash
# Backup de base de datos
mysqldump -u root -p transportplanner > backup_$(date +%Y%m%d_%H%M%S).sql

# Backup de archivos de configuración
tar -czf config_backup_$(date +%Y%m%d_%H%M%S).tar.gz frontend/styles.css frontend/translations/
```

## Soporte y Documentación

### Recursos

- Documentación DMCVFramework: [Enlace oficial]
- Documentación TMS Web Core: [Enlace oficial]
- MySQL Documentation: [https://dev.mysql.com/doc/](https://dev.mysql.com/doc/)
- Google Maps API: [https://developers.google.com/maps](https://developers.google.com/maps)

### Contacto

Para soporte técnico o consultas:
- Email: soporte@transportplanner.com
- Teléfono: +34 900 123 456
- Web: [https://www.transportplanner.com](https://www.transportplanner.com)

## Licencia

Este sistema es propiedad de Transport Planner S.L.
Todos los derechos reservados.

## Créditos

- **Framework Backend**: DMCVFramework
- **Framework Frontend**: TMS Web Core
- **Base de Datos**: MySQL
- **Mapas**: Google Maps API
- **Gráficos**: Chart.js
- **Iconos**: Font Awesome
- **Estilos**: Bootstrap 5

---

**Versión**: 1.0.0  
**Fecha**: Diciembre 2025  
**Autor**: Transport Planner S.L.