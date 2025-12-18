/**
 * Transport Planner - JavaScript Helper Functions
 * Sistema de Gestión de Transporte
 */

// Configuración global
const TransportPlanner = {
    version: '1.0.0',
    apiBaseURL: 'http://localhost:8080',
    defaultLanguage: 'es',
    currentLanguage: 'es',
    theme: 'light',
    
    // Inicialización de la aplicación
    init: function() {
        console.log('Transport Planner v' + this.version + ' initialized');
        this.setupEventListeners();
        this.loadTheme();
        this.setupLanguage();
        this.hideLoadingScreen();
    },
    
    // Configurar event listeners
    setupEventListeners: function() {
        // Manejo de errores global
        window.addEventListener('error', this.handleError);
        window.addEventListener('unhandledrejection', this.handlePromiseRejection);
        
        // Cambios de tema
        document.addEventListener('themeChanged', this.onThemeChanged);
        
        // Cambios de idioma
        document.addEventListener('languageChanged', this.onLanguageChanged);
    },
    
    // Manejo de errores
    handleError: function(event) {
        console.error('Transport Planner Error:', event.error);
        TransportPlanner.showNotification('Error: ' + event.error.message, 'error');
    },
    
    handlePromiseRejection: function(event) {
        console.error('Unhandled Promise Rejection:', event.reason);
        TransportPlanner.showNotification('Error: ' + event.reason, 'error');
    },
    
    // Funciones de tema
    loadTheme: function() {
        const savedTheme = localStorage.getItem('transportPlanner_theme') || this.theme;
        this.setTheme(savedTheme);
    },
    
    setTheme: function(theme) {
        this.theme = theme;
        document.documentElement.setAttribute('data-theme', theme);
        localStorage.setItem('transportPlanner_theme', theme);
        
        // Disparar evento de cambio de tema
        document.dispatchEvent(new CustomEvent('themeChanged', {
            detail: { theme: theme }
        }));
    },
    
    toggleTheme: function() {
        const newTheme = this.theme === 'light' ? 'dark' : 'light';
        this.setTheme(newTheme);
        return newTheme;
    },
    
    onThemeChanged: function(event) {
        console.log('Theme changed to:', event.detail.theme);
        // Actualizar UI según el tema
    },
    
    // Funciones de idioma
    setupLanguage: function() {
        const savedLanguage = localStorage.getItem('transportPlanner_language') || this.defaultLanguage;
        this.setLanguage(savedLanguage);
    },
    
    setLanguage: function(language) {
        this.currentLanguage = language;
        localStorage.setItem('transportPlanner_language', language);
        
        // Disparar evento de cambio de idioma
        document.dispatchEvent(new CustomEvent('languageChanged', {
            detail: { language: language }
        }));
        
        // Recargar traducciones
        this.loadTranslations(language);
    },
    
    loadTranslations: function(language) {
        // Cargar archivo de traducciones
        fetch(`translations/${language}.json`)
            .then(response => response.json())
            .then(translations => {
                this.translations = translations;
                this.updateUIText();
            })
            .catch(error => {
                console.error('Error loading translations:', error);
            });
    },
    
    onLanguageChanged: function(event) {
        console.log('Language changed to:', event.detail.language);
        // Actualizar UI con el nuevo idioma
    },
    
    updateUIText: function() {
        // Actualizar todos los elementos con data-translate
        const elements = document.querySelectorAll('[data-translate]');
        elements.forEach(element => {
            const key = element.getAttribute('data-translate');
            const translation = this.getTranslation(key);
            if (translation) {
                element.textContent = translation;
            }
        });
    },
    
    getTranslation: function(key) {
        if (!this.translations) return key;
        
        const keys = key.split('.');
        let value = this.translations;
        
        for (let k of keys) {
            if (value && value[k]) {
                value = value[k];
            } else {
                return key;
            }
        }
        
        return value;
    },
    
    // Funciones de notificación
    showNotification: function(message, type = 'info', duration = 3000) {
        const notification = this.createNotification(message, type);
        document.body.appendChild(notification);
        
        // Auto-remover después de la duración especificada
        setTimeout(() => {
            this.removeNotification(notification);
        }, duration);
        
        return notification;
    },
    
    createNotification: function(message, type) {
        const notification = document.createElement('div');
        notification.className = `notification notification-${type}`;
        notification.innerHTML = `
            <div class="notification-icon">
                ${this.getNotificationIcon(type)}
            </div>
            <div class="notification-message">${message}</div>
            <button class="notification-close" onclick="TransportPlanner.removeNotification(this.parentNode)">
                ×
            </button>
        `;
        
        // Posicionar en la esquina superior derecha
        notification.style.position = 'fixed';
        notification.style.top = '20px';
        notification.style.right = '20px';
        notification.style.zIndex = '9999';
        notification.style.transform = 'translateX(100%)';
        notification.style.opacity = '0';
        
        // Animación de entrada
        setTimeout(() => {
            notification.style.transition = 'all 0.3s ease';
            notification.style.transform = 'translateX(0)';
            notification.style.opacity = '1';
        }, 10);
        
        return notification;
    },
    
    removeNotification: function(notification) {
        notification.style.transition = 'all 0.3s ease';
        notification.style.transform = 'translateX(100%)';
        notification.style.opacity = '0';
        
        setTimeout(() => {
            if (notification.parentNode) {
                notification.parentNode.removeChild(notification);
            }
        }, 300);
    },
    
    getNotificationIcon: function(type) {
        const icons = {
            info: 'ℹ️',
            success: '✅',
            warning: '⚠️',
            error: '❌'
        };
        return icons[type] || icons.info;
    },
    
    // Funciones de confirmación
    showConfirm: function(message, onConfirm, onCancel) {
        const modal = this.createConfirmModal(message, onConfirm, onCancel);
        document.body.appendChild(modal);
        
        // Prevenir scroll del body
        document.body.style.overflow = 'hidden';
        
        return modal;
    },
    
    createConfirmModal: function(message, onConfirm, onCancel) {
        const modal = document.createElement('div');
        modal.className = 'modal-overlay';
        modal.innerHTML = `
            <div class="modal-panel">
                <div class="modal-message">${message}</div>
                <div class="modal-buttons">
                    <button class="btn btn-primary" onclick="TransportPlanner.handleConfirm(true, this.closest('.modal-overlay'), ${onConfirm ? 'true' : 'false'})">
                        ${this.getTranslation('common.yes')}
                    </button>
                    <button class="btn btn-secondary" onclick="TransportPlanner.handleConfirm(false, this.closest('.modal-overlay'), ${onCancel ? 'true' : 'false'})">
                        ${this.getTranslation('common.no')}
                    </button>
                </div>
            </div>
        `;
        
        return modal;
    },
    
    handleConfirm: function(result, modal, hasCallback) {
        // Restaurar scroll del body
        document.body.style.overflow = '';
        
        // Remover modal
        modal.remove();
        
        // Ejecutar callback si existe
        if (hasCallback) {
            if (result && window.onConfirmCallback) {
                window.onConfirmCallback();
            } else if (!result && window.onCancelCallback) {
                window.onCancelCallback();
            }
        }
    },
    
    // Funciones de utilidad
    formatDate: function(date, format = 'DD/MM/YYYY') {
        if (!date) return '';
        return moment(date).format(format);
    },
    
    formatTime: function(time, format = 'HH:mm') {
        if (!time) return '';
        return moment(time, 'HH:mm:ss').format(format);
    },
    
    formatDateTime: function(dateTime, format = 'DD/MM/YYYY HH:mm') {
        if (!dateTime) return '';
        return moment(dateTime).format(format);
    },
    
    formatCurrency: function(amount, currency = 'EUR') {
        return new Intl.NumberFormat('es-ES', {
            style: 'currency',
            currency: currency
        }).format(amount);
    },
    
    formatNumber: function(number, decimals = 0) {
        return new Intl.NumberFormat('es-ES', {
            minimumFractionDigits: decimals,
            maximumFractionDigits: decimals
        }).format(number);
    },
    
    // Funciones de validación
    validateEmail: function(email) {
        const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return re.test(email);
    },
    
    validatePhone: function(phone) {
        const re = /^[\+]?[1-9][\d]{0,15}$/;
        return re.test(phone);
    },
    
    validateNIF: function(nif) {
        const re = /^[0-9]{8}[A-Z]$/;
        return re.test(nif);
    },
    
    // Funciones de mapa
    initMap: function(containerId, options = {}) {
        const defaultOptions = {
            center: { lat: 40.416775, lng: -3.703790 }, // Madrid
            zoom: 10,
            mapTypeId: 'roadmap'
        };
        
        const mapOptions = Object.assign({}, defaultOptions, options);
        
        const map = new google.maps.Map(
            document.getElementById(containerId),
            mapOptions
        );
        
        return map;
    },
    
    // Funciones de gráficos
    createChart: function(containerId, type, data, options = {}) {
        const ctx = document.getElementById(containerId).getContext('2d');
        
        const defaultOptions = {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    position: 'top',
                }
            }
        };
        
        const chartOptions = Object.assign({}, defaultOptions, options);
        
        return new Chart(ctx, {
            type: type,
            data: data,
            options: chartOptions
        });
    },
    
    // Funciones de almacenamiento local
    setLocalStorage: function(key, value) {
        try {
            localStorage.setItem(key, JSON.stringify(value));
        } catch (error) {
            console.error('Error saving to localStorage:', error);
        }
    },
    
    getLocalStorage: function(key, defaultValue = null) {
        try {
            const item = localStorage.getItem(key);
            return item ? JSON.parse(item) : defaultValue;
        } catch (error) {
            console.error('Error reading from localStorage:', error);
            return defaultValue;
        }
    },
    
    // Funciones de sesión
    checkSession: function() {
        const token = this.getLocalStorage('auth_token');
        const expires = this.getLocalStorage('token_expires');
        
        if (!token || !expires) {
            return false;
        }
        
        const now = new Date().getTime();
        return now < expires;
    },
    
    // Funciones de loading
    showLoading: function(message = 'Cargando...') {
        const loading = document.getElementById('loading-screen');
        if (loading) {
            loading.querySelector('p').textContent = message;
            loading.style.display = 'flex';
        }
    },
    
    hideLoadingScreen: function() {
        const loading = document.getElementById('loading-screen');
        if (loading) {
            loading.style.display = 'none';
        }
    },
    
    // Funciones de exportación
    exportToCSV: function(data, filename) {
        const csv = this.convertToCSV(data);
        const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
        this.downloadFile(blob, filename);
    },
    
    exportToJSON: function(data, filename) {
        const json = JSON.stringify(data, null, 2);
        const blob = new Blob([json], { type: 'application/json' });
        this.downloadFile(blob, filename);
    },
    
    convertToCSV: function(data) {
        if (!data.length) return '';
        
        const headers = Object.keys(data[0]);
        const csvHeaders = headers.join(',');
        
        const csvRows = data.map(row => {
            return headers.map(header => {
                const value = row[header];
                // Escapar comillas y comas
                const escaped = String(value).replace(/"/g, '""');
                return `"${escaped}"`;
            }).join(',');
        });
        
        return [csvHeaders, ...csvRows].join('\n');
    },
    
    downloadFile: function(blob, filename) {
        const url = window.URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.style.display = 'none';
        a.href = url;
        a.download = filename;
        document.body.appendChild(a);
        a.click();
        window.URL.revokeObjectURL(url);
        document.body.removeChild(a);
    }
};

// Inicializar cuando el DOM esté listo
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function() {
        TransportPlanner.init();
    });
} else {
    TransportPlanner.init();
}

// Exportar para uso global
window.TransportPlanner = TransportPlanner;