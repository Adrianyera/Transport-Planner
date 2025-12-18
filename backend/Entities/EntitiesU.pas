unit EntitiesU;

interface

uses
  System.SysUtils, System.Generics.Collections, System.JSON, System.DateUtils,
  MVCFramework.Serializer.Commons;

type
  // Enumeraciones
  TRolUsuario = (ruAdmin, ruResponsableZona, ruChofer, ruOficina);
  TEstadoServicio = (esPendiente, esAsignado, esEnCurso, esCompletado, esAnulado, esPospuesto, esEnProblema);
  TPrioridadServicio = (psBaja, psMedia, psAlta, psUrgente);
  TTipoServicio = (tsTransporte, tsRecogida, tsEntrega, tsCombinado);
  TTipoServicioAdicional = (tsaHieloSeco, tsaReembalaje, tsaCambioGeles, tsaDocumentacion, 
                            tsaITV, tsaMantenimiento, tsaInspeccion, tsaOtro);

  // Entidad base
  TBaseEntity = class abstract
  private
    FID: Integer;
    FVersion: Integer;
    FCreatedAt: TDateTime;
    FUpdatedAt: TDateTime;
  public
    [MVCNameCase(ncLowerCase)]
    property ID: Integer read FID write FID;
    [MVCNameCase(ncLowerCase)]
    property Version: Integer read FVersion write FVersion;
    [MVCNameCase(ncLowerCase)]
    property CreatedAt: TDateTime read FCreatedAt write FCreatedAt;
    [MVCNameCase(ncLowerCase)]
    property UpdatedAt: TDateTime read FUpdatedAt write FUpdatedAt;
  end;

  // Usuario
  TUsuario = class(TBaseEntity)
  private
    FCodigo: string;
    FNombre: string;
    FApellidos: string;
    FEmail: string;
    FTelefono: string;
    FPasswordHash: string;
    FRol: TRolUsuario;
    FZonaID: Integer;
    FActivo: Boolean;
    FFechaBaja: TDateTime;
    FUltimoAcceso: TDateTime;
    FIntentosFallidos: Integer;
    FBloqueadoHasta: TDateTime;
    FConfiguracion: TJSONObject;
    FFotoURL: string;
    FDocumentoIdentidad: string;
    FLicenciaConducir: string;
    FFechaCaducidadLicencia: TDateTime;
    FPermisosEspeciales: TJSONObject;
    FNotas: string;
    FCreatedBy: Integer;
    FUpdatedBy: Integer;
  public
    [MVCNameCase(ncLowerCase)]
    property Codigo: string read FCodigo write FCodigo;
    [MVCNameCase(ncLowerCase)]
    property Nombre: string read FNombre write FNombre;
    [MVCNameCase(ncLowerCase)]
    property Apellidos: string read FApellidos write FApellidos;
    [MVCNameCase(ncLowerCase)]
    property Email: string read FEmail write FEmail;
    [MVCNameCase(ncLowerCase)]
    property Telefono: string read FTelefono write FTelefono;
    [MVCNameCase(ncLowerCase)]
    property PasswordHash: string read FPasswordHash write FPasswordHash;
    [MVCNameCase(ncLowerCase)]
    property Rol: TRolUsuario read FRol write FRol;
    [MVCNameCase(ncLowerCase)]
    property ZonaID: Integer read FZonaID write FZonaID;
    [MVCNameCase(ncLowerCase)]
    property Activo: Boolean read FActivo write FActivo;
    [MVCNameCase(ncLowerCase)]
    property FechaBaja: TDateTime read FFechaBaja write FFechaBaja;
    [MVCNameCase(ncLowerCase)]
    property UltimoAcceso: TDateTime read FUltimoAcceso write FUltimoAcceso;
    [MVCNameCase(ncLowerCase)]
    property IntentosFallidos: Integer read FIntentosFallidos write FIntentosFallidos;
    [MVCNameCase(ncLowerCase)]
    property BloqueadoHasta: TDateTime read FBloqueadoHasta write FBloqueadoHasta;
    [MVCNameCase(ncLowerCase)]
    property Configuracion: TJSONObject read FConfiguracion write FConfiguracion;
    [MVCNameCase(ncLowerCase)]
    property FotoURL: string read FFotoURL write FFotoURL;
    [MVCNameCase(ncLowerCase)]
    property DocumentoIdentidad: string read FDocumentoIdentidad write FDocumentoIdentidad;
    [MVCNameCase(ncLowerCase)]
    property LicenciaConducir: string read FLicenciaConducir write FLicenciaConducir;
    [MVCNameCase(ncLowerCase)]
    property FechaCaducidadLicencia: TDateTime read FFechaCaducidadLicencia write FFechaCaducidadLicencia;
    [MVCNameCase(ncLowerCase)]
    property PermisosEspeciales: TJSONObject read FPermisosEspeciales write FPermisosEspeciales;
    [MVCNameCase(ncLowerCase)]
    property Notas: string read FNotas write FNotas;
    [MVCNameCase(ncLowerCase)]
    property CreatedBy: Integer read FCreatedBy write FCreatedBy;
    [MVCNameCase(ncLowerCase)]
    property UpdatedBy: Integer read FUpdatedBy write FUpdatedBy;
    
    function GetNombreCompleto: string;
    function IsLicenciaValida: Boolean;
    function IsBloqueado: Boolean;
  end;

  // Zona
  TZona = class(TBaseEntity)
  private
    FCodigo: string;
    FNombre: string;
    FDescripcion: string;
    FColorHex: string;
    FResponsableID: Integer;
    FActiva: Boolean;
    FPoligonoGeo: TJSONObject;
    FHorarioTrabajo: TJSONObject;
    FCapacidadMaximaServicios: Integer;
  public
    [MVCNameCase(ncLowerCase)]
    property Codigo: string read FCodigo write FCodigo;
    [MVCNameCase(ncLowerCase)]
    property Nombre: string read FNombre write FNombre;
    [MVCNameCase(ncLowerCase)]
    property Descripcion: string read FDescripcion write FDescripcion;
    [MVCNameCase(ncLowerCase)]
    property ColorHex: string read FColorHex write FColorHex;
    [MVCNameCase(ncLowerCase)]
    property ResponsableID: Integer read FResponsableID write FResponsableID;
    [MVCNameCase(ncLowerCase)]
    property Activa: Boolean read FActiva write FActiva;
    [MVCNameCase(ncLowerCase)]
    property PoligonoGeo: TJSONObject read FPoligonoGeo write FPoligonoGeo;
    [MVCNameCase(ncLowerCase)]
    property HorarioTrabajo: TJSONObject read FHorarioTrabajo write FHorarioTrabajo;
    [MVCNameCase(ncLowerCase)]
    property CapacidadMaximaServicios: Integer read FCapacidadMaximaServicios write FCapacidadMaximaServicios;
  end;

  // Cliente
  TCliente = class(TBaseEntity)
  private
    FCodigo: string;
    FNombreComercial: string;
    FRazonSocial: string;
    FNIFCIF: string;
    FTipoCliente: string;
    FDireccionFiscal: string;
    FDireccionFacturacion: string;
    FTelefono: string;
    FEmailFacturacion: string;
    FEmailContacto: string;
    FPersonaContacto: string;
    FActivo: Boolean;
    FCreditoMaximo: Currency;
    FFormaPago: string;
    FDiasPago: Integer;
    FNotas: string;
  public
    [MVCNameCase(ncLowerCase)]
    property Codigo: string read FCodigo write FCodigo;
    [MVCNameCase(ncLowerCase)]
    property NombreComercial: string read FNombreComercial write FNombreComercial;
    [MVCNameCase(ncLowerCase)]
    property RazonSocial: string read FRazonSocial write FRazonSocial;
    [MVCNameCase(ncLowerCase)]
    property NIFCIF: string read FNIFCIF write FNIFCIF;
    [MVCNameCase(ncLowerCase)]
    property TipoCliente: string read FTipoCliente write FTipoCliente;
    [MVCNameCase(ncLowerCase)]
    property DireccionFiscal: string read FDireccionFiscal write FDireccionFiscal;
    [MVCNameCase(ncLowerCase)]
    property DireccionFacturacion: string read FDireccionFacturacion write FDireccionFacturacion;
    [MVCNameCase(ncLowerCase)]
    property Telefono: string read FTelefono write FTelefono;
    [MVCNameCase(ncLowerCase)]
    property EmailFacturacion: string read FEmailFacturacion write FEmailFacturacion;
    [MVCNameCase(ncLowerCase)]
    property EmailContacto: string read FEmailContacto write FEmailContacto;
    [MVCNameCase(ncLowerCase)]
    property PersonaContacto: string read FPersonaContacto write FPersonaContacto;
    [MVCNameCase(ncLowerCase)]
    property Activo: Boolean read FActivo write FActivo;
    [MVCNameCase(ncLowerCase)]
    property CreditoMaximo: Currency read FCreditoMaximo write FCreditoMaximo;
    [MVCNameCase(ncLowerCase)]
    property FormaPago: string read FFormaPago write FFormaPago;
    [MVCNameCase(ncLowerCase)]
    property DiasPago: Integer read FDiasPago write FDiasPago;
    [MVCNameCase(ncLowerCase)]
    property Notas: string read FNotas write FNotas;
  end;

  // Servicio principal
  TServicio = class(TBaseEntity)
  private
    FCodigo: string;
    FTipoServicio: TTipoServicio;
    FClienteID: Integer;
    FZonaID: Integer;
    FFechaServicio: TDate;
    FHoraInicio: TTime;
    FHoraFin: TTime;
    FHoraTope: TTime;
    FEstado: TEstadoServicio;
    FPrioridad: TPrioridadServicio;
    FChoferAsignadoID: Integer;
    FResponsableAsignacionID: Integer;
    FFechaAsignacion: TDateTime;
    FNotasAsignacion: string;
    FDireccionOrigen: string;
    FDireccionDestino: string;
    FContactoOrigen: string;
    FContactoDestino: string;
    FTelefonoOrigen: string;
    FTelefonoDestino: string;
    FEmailOrigen: string;
    FEmailDestino: string;
    FMercanciaTipo: string;
    FMercanciaPeso: Double;
    FMercanciaVolumen: Double;
    FMercanciaRefrigerada: Boolean;
    FTemperaturaMinima: Double;
    FTemperaturaMaxima: Double;
    FRequiereHieloSeco: Boolean;
    FCantidadHieloSeco: Double;
    FRequiereEmbalajeEspecial: Boolean;
    FTipoEmbalaje: string;
    FValorMercancia: Currency;
    FSeguroActivo: Boolean;
    FNumeroAlbaran: string;
    FCodigoBarrasAlbaran: string;
    FNumeroTracking: string;
    FAerolinea: string;
    FNumeroVuelo: string;
    FFechaVuelo: TDateTime;
    FTerminalAeropuerto: string;
    FEsEntregaFinal: Boolean;
    FAlmacenIntermedioID: Integer;
    FCreadoPor: Integer;
    FActualizadoPor: Integer;
    FDatosAdicionales: TJSONObject;
  public
    [MVCNameCase(ncLowerCase)]
    property Codigo: string read FCodigo write FCodigo;
    [MVCNameCase(ncLowerCase)]
    property TipoServicio: TTipoServicio read FTipoServicio write FTipoServicio;
    [MVCNameCase(ncLowerCase)]
    property ClienteID: Integer read FClienteID write FClienteID;
    [MVCNameCase(ncLowerCase)]
    property ZonaID: Integer read FZonaID write FZonaID;
    [MVCNameCase(ncLowerCase)]
    property FechaServicio: TDate read FFechaServicio write FFechaServicio;
    [MVCNameCase(ncLowerCase)]
    property HoraInicio: TTime read FHoraInicio write FHoraInicio;
    [MVCNameCase(ncLowerCase)]
    property HoraFin: TTime read FHoraFin write FHoraFin;
    [MVCNameCase(ncLowerCase)]
    property HoraTope: TTime read FHoraTope write FHoraTope;
    [MVCNameCase(ncLowerCase)]
    property Estado: TEstadoServicio read FEstado write FEstado;
    [MVCNameCase(ncLowerCase)]
    property Prioridad: TPrioridadServicio read FPrioridad write FPrioridad;
    [MVCNameCase(ncLowerCase)]
    property ChoferAsignadoID: Integer read FChoferAsignadoID write FChoferAsignadoID;
    [MVCNameCase(ncLowerCase)]
    property ResponsableAsignacionID: Integer read FResponsableAsignacionID write FResponsableAsignacionID;
    [MVCNameCase(ncLowerCase)]
    property FechaAsignacion: TDateTime read FFechaAsignacion write FFechaAsignacion;
    [MVCNameCase(ncLowerCase)]
    property NotasAsignacion: string read FNotasAsignacion write FNotasAsignacion;
    [MVCNameCase(ncLowerCase)]
    property DireccionOrigen: string read FDireccionOrigen write FDireccionOrigen;
    [MVCNameCase(ncLowerCase)]
    property DireccionDestino: string read FDireccionDestino write FDireccionDestino;
    [MVCNameCase(ncLowerCase)]
    property ContactoOrigen: string read FContactoOrigen write FContactoOrigen;
    [MVCNameCase(ncLowerCase)]
    property ContactoDestino: string read FContactoDestino write FContactoDestino;
    [MVCNameCase(ncLowerCase)]
    property TelefonoOrigen: string read FTelefonoOrigen write FTelefonoOrigen;
    [MVCNameCase(ncLowerCase)]
    property TelefonoDestino: string read FTelefonoDestino write FTelefonoDestino;
    [MVCNameCase(ncLowerCase)]
    property EmailOrigen: string read FEmailOrigen write FEmailOrigen;
    [MVCNameCase(ncLowerCase)]
    property EmailDestino: string read FEmailDestino write FEmailDestino;
    [MVCNameCase(ncLowerCase)]
    property MercanciaTipo: string read FMercanciaTipo write FMercanciaTipo;
    [MVCNameCase(ncLowerCase)]
    property MercanciaPeso: Double read FMercanciaPeso write FMercanciaPeso;
    [MVCNameCase(ncLowerCase)]
    property MercanciaVolumen: Double read FMercanciaVolumen write FMercanciaVolumen;
    [MVCNameCase(ncLowerCase)]
    property MercanciaRefrigerada: Boolean read FMercanciaRefrigerada write FMercanciaRefrigerada;
    [MVCNameCase(ncLowerCase)]
    property TemperaturaMinima: Double read FTemperaturaMinima write FTemperaturaMinima;
    [MVCNameCase(ncLowerCase)]
    property TemperaturaMaxima: Double read FTemperaturaMaxima write FTemperaturaMaxima;
    [MVCNameCase(ncLowerCase)]
    property RequiereHieloSeco: Boolean read FRequiereHieloSeco write FRequiereHieloSeco;
    [MVCNameCase(ncLowerCase)]
    property CantidadHieloSeco: Double read FCantidadHieloSeco write FCantidadHieloSeco;
    [MVCNameCase(ncLowerCase)]
    property RequiereEmbalajeEspecial: Boolean read FRequiereEmbalajeEspecial write FRequiereEmbalajeEspecial;
    [MVCNameCase(ncLowerCase)]
    property TipoEmbalaje: string read FTipoEmbalaje write FTipoEmbalaje;
    [MVCNameCase(ncLowerCase)]
    property ValorMercancia: Currency read FValorMercancia write FValorMercancia;
    [MVCNameCase(ncLowerCase)]
    property SeguroActivo: Boolean read FSeguroActivo write FSeguroActivo;
    [MVCNameCase(ncLowerCase)]
    property NumeroAlbaran: string read FNumeroAlbaran write FNumeroAlbaran;
    [MVCNameCase(ncLowerCase)]
    property CodigoBarrasAlbaran: string read FCodigoBarrasAlbaran write FCodigoBarrasAlbaran;
    [MVCNameCase(ncLowerCase)]
    property NumeroTracking: string read FNumeroTracking write FNumeroTracking;
    [MVCNameCase(ncLowerCase)]
    property Aerolinea: string read FAerolinea write FAerolinea;
    [MVCNameCase(ncLowerCase)]
    property NumeroVuelo: string read FNumeroVuelo write FNumeroVuelo;
    [MVCNameCase(ncLowerCase)]
    property FechaVuelo: TDateTime read FFechaVuelo write FFechaVuelo;
    [MVCNameCase(ncLowerCase)]
    property TerminalAeropuerto: string read FTerminalAeropuerto write FTerminalAeropuerto;
    [MVCNameCase(ncLowerCase)]
    property EsEntregaFinal: Boolean read FEsEntregaFinal write FEsEntregaFinal;
    [MVCNameCase(ncLowerCase)]
    property AlmacenIntermedioID: Integer read FAlmacenIntermedioID write FAlmacenIntermedioID;
    [MVCNameCase(ncLowerCase)]
    property CreadoPor: Integer read FCreadoPor write FCreadoPor;
    [MVCNameCase(ncLowerCase)]
    property ActualizadoPor: Integer read FActualizadoPor write FActualizadoPor;
    [MVCNameCase(ncLowerCase)]
    property DatosAdicionales: TJSONObject read FDatosAdicionales write FDatosAdicionales;
    
    function GetEstadoTexto: string;
    function GetPrioridadTexto: string;
    function GetTipoServicioTexto: string;
    function GetDiasHastaVencimiento: Integer;
    function IsUrgente: Boolean;
  end;

  // Servicio adicional
  TServicioAdicional = class(TBaseEntity)
  private
    FServicioID: Integer;
    FTipoServicioAdicional: TTipoServicioAdicional;
    FDescripcion: string;
    FChoferAsignadoID: Integer;
    FFechaProgramada: TDate;
    FHoraProgramada: TTime;
    FDuracionEstimadaMinutos: Integer;
    FEstado: TEstadoServicio;
    FPrioridad: TPrioridadServicio;
    FFechaCompletado: TDateTime;
    FNotas: string;
    FDocumentoURL: string;
    FFotoURL: string;
    FUbicacionLat: Double;
    FUbicacionLng: Double;
    FCoste: Currency;
    FFacturable: Boolean;
  public
    [MVCNameCase(ncLowerCase)]
    property ServicioID: Integer read FServicioID write FServicioID;
    [MVCNameCase(ncLowerCase)]
    property TipoServicioAdicional: TTipoServicioAdicional read FTipoServicioAdicional write FTipoServicioAdicional;
    [MVCNameCase(ncLowerCase)]
    property Descripcion: string read FDescripcion write FDescripcion;
    [MVCNameCase(ncLowerCase)]
    property ChoferAsignadoID: Integer read FChoferAsignadoID write FChoferAsignadoID;
    [MVCNameCase(ncLowerCase)]
    property FechaProgramada: TDate read FFechaProgramada write FFechaProgramada;
    [MVCNameCase(ncLowerCase)]
    property HoraProgramada: TTime read FHoraProgramada write FHoraProgramada;
    [MVCNameCase(ncLowerCase)]
    property DuracionEstimadaMinutos: Integer read FDuracionEstimadaMinutos write FDuracionEstimadaMinutos;
    [MVCNameCase(ncLowerCase)]
    property Estado: TEstadoServicio read FEstado write FEstado;
    [MVCNameCase(ncLowerCase)]
    property Prioridad: TPrioridadServicio read FPrioridad write FPrioridad;
    [MVCNameCase(ncLowerCase)]
    property FechaCompletado: TDateTime read FFechaCompletado write FFechaCompletado;
    [MVCNameCase(ncLowerCase)]
    property Notas: string read FNotas write FNotas;
    [MVCNameCase(ncLowerCase)]
    property DocumentoURL: string read FDocumentoURL write FDocumentoURL;
    [MVCNameCase(ncLowerCase)]
    property FotoURL: string read FFotoURL write FFotoURL;
    [MVCNameCase(ncLowerCase)]
    property UbicacionLat: Double read FUbicacionLat write FUbicacionLat;
    [MVCNameCase(ncLowerCase)]
    property UbicacionLng: Double read FUbicacionLng write FUbicacionLng;
    [MVCNameCase(ncLowerCase)]
    property Coste: Currency read FCoste write FCoste;
    [MVCNameCase(ncLowerCase)]
    property FFacturable: Boolean read FFacturable write FFacturable;
    
    function GetTipoServicioAdicionalTexto: string;
  end;

  // Almacén
  TAlmacen = class(TBaseEntity)
  private
    FCodigo: string;
    FNombre: string;
    FTipo: string;
    FDireccion: string;
    FCiudad: string;
    FProvincia: string;
    FCodigoPostal: string;
    FPais: string;
    FContacto: string;
    FTelefono: string;
    FEmail: string;
    FCapacidadMaxima: Double;
    FTemperaturaControlada: Boolean;
    FZonaID: Integer;
    FActivo: Boolean;
    FNotas: string;
    FUbicacionLat: Double;
    FUbicacionLng: Double;
  public
    [MVCNameCase(ncLowerCase)]
    property Codigo: string read FCodigo write FCodigo;
    [MVCNameCase(ncLowerCase)]
    property Nombre: string read FNombre write FNombre;
    [MVCNameCase(ncLowerCase)]
    property Tipo: string read FTipo write FTipo;
    [MVCNameCase(ncLowerCase)]
    property Direccion: string read FDireccion write FDireccion;
    [MVCNameCase(ncLowerCase)]
    property Ciudad: string read FCiudad write FCiudad;
    [MVCNameCase(ncLowerCase)]
    property Provincia: string read FProvincia write FProvincia;
    [MVCNameCase(ncLowerCase)]
    property CodigoPostal: string read FCodigoPostal write FCodigoPostal;
    [MVCNameCase(ncLowerCase)]
    property Pais: string read FPais write FPais;
    [MVCNameCase(ncLowerCase)]
    property Contacto: string read FContacto write FContacto;
    [MVCNameCase(ncLowerCase)]
    property Telefono: string read FTelefono write FTelefono;
    [MVCNameCase(ncLowerCase)]
    property Email: string read FEmail write FEmail;
    [MVCNameCase(ncLowerCase)]
    property CapacidadMaxima: Double read FCapacidadMaxima write FCapacidadMaxima;
    [MVCNameCase(ncLowerCase)]
    property TemperaturaControlada: Boolean read FTemperaturaControlada write FTemperaturaControlada;
    [MVCNameCase(ncLowerCase)]
    property ZonaID: Integer read FZonaID write FZonaID;
    [MVCNameCase(ncLowerCase)]
    property Activo: Boolean read FActivo write FActivo;
    [MVCNameCase(ncLowerCase)]
    property Notas: string read FNotas write FNotas;
    [MVCNameCase(ncLowerCase)]
    property UbicacionLat: Double read FUbicacionLat write FUbicacionLat;
    [MVCNameCase(ncLowerCase)]
    property UbicacionLng: Double read FUbicacionLng write FUbicacionLng;
  end;

  // Evento de trazabilidad
  TEventoTrazabilidad = class(TBaseEntity)
  private
    FServicioID: Integer;
    FTipoEvento: string;
    FEstadoAnterior: string;
    FEstadoNuevo: string;
    FTimestampEvento: TDateTime;
    FTimestampProcesado: TDateTime;
    FUsuarioID: Integer;
    FLatitud: Double;
    FLongitud: Double;
    FPrecisionGPS: Double;
    FDatosAdicionales: TJSONObject;
    FVersionEvento: Integer;
    FFuenteEvento: string;
    FChecksum: string;
    FNotas: string;
  public
    [MVCNameCase(ncLowerCase)]
    property ServicioID: Integer read FServicioID write FServicioID;
    [MVCNameCase(ncLowerCase)]
    property TipoEvento: string read FTipoEvento write FTipoEvento;
    [MVCNameCase(ncLowerCase)]
    property EstadoAnterior: string read FEstadoAnterior write FEstadoAnterior;
    [MVCNameCase(ncLowerCase)]
    property EstadoNuevo: string read FEstadoNuevo write FEstadoNuevo;
    [MVCNameCase(ncLowerCase)]
    property TimestampEvento: TDateTime read FTimestampEvento write FTimestampEvento;
    [MVCNameCase(ncLowerCase)]
    property TimestampProcesado: TDateTime read FTimestampProcesado write FTimestampProcesado;
    [MVCNameCase(ncLowerCase)]
    property UsuarioID: Integer read FUsuarioID write FUsuarioID;
    [MVCNameCase(ncLowerCase)]
    property Latitud: Double read FLatitud write FLatitud;
    [MVCNameCase(ncLowerCase)]
    property Longitud: Double read FLongitud write FLongitud;
    [MVCNameCase(ncLowerCase)]
    property PrecisionGPS: Double read FPrecisionGPS write FPrecisionGPS;
    [MVCNameCase(ncLowerCase)]
    property DatosAdicionales: TJSONObject read FDatosAdicionales write FDatosAdicionales;
    [MVCNameCase(ncLowerCase)]
    property VersionEvento: Integer read FVersionEvento write FVersionEvento;
    [MVCNameCase(ncLowerCase)]
    property FuenteEvento: string read FFuenteEvento write FFuenteEvento;
    [MVCNameCase(ncLowerCase)]
    property Checksum: string read FChecksum write FChecksum;
    [MVCNameCase(ncLowerCase)]
    property Notas: string read FNotas write FNotas;
  end;

  // Configuración del sistema
  TConfiguracionSistema = class(TBaseEntity)
  private
    FClave: string;
    FValor: string;
    FTipoDato: string;
    FDescripcion: string;
    FCategoria: string;
    FEditable: Boolean;
    FVisible: Boolean;
    FUpdatedBy: Integer;
  public
    [MVCNameCase(ncLowerCase)]
    property Clave: string read FClave write FClave;
    [MVCNameCase(ncLowerCase)]
    property Valor: string read FValor write FValor;
    [MVCNameCase(ncLowerCase)]
    property TipoDato: string read FTipoDato write FTipoDato;
    [MVCNameCase(ncLowerCase)]
    property Descripcion: string read FDescripcion write FDescripcion;
    [MVCNameCase(ncLowerCase)]
    property Categoria: string read FCategoria write FCategoria;
    [MVCNameCase(ncLowerCase)]
    property Editable: Boolean read FEditable write FEditable;
    [MVCNameCase(ncLowerCase)]
    property Visible: Boolean read FVisible write FVisible;
    [MVCNameCase(ncLowerCase)]
    property UpdatedBy: Integer read FUpdatedBy write FUpdatedBy;
    
    function GetValorBoolean: Boolean;
    function GetValorInteger: Integer;
    function GetValorFloat: Double;
    function GetValorDateTime: TDateTime;
    function GetValorJSONObject: TJSONObject;
  end;

  // Diccionario multiidioma
  TDiccionario = class(TBaseEntity)
  private
    FCodigo: string;
    FIdioma: string;
    FTexto: string;
    FCategoria: string;
    FDescripcion: string;
    FActivo: Boolean;
  public
    [MVCNameCase(ncLowerCase)]
    property Codigo: string read FCodigo write FCodigo;
    [MVCNameCase(ncLowerCase)]
    property Idioma: string read FIdioma write FIdioma;
    [MVCNameCase(ncLowerCase)]
    property Texto: string read FTexto write FTexto;
    [MVCNameCase(ncLowerCase)]
    property Categoria: string read FCategoria write FCategoria;
    [MVCNameCase(ncLowerCase)]
    property Descripcion: string read FDescripcion write FDescripcion;
    [MVCNameCase(ncLowerCase)]
    property Activo: Boolean read FActivo write FActivo;
  end;

  // Dashboard data
  TDashboardData = class
  private
    FServiciosPorEstado: TJSONArray;
    FServiciosPorChofer: TJSONArray;
    FUrgentesHoy: Integer;
    FTotalServiciosHoy: Integer;
    FTotalCompletadosHoy: Integer;
    FTotalPendientesHoy: Integer;
  public
    [MVCNameCase(ncLowerCase)]
    property ServiciosPorEstado: TJSONArray read FServiciosPorEstado write FServiciosPorEstado;
    [MVCNameCase(ncLowerCase)]
    property ServiciosPorChofer: TJSONArray read FServiciosPorChofer write FServiciosPorChofer;
    [MVCNameCase(ncLowerCase)]
    property UrgentesHoy: Integer read FUrgentesHoy write FUrgentesHoy;
    [MVCNameCase(ncLowerCase)]
    property TotalServiciosHoy: Integer read FTotalServiciosHoy write FTotalServiciosHoy;
    [MVCNameCase(ncLowerCase)]
    property TotalCompletadosHoy: Integer read FTotalCompletadosHoy write FTotalCompletadosHoy;
    [MVCNameCase(ncLowerCase)]
    property TotalPendientesHoy: Integer read FTotalPendientesHoy write FTotalPendientesHoy;
    
    constructor Create;
    destructor Destroy; override;
  end;

function StringToTRolUsuario(const Value: string): TRolUsuario;
function TRolUsuarioToString(const Value: TRolUsuario): string;
function StringToTEstadoServicio(const Value: string): TEstadoServicio;
function TEstadoServicioToString(const Value: TEstadoServicio): string;
function StringToTPrioridadServicio(const Value: string): TPrioridadServicio;
function TPrioridadServicioToString(const Value: TPrioridadServicio): string;

implementation

{ TUsuario }

function TUsuario.GetNombreCompleto: string;
begin
  Result := FNombre + ' ' + FApellidos;
end;

function TUsuario.IsLicenciaValida: Boolean;
begin
  Result := (FFechaCaducidadLicencia > Now) and (not FLicenciaConducir.IsEmpty);
end;

function TUsuario.IsBloqueado: Boolean;
begin
  Result := (FBloqueadoHasta > Now);
end;

{ TServicio }

function TServicio.GetEstadoTexto: string;
begin
  case FEstado of
    esPendiente: Result := 'Pendiente';
    esAsignado: Result := 'Asignado';
    esEnCurso: Result := 'En Curso';
    esCompletado: Result := 'Completado';
    esAnulado: Result := 'Anulado';
    esPospuesto: Result := 'Pospuesto';
    esEnProblema: Result := 'En Problema';
  else
    Result := 'Desconocido';
  end;
end;

function TServicio.GetPrioridadTexto: string;
begin
  case FPrioridad of
    psBaja: Result := 'Baja';
    psMedia: Result := 'Media';
    psAlta: Result := 'Alta';
    psUrgente: Result := 'Urgente';
  else
    Result := 'Desconocida';
  end;
end;

function TServicio.GetTipoServicioTexto: string;
begin
  case FTipoServicio of
    tsTransporte: Result := 'Transporte';
    tsRecogida: Result := 'Recogida';
    tsEntrega: Result := 'Entrega';
    tsCombinado: Result := 'Combinado';
  else
    Result := 'Desconocido';
  end;
end;

function TServicio.GetDiasHastaVencimiento: Integer;
begin
  if FFechaServicio > Date then
    Result := DaysBetween(FFechaServicio, Date)
  else
    Result := 0;
end;

function TServicio.IsUrgente: Boolean;
begin
  Result := (FPrioridad = psUrgente) or 
            (FHoraTope > 0) and (FHoraTope < Time);
end;

{ TServicioAdicional }

function TServicioAdicional.GetTipoServicioAdicionalTexto: string;
begin
  case FTipoServicioAdicional of
    tsaHieloSeco: Result := 'Hielo Seco';
    tsaReembalaje: Result := 'Reembalaje';
    tsaCambioGeles: Result := 'Cambio de Geles';
    tsaDocumentacion: Result := 'Documentación';
    tsaITV: Result := 'ITV';
    tsaMantenimiento: Result := 'Mantenimiento';
    tsaInspeccion: Result := 'Inspección';
    tsaOtro: Result := 'Otro';
  else
    Result := 'Desconocido';
  end;
end;

{ TConfiguracionSistema }

function TConfiguracionSistema.GetValorBoolean: Boolean;
begin
  Result := SameText(FValor, 'true') or SameText(FValor, '1') or SameText(FValor, 'yes');
end;

function TConfiguracionSistema.GetValorInteger: Integer;
begin
  Result := StrToIntDef(FValor, 0);
end;

function TConfiguracionSistema.GetValorFloat: Double;
begin
  Result := StrToFloatDef(FValor, 0);
end;

function TConfiguracionSistema.GetValorDateTime: TDateTime;
begin
  Result := StrToDateTimeDef(FValor, 0);
end;

function TConfiguracionSistema.GetValorJSONObject: TJSONObject;
begin
  Result := TJSONObject.ParseJSONValue(FValor) as TJSONObject;
end;

{ TDashboardData }

constructor TDashboardData.Create;
begin
  inherited;
  FServiciosPorEstado := TJSONArray.Create;
  FServiciosPorChofer := TJSONArray.Create;
end;

destructor TDashboardData.Destroy;
begin
  FreeAndNil(FServiciosPorEstado);
  FreeAndNil(FServiciosPorChofer);
  inherited;
end;

// Funciones de conversión
function StringToTRolUsuario(const Value: string): TRolUsuario;
begin
  if SameText(Value, 'ADMIN') then Result := ruAdmin
  else if SameText(Value, 'RESPONSABLE_ZONA') then Result := ruResponsableZona
  else if SameText(Value, 'CHOFER') then Result := ruChofer
  else if SameText(Value, 'OFICINA') then Result := ruOficina
  else Result := ruChofer;
end;

function TRolUsuarioToString(const Value: TRolUsuario): string;
begin
  case Value of
    ruAdmin: Result := 'ADMIN';
    ruResponsableZona: Result := 'RESPONSABLE_ZONA';
    ruChofer: Result := 'CHOFER';
    ruOficina: Result := 'OFICINA';
  else
    Result := 'CHOFER';
  end;
end;

function StringToTEstadoServicio(const Value: string): TEstadoServicio;
begin
  if SameText(Value, 'PENDIENTE') then Result := esPendiente
  else if SameText(Value, 'ASIGNADO') then Result := esAsignado
  else if SameText(Value, 'EN_CURSO') then Result := esEnCurso
  else if SameText(Value, 'COMPLETADO') then Result := esCompletado
  else if SameText(Value, 'ANULADO') then Result := esAnulado
  else if SameText(Value, 'POSPUESTO') then Result := esPospuesto
  else if SameText(Value, 'EN_PROBLEMA') then Result := esEnProblema
  else Result := esPendiente;
end;

function TEstadoServicioToString(const Value: TEstadoServicio): string;
begin
  case Value of
    esPendiente: Result := 'PENDIENTE';
    esAsignado: Result := 'ASIGNADO';
    esEnCurso: Result := 'EN_CURSO';
    esCompletado: Result := 'COMPLETADO';
    esAnulado: Result := 'ANULADO';
    esPospuesto: Result := 'POSPUESTO';
    esEnProblema: Result := 'EN_PROBLEMA';
  else
    Result := 'PENDIENTE';
  end;
end;

function StringToTPrioridadServicio(const Value: string): TPrioridadServicio;
begin
  if SameText(Value, 'BAJA') then Result := psBaja
  else if SameText(Value, 'MEDIA') then Result := psMedia
  else if SameText(Value, 'ALTA') then Result := psAlta
  else if SameText(Value, 'URGENTE') then Result := psUrgente
  else Result := psMedia;
end;

function TPrioridadServicioToString(const Value: TPrioridadServicio): string;
begin
  case Value of
    psBaja: Result := 'BAJA';
    psMedia: Result := 'MEDIA';
    psAlta: Result := 'ALTA';
    psUrgente: Result := 'URGENTE';
  else
    Result := 'MEDIA';
  end;
end;

end.