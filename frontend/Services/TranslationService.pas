unit TranslationService;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Generics.Collections,
  WEBLib.REST, WEBLib.Storage;

type
  TTranslationCallback = reference to procedure(Success: Boolean);

  TTranslationService = class
  private
    FRESTClient: TWebRESTClient;
    FStorageService: TWebLocalStorageService;
    FCurrentLanguage: string;
    FTranslations: TDictionary<string, string>;
    FDefaultTranslations: TDictionary<string, string>;
    
    procedure LoadDefaultTranslations;
    procedure LoadStoredTranslations;
    procedure StoreTranslations;
    function GetTranslationKey(const Key: string): string;
    
  public
    constructor Create;
    destructor Destroy; override;
    
    // Language management
    procedure SetLanguage(const LanguageCode: string; Callback: TTranslationCallback = nil);
    function GetCurrentLanguage: string;
    function GetAvailableLanguages: TArray<string>;
    
    // Translation methods
    function Translate(const Key: string): string;
    function TranslateFormat(const Key: string; const Args: array of const): string;
    function TranslateWithContext(const Key, Context: string): string;
    
    // Load translations from server
    procedure LoadTranslationsFromServer(const LanguageCode: string; Callback: TTranslationCallback);
    procedure RefreshTranslations(Callback: TTranslationCallback = nil);
    
    // Utility methods
    function HasTranslation(const Key: string): Boolean;
    function GetTranslationCount: Integer;
    procedure ClearTranslations;
    
    // Formatting helpers
    function FormatDate(Date: TDateTime): string;
    function FormatTime(Time: TDateTime): string;
    function FormatDateTime(DateTime: TDateTime): string;
    function FormatCurrency(Amount: Double; Currency: string = 'EUR'): string;
    function FormatNumber(Number: Double): string;
    
  end;

implementation

uses
  System.DateUtils, System.SysConst;

{ TTranslationService }

constructor TTranslationService.Create;
begin
  inherited;
  
  FRESTClient := TWebRESTClient.Create(nil);
  FStorageService := TWebLocalStorageService.Create;
  FTranslations := TDictionary<string, string>.Create;
  FDefaultTranslations := TDictionary<string, string>.Create;
  FCurrentLanguage := 'es'; // Default to Spanish
  
  LoadDefaultTranslations;
  LoadStoredTranslations;
end;

destructor TTranslationService.Destroy;
begin
  FreeAndNil(FTranslations);
  FreeAndNil(FDefaultTranslations);
  FreeAndNil(FRESTClient);
  FreeAndNil(FStorageService);
  
  inherited;
end;

procedure TTranslationService.LoadDefaultTranslations;
begin
  // Spanish translations (default)
  FDefaultTranslations.Clear;
  
  // Common
  FDefaultTranslations.Add('APP_NAME', 'Transport Planner');
  FDefaultTranslations.Add('VERSION', 'v1.0.0');
  FDefaultTranslations.Add('COPYRIGHT', '© 2024 Transport Planner');
  FDefaultTranslations.Add('COMING_SOON', 'Próximamente');
  FDefaultTranslations.Add('FEATURE_COMING_SOON', 'Esta función estará disponible próximamente');
  
  // Menu items
  FDefaultTranslations.Add('MENU_DASHBOARD', 'Panel de Control');
  FDefaultTranslations.Add('MENU_SERVICIOS', 'Servicios');
  FDefaultTranslations.Add('MENU_PLANIFICADOR', 'Planificador');
  FDefaultTranslations.Add('MENU_PLANIFICAR', 'Planificar');
  FDefaultTranslations.Add('MENU_ASIGNAR', 'Asignar');
  FDefaultTranslations.Add('MENU_ADMIN', 'Administración');
  FDefaultTranslations.Add('MENU_USUARIOS', 'Usuarios');
  FDefaultTranslations.Add('MENU_ZONAS', 'Zonas');
  FDefaultTranslations.Add('MENU_CLIENTES', 'Clientes');
  FDefaultTranslations.Add('MENU_CONFIGURACION', 'Configuración');
  FDefaultTranslations.Add('MENU_REPORTES', 'Reportes');
  FDefaultTranslations.Add('MENU_LOGOUT', 'Cerrar Sesión');
  
  // Login
  FDefaultTranslations.Add('LBL_EMAIL', 'Email');
  FDefaultTranslations.Add('LBL_PASSWORD', 'Contraseña');
  FDefaultTranslations.Add('LBL_REMEMBER_ME', 'Recordarme');
  FDefaultTranslations.Add('LBL_LANGUAGE', 'Idioma');
  FDefaultTranslations.Add('BTN_LOGIN', 'Iniciar Sesión');
  FDefaultTranslations.Add('BTN_FORGOT_PASSWORD', '¿Olvidaste tu contraseña?');
  FDefaultTranslations.Add('PH_EMAIL', 'Introduce tu email');
  FDefaultTranslations.Add('PH_PASSWORD', 'Introduce tu contraseña');
  
  // Dashboard
  FDefaultTranslations.Add('DASHBOARD_TITLE', 'Panel de Control');
  FDefaultTranslations.Add('CARD_TOTAL_SERVICIOS', 'Total Servicios');
  FDefaultTranslations.Add('CARD_PENDIENTES', 'Pendientes');
  FDefaultTranslations.Add('CARD_EN_CURSO', 'En Curso');
  FDefaultTranslations.Add('CARD_COMPLETADOS', 'Completados');
  FDefaultTranslations.Add('CARD_URGENTES', 'Urgentes');
  FDefaultTranslations.Add('CARD_HOY', 'Hoy');
  FDefaultTranslations.Add('LBL_RECENT_SERVICES', 'Servicios Recientes');
  FDefaultTranslations.Add('LBL_QUICK_ACTIONS', 'Acciones Rápidas');
  FDefaultTranslations.Add('BTN_NEW_SERVICE', 'Nuevo Servicio');
  FDefaultTranslations.Add('BTN_PLANIFICAR', 'Planificar');
  FDefaultTranslations.Add('BTN_VIEW_MAP', 'Ver Mapa');
  FDefaultTranslations.Add('CHART_SERVICIOS_ESTADO', 'Servicios por Estado');
  
  // Services
  FDefaultTranslations.Add('SERVICIOS_TITLE', 'Gestión de Servicios');
  FDefaultTranslations.Add('BTN_NUEVO', 'Nuevo');
  FDefaultTranslations.Add('BTN_FILTRAR', 'Filtrar');
  FDefaultTranslations.Add('BTN_EXPORTAR', 'Exportar');
  FDefaultTranslations.Add('BTN_ASIGNAR', 'Asignar');
  FDefaultTranslations.Add('BTN_CAMBIAR_ESTADO', 'Cambiar Estado');
  FDefaultTranslations.Add('BTN_EDITAR', 'Editar');
  FDefaultTranslations.Add('BTN_ELIMINAR', 'Eliminar');
  FDefaultTranslations.Add('BTN_VER_TRACKING', 'Ver Tracking');
  FDefaultTranslations.Add('SERVICE_DETAILS', 'Detalles del Servicio');
  FDefaultTranslations.Add('STATUS_UPDATED_SUCCESS', 'Estado actualizado correctamente');
  FDefaultTranslations.Add('STATUS_UPDATE_ERROR', 'Error al actualizar el estado');
 FDefaultTranslations.Add('SERVICE_DELETED_SUCCESS', 'Servicio eliminado correctamente');
  FDefaultTranslations.Add('SERVICE_DELETE_ERROR', 'Error al eliminar el servicio');
  FDefaultTranslations.Add('CONFIRM_DELETE_SERVICE', '¿Está seguro de eliminar este servicio?');
  
  // Labels
  FDefaultTranslations.Add('LBL_CODIGO', 'Código');
  FDefaultTranslations.Add('LBL_CLIENTE', 'Cliente');
  FDefaultTranslations.Add('LBL_ESTADO', 'Estado');
  FDefaultTranslations.Add('LBL_PRIORIDAD', 'Prioridad');
  FDefaultTranslations.Add('LBL_FECHA', 'Fecha');
  FDefaultTranslations.Add('LBL_CHOFER', 'Chofer');
  FDefaultTranslations.Add('LBL_ORIGEN', 'Origen');
  FDefaultTranslations.Add('LBL_DESTINO', 'Destino');
  FDefaultTranslations.Add('LBL_MERCANCIA', 'Mercancía');
  FDefaultTranslations.Add('LBL_OF', 'de');
  FDefaultTranslations.Add('LBL_VERSION', 'Versión');
  
  // Estados
  FDefaultTranslations.Add('ESTADO_PENDIENTE', 'Pendiente');
  FDefaultTranslations.Add('ESTADO_ASIGNADO', 'Asignado');
  FDefaultTranslations.Add('ESTADO_EN_CURSO', 'En Curso');
  FDefaultTranslations.Add('ESTADO_COMPLETADO', 'Completado');
  FDefaultTranslations.Add('ESTADO_ANULADO', 'Anulado');
  FDefaultTranslations.Add('ESTADO_POSPUESTO', 'Pospuesto');
  FDefaultTranslations.Add('ESTADO_EN_PROBLEMA', 'En Problema');
  
  // Prioridades
  FDefaultTranslations.Add('PRIORIDAD_BAJA', 'Baja');
  FDefaultTranslations.Add('PRIORIDAD_MEDIA', 'Media');
  FDefaultTranslations.Add('PRIORIDAD_ALTA', 'Alta');
  FDefaultTranslations.Add('PRIORIDAD_URGENTE', 'Urgente');
  
  // Roles
  FDefaultTranslations.Add('ROL_ADMIN', 'Administrador');
  FDefaultTranslations.Add('ROL_RESPONSABLE_ZONA', 'Responsable de Zona');
  FDefaultTranslations.Add('ROL_CHOFER', 'Chofer');
  FDefaultTranslations.Add('ROL_OFICINA', 'Oficina');
  
  // Filters
  FDefaultTranslations.Add('FILTER_ALL', 'Todos');
  
  // Grid columns
  FDefaultTranslations.Add('COL_CODIGO', 'Código');
  FDefaultTranslations.Add('COL_CLIENTE', 'Cliente');
  FDefaultTranslations.Add('COL_ESTADO', 'Estado');
  FDefaultTranslations.Add('COL_FECHA', 'Fecha');
  FDefaultTranslations.Add('COL_PRIORIDAD', 'Prioridad');
  
  // Messages
  FDefaultTranslations.Add('CONFIRM_LOGOUT', '¿Está seguro de cerrar sesión?');
  FDefaultTranslations.Add('SESSION_EXPIRED', 'Su sesión ha expirado. Por favor, inicie sesión nuevamente.');
  FDefaultTranslations.Add('UNAUTHORIZED', 'No tiene permisos para acceder a esta sección');
  FDefaultTranslations.Add('ERROR_ACCESS_DENIED', 'Acceso denegado');
  
  // Errors
  FDefaultTranslations.Add('ERROR_EMAIL_REQUIRED', 'El email es requerido');
  FDefaultTranslations.Add('ERROR_PASSWORD_REQUIRED', 'La contraseña es requerida');
  FDefaultTranslations.Add('ERROR_INVALID_EMAIL', 'Email inválido');
  FDefaultTranslations.Add('ERROR_PASSWORD_TOO_SHORT', 'La contraseña debe tener al menos 6 caracteres');
  FDefaultTranslations.Add('ERROR_EMAIL_REQUIRED_FOR_RESET', 'Por favor, introduzca su email para restablecer la contraseña');
  FDefaultTranslations.Add('LOGIN_IN_PROGRESS', 'Iniciando sesión...');
  FDefaultTranslations.Add('LOGIN_SUCCESS', 'Sesión iniciada correctamente');
  
  // Catalan translations
  FDefaultTranslations.Add('ca', 'APP_NAME', 'Transport Planner');
  FDefaultTranslations.Add('ca', 'MENU_DASHBOARD', 'Panell de Control');
  FDefaultTranslations.Add('ca', 'MENU_SERVICIOS', 'Serveis');
  FDefaultTranslations.Add('ca', 'MENU_PLANIFICADOR', 'Planificador');
  FDefaultTranslations.Add('ca', 'MENU_ADMIN', 'Administració');
  FDefaultTranslations.Add('ca', 'MENU_CONFIGURACION', 'Configuració');
  FDefaultTranslations.Add('ca', 'MENU_LOGOUT', 'Tancar Sessió');
  FDefaultTranslations.Add('ca', 'BTN_LOGIN', 'Iniciar Sessió');
  FDefaultTranslations.Add('ca', 'LBL_EMAIL', 'Email');
  FDefaultTranslations.Add('ca', 'LBL_PASSWORD', 'Contrasenya');
  FDefaultTranslations.Add('ca', 'ESTADO_PENDIENTE', 'Pendent');
  FDefaultTranslations.Add('ca', 'ESTADO_ASIGNADO', 'Assignat');
  FDefaultTranslations.Add('ca', 'ESTADO_EN_CURSO', 'En Curs');
  FDefaultTranslations.Add('ca', 'ESTADO_COMPLETADO', 'Completat');
  FDefaultTranslations.Add('ca', 'PRIORIDAD_BAJA', 'Baixa');
  FDefaultTranslations.Add('ca', 'PRIORIDAD_MEDIA', 'Mitjana');
  FDefaultTranslations.Add('ca', 'PRIORIDAD_ALTA', 'Alta');
  FDefaultTranslations.Add('ca', 'PRIORIDAD_URGENTE', 'Urgent');
  
  // English translations
  FDefaultTranslations.Add('en', 'APP_NAME', 'Transport Planner');
  FDefaultTranslations.Add('en', 'MENU_DASHBOARD', 'Dashboard');
  FDefaultTranslations.Add('en', 'MENU_SERVICIOS', 'Services');
  FDefaultTranslations.Add('en', 'MENU_PLANIFICADOR', 'Planner');
  FDefaultTranslations.Add('en', 'MENU_ADMIN', 'Administration');
  FDefaultTranslations.Add('en', 'MENU_CONFIGURACION', 'Configuration');
  FDefaultTranslations.Add('en', 'MENU_LOGOUT', 'Logout');
  FDefaultTranslations.Add('en', 'BTN_LOGIN', 'Login');
  FDefaultTranslations.Add('en', 'LBL_EMAIL', 'Email');
  FDefaultTranslations.Add('en', 'LBL_PASSWORD', 'Password');
  FDefaultTranslations.Add('en', 'ESTADO_PENDIENTE', 'Pending');
  FDefaultTranslations.Add('en', 'ESTADO_ASIGNADO', 'Assigned');
  FDefaultTranslations.Add('en', 'ESTADO_EN_CURSO', 'In Progress');
  FDefaultTranslations.Add('en', 'ESTADO_COMPLETADO', 'Completed');
  FDefaultTranslations.Add('en', 'PRIORIDAD_BAJA', 'Low');
  FDefaultTranslations.Add('en', 'PRIORIDAD_MEDIA', 'Medium');
  FDefaultTranslations.Add('en', 'PRIORIDAD_ALTA', 'High');
  FDefaultTranslations.Add('en', 'PRIORIDAD_URGENTE', 'Urgent');
end;

procedure TTranslationService.LoadStoredTranslations;
var
  LTranslationsStr: string;
  LTranslationsJSON: TJSONObject;
begin
  LTranslationsStr := FStorageService.GetValue('translations_' + FCurrentLanguage, '');
  
  if not LTranslationsStr.IsEmpty then
  begin
    try
      LTranslationsJSON := TJSONObject.ParseJSONValue(LTranslationsStr) as TJSONObject;
      try
        if Assigned(LTranslationsJSON) then
        begin
          FTranslations.Clear;
          
          for var LPair in LTranslationsJSON do
          begin
            FTranslations.AddOrSetValue(LPair.JsonString.Value, LPair.JsonValue.Value);
          end;
        end;
      finally
        LTranslationsJSON.Free;
      end;
    except
      // Ignore errors loading stored translations
    end;
  end;
end;

procedure TTranslationService.StoreTranslations;
var
  LTranslationsJSON: TJSONObject;
begin
  LTranslationsJSON := TJSONObject.Create;
  try
    for var LPair in FTranslations do
    begin
      LTranslationsJSON.AddPair(LPair.Key, LPair.Value);
    end;
    
    FStorageService.SetValue('translations_' + FCurrentLanguage, LTranslationsJSON.ToJSON);
  finally
    LTranslationsJSON.Free;
  end;
end;

procedure TTranslationService.SetLanguage(const LanguageCode: string; Callback: TTranslationCallback);
begin
  if FCurrentLanguage = LanguageCode then
  begin
    if Assigned(Callback) then
    begin
      Callback(True);
    end;
    Exit;
  end;
  
  FCurrentLanguage := LanguageCode;
  
  // Clear current translations
  FTranslations.Clear;
  
  // Load translations from server
  LoadTranslationsFromServer(LanguageCode, 
    procedure(Success: Boolean)
    begin
      if not Success then
      begin
        // Fall back to stored translations
        LoadStoredTranslations;
      end;
      
      if Assigned(Callback) then
      begin
        Callback(True);
      end;
    end
  );
end;

function TTranslationService.GetCurrentLanguage: string;
begin
  Result := FCurrentLanguage;
end;

function TTranslationService.GetAvailableLanguages: TArray<string>;
begin
  Result := ['es', 'ca', 'en'];
end;

function TTranslationService.Translate(const Key: string): string;
var
  LFullKey: string;
begin
  // Try exact match first
  if FTranslations.TryGetValue(Key, Result) then
    Exit;
  
  // Try with language prefix
  LFullKey := FCurrentLanguage + '.' + Key;
  if FTranslations.TryGetValue(LFullKey, Result) then
    Exit;
  
  // Try default translations
  if FDefaultTranslations.TryGetValue(Key, Result) then
    Exit;
  
  // Try default translations with language prefix
  if FDefaultTranslations.TryGetValue(LFullKey, Result) then
    Exit;
  
  // Return key if not found
  Result := Key;
end;

function TTranslationService.TranslateFormat(const Key: string; const Args: array of const): string;
var
  LTranslation: string;
begin
  LTranslation := Translate(Key);
  
  try
    Result := Format(LTranslation, Args);
  except
    // If formatting fails, return the original translation
    Result := LTranslation;
  end;
end;

function TTranslationService.TranslateWithContext(const Key, Context: string): string;
var
  LContextKey: string;
begin
  // Try context-specific translation first
  LContextKey := Key + '_' + Context;
  Result := Translate(LContextKey);
  
  // If not found, return general translation
  if Result = LContextKey then
    Result := Translate(Key);
end;

procedure TTranslationService.LoadTranslationsFromServer(const LanguageCode: string; Callback: TTranslationCallback);
var
  LHeaders: TStringList;
begin
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Accept-Language'] := LanguageCode;
      
      FRESTClient.Get(
        '/api/translations',
        LHeaders,
        procedure(Response: string)
        begin
          try
            var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
            try
              if Assigned(LResponse) and LResponse.GetValue<Boolean>('success', False) then
              begin
                var LTranslations := LResponse.GetValue<TJSONObject>('data', nil);
                if Assigned(LTranslations) then
                begin
                  FTranslations.Clear;
                  
                  for var LPair in LTranslations do
                  begin
                    FTranslations.AddOrSetValue(LPair.JsonString.Value, LPair.JsonValue.Value);
                  end;
                  
                  StoreTranslations;
                  
                  if Assigned(Callback) then
                  begin
                    Callback(True);
                  end;
                end
                else
                begin
                  if Assigned(Callback) then
                  begin
                    Callback(False);
                  end;
                end;
              end
              else
              begin
                if Assigned(Callback) then
                begin
                  Callback(False);
                end;
              end;
            finally
              LResponse.Free;
            end;
          except
            on E: Exception do
            begin
              if Assigned(Callback) then
              begin
                Callback(False);
              end;
            end;
          end;
        end,
        procedure(Error: string)
        begin
          if Assigned(Callback) then
          begin
            Callback(False);
          end;
        end
      );
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(Callback) then
      begin
        Callback(False);
      end;
    end;
  end;
end;

procedure TTranslationService.RefreshTranslations(Callback: TTranslationCallback);
begin
  LoadTranslationsFromServer(FCurrentLanguage, Callback);
end;

function TTranslationService.HasTranslation(const Key: string): Boolean;
begin
  Result := FTranslations.ContainsKey(Key) or FDefaultTranslations.ContainsKey(Key);
end;

function TTranslationService.GetTranslationCount: Integer;
begin
  Result := FTranslations.Count;
end;

procedure TTranslationService.ClearTranslations;
begin
  FTranslations.Clear;
  FStorageService.RemoveValue('translations_' + FCurrentLanguage);
end;

function TTranslationService.FormatDate(Date: TDateTime): string;
begin
  case FCurrentLanguage of
    'es': Result := FormatDateTime('dd/mm/yyyy', Date);
    'ca': Result := FormatDateTime('dd/mm/yyyy', Date);
    'en': Result := FormatDateTime('mm/dd/yyyy', Date);
  else
    Result := DateToStr(Date);
  end;
end;

function TTranslationService.FormatTime(Time: TDateTime): string;
begin
  case FCurrentLanguage of
    'es': Result := FormatDateTime('hh:nn', Time);
    'ca': Result := FormatDateTime('hh:nn', Time);
    'en': Result := FormatDateTime('hh:nn AM/PM', Time);
  else
    Result := TimeToStr(Time);
  end;
end;

function TTranslationService.FormatDateTime(DateTime: TDateTime): string;
begin
  case FCurrentLanguage of
    'es': Result := FormatDateTime('dd/mm/yyyy hh:nn', DateTime);
    'ca': Result := FormatDateTime('dd/mm/yyyy hh:nn', DateTime);
    'en': Result := FormatDateTime('mm/dd/yyyy hh:nn AM/PM', DateTime);
  else
    Result := DateTimeToStr(DateTime);
  end;
end;

function TTranslationService.FormatCurrency(Amount: Double; Currency: string): string;
begin
  case FCurrentLanguage of
    'es', 'ca': 
      begin
        if Currency = 'EUR' then
          Result := Format('%.2f €', [Amount])
        else
          Result := Format('%.2f %s', [Amount, Currency]);
      end;
    'en':
      begin
        if Currency = 'EUR' then
          Result := Format('€%.2f', [Amount])
        else
          Result := Format('%s%.2f', [Currency, Amount]);
      end;
  else
    Result := Format('%.2f %s', [Amount, Currency]);
  end;
end;

function TTranslationService.FormatNumber(Number: Double): string;
begin
  case FCurrentLanguage of
    'es', 'ca':
      begin
        Result := FormatFloat('#,##0.00', Number);
        // Replace decimal separator
        Result := StringReplace(Result, '.', ',', [rfReplaceAll]);
      end;
    'en':
      begin
        Result := FormatFloat('#,##0.00', Number);
      end;
  else
    Result := FloatToStr(Number);
  end;
end;

end.