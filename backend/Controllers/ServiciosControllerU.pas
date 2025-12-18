unit ServiciosControllerU;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Generics.Collections,
  MVCFramework, MVCFramework.Commons, MVCFramework.Serializer.Commons,
  EntitiesU, ServiciosServiceU, CommonsU;

type
  [MVCPath('/api/servicios')]
  TServiciosController = class(TMVCController)
  private
    FServiciosService: TServiciosService;
  protected
    procedure OnBeforeAction(Context: TWebContext; const AActionName: string; var AHandled: Boolean); override;
  public
    constructor Create; override;
    destructor Destroy; override;
    
    // Obtener lista de servicios con filtros
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServicios;
    
    // Obtener servicio por ID
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServicioByID(ID: Integer);
    
    // Crear nuevo servicio
    [MVCPath]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CreateServicio;
    
    // Actualizar servicio
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateServicio(ID: Integer);
    
    // Eliminar servicio (soft delete)
    [MVCPath('/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    [MVCAuthenticate]
    procedure DeleteServicio(ID: Integer);
    
    // Asignar servicio a chofer
    [MVCPath('/($ID)/asignar')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure AsignarServicio(ID: Integer);
    
    // Cambiar estado de servicio
    [MVCPath('/($ID)/estado')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure CambiarEstado(ID: Integer);
    
    // Obtener servicios por estado
    [MVCPath('/estado/($ESTADO)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServiciosByEstado(ESTADO: string);
    
    // Obtener servicios por chofer
    [MVCPath('/chofer/($CHOFER_ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServiciosByChofer(CHOFER_ID: Integer);
    
    // Obtener servicios por zona
    [MVCPath('/zona/($ZONA_ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServiciosByZona(ZONA_ID: Integer);
    
    // Obtener servicios urgentes
    [MVCPath('/urgentes')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServiciosUrgentes;
    
    // Obtener eventos de trazabilidad de un servicio
    [MVCPath('/($ID)/eventos')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetEventosServicio(ID: Integer);
    
    // Agregar evento de trazabilidad
    [MVCPath('/($ID)/eventos')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure AddEventoServicio(ID: Integer);
    
    // Obtener servicios con filtros avanzados
    [MVCPath('/filtros')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetServiciosConFiltros;
    
    // Planificar servicio (Caso de Uso 1)
    [MVCPath('/planificar')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure PlanificarServicio;
    
    // Reasignar servicio
    [MVCPath('/($ID)/reasignar')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure ReasignarServicio(ID: Integer);
    
    // Obtener estadísticas de servicios
    [MVCPath('/estadisticas')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetEstadisticas;
  end;

implementation

uses
  System.DateUtils, System.NetConsts;

{ TServiciosController }

constructor TServiciosController.Create;
begin
  inherited;
  FServiciosService := TServiciosService.Create;
end;

destructor TServiciosController.Destroy;
begin
  FreeAndNil(FServiciosService);
  inherited;
end;

procedure TServiciosController.OnBeforeAction(Context: TWebContext; const AActionName: string; var AHandled: Boolean);
begin
  inherited;
  // Configurar CORS
  Context.Response.SetCustomHeader('Access-Control-Allow-Origin', '*');
  Context.Response.SetCustomHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  Context.Response.SetCustomHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With');
  
  if Context.Request.HTTPMethod = 'OPTIONS' then
  begin
    AHandled := True;
    Render(HTTP_STATUS.OK);
  end;
end;

procedure TServiciosController.GetServicios;
var
  LPage, LPageSize: Integer;
  LEstado, LPrioridad, LOrden: string;
  LServicios: TJSONArray;
  LTotal: Integer;
begin
  try
    // Obtener parámetros de paginación y filtros
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    LEstado := Context.Request.Params['estado'];
    LPrioridad := Context.Request.Params['prioridad'];
    LOrden := Context.Request.Params['orden'];
    
    // Validar paginación
    if LPage < 1 then LPage := 1;
    if LPageSize < 1 then LPageSize := 50;
    if LPageSize > 1000 then LPageSize := 1000;
    
    // Obtener servicios
    LServicios := FServiciosService.GetServicios(LPage, LPageSize, LEstado, LPrioridad, LOrden, LTotal);
    try
      // Preparar respuesta con paginación
      Render(
        TJSONObject.Create
          .AddPair('data', LServicios)
          .AddPair('pagination', 
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
      
    finally
      LServicios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetServicioByID(ID: Integer);
var
  LServicio: TJSONObject;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LServicio := FServiciosService.GetServicioByID(ID);
    try
      if Assigned(LServicio) then
      begin
        Render(LServicio, HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Servicio no encontrado'), HTTP_STATUS.NotFound);
      end;
    finally
      if Assigned(LServicio) then
        LServicio.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.CreateServicio;
var
  LJSON: TJSONObject;
  LServicio: TServicio;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Crear entidad servicio
      LServicio := TServicio.Create;
      try
        // Mapear datos del JSON a la entidad
        LServicio.Codigo := LJSON.GetValue<string>('codigo', '');
        LServicio.TipoServicio := StringToTTipoServicio(LJSON.GetValue<string>('tipo_servicio', 'TRANSPORTE'));
        LServicio.ClienteID := LJSON.GetValue<Integer>('cliente_id', 0);
        LServicio.ZonaID := LJSON.GetValue<Integer>('zona_id', 0);
        LServicio.FechaServicio := ISO8601ToDate(LJSON.GetValue<string>('fecha_servicio', ''));
        LServicio.HoraInicio := StrToTime(LJSON.GetValue<string>('hora_inicio', '00:00'));
        LServicio.HoraFin := StrToTime(LJSON.GetValue<string>('hora_fin', '23:59'));
        LServicio.HoraTope := StrToTime(LJSON.GetValue<string>('hora_tope', '23:59'));
        LServicio.Prioridad := StringToTPrioridadServicio(LJSON.GetValue<string>('prioridad', 'MEDIA'));
        LServicio.DireccionOrigen := LJSON.GetValue<string>('direccion_origen', '');
        LServicio.DireccionDestino := LJSON.GetValue<string>('direccion_destino', '');
        LServicio.ContactoOrigen := LJSON.GetValue<string>('contacto_origen', '');
        LServicio.ContactoDestino := LJSON.GetValue<string>('contacto_destino', '');
        LServicio.TelefonoOrigen := LJSON.GetValue<string>('telefono_origen', '');
        LServicio.TelefonoDestino := LJSON.GetValue<string>('telefono_destino', '');
        LServicio.MercanciaTipo := LJSON.GetValue<string>('mercancia_tipo', '');
        LServicio.MercanciaPeso := LJSON.GetValue<Double>('mercancia_peso', 0);
        LServicio.MercanciaVolumen := LJSON.GetValue<Double>('mercancia_volumen', 0);
        LServicio.MercanciaRefrigerada := LJSON.GetValue<Boolean>('mercancia_refrigerada', False);
        LServicio.ValorMercancia := LJSON.GetValue<Currency>('valor_mercancia', 0);
        LServicio.NotasAsignacion := LJSON.GetValue<string>('notas', '');
        LServicio.CreadoPor := LUsuarioID;
        
        // Validar datos requeridos
        if LServicio.Codigo.IsEmpty or (LServicio.ClienteID = 0) then
        begin
          Render(TJSONObject.Create.AddPair('error', 'Código y cliente son requeridos'), HTTP_STATUS.BadRequest);
          Exit;
        end;
        
        // Crear servicio
        LResult := FServiciosService.CreateServicio(LServicio);
        try
          Render(LResult, HTTP_STATUS.Created);
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LServicio.Free;
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.UpdateServicio(ID: Integer);
var
  LJSON: TJSONObject;
  LServicio: TServicio;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Crear entidad servicio con los datos a actualizar
      LServicio := TServicio.Create;
      try
        LServicio.ID := ID;
        LServicio.Version := LJSON.GetValue<Integer>('version', 1);
        
        // Solo actualizar campos proporcionados
        if LJSON.GetValue('codigo') <> nil then
          LServicio.Codigo := LJSON.GetValue<string>('codigo');
        if LJSON.GetValue('tipo_servicio') <> nil then
          LServicio.TipoServicio := StringToTTipoServicio(LJSON.GetValue<string>('tipo_servicio'));
        if LJSON.GetValue('cliente_id') <> nil then
          LServicio.ClienteID := LJSON.GetValue<Integer>('cliente_id');
        if LJSON.GetValue('zona_id') <> nil then
          LServicio.ZonaID := LJSON.GetValue<Integer>('zona_id');
        if LJSON.GetValue('fecha_servicio') <> nil then
          LServicio.FechaServicio := ISO8601ToDate(LJSON.GetValue<string>('fecha_servicio'));
        if LJSON.GetValue('hora_inicio') <> nil then
          LServicio.HoraInicio := StrToTime(LJSON.GetValue<string>('hora_inicio'));
        if LJSON.GetValue('hora_fin') <> nil then
          LServicio.HoraFin := StrToTime(LJSON.GetValue<string>('hora_fin'));
        if LJSON.GetValue('hora_tope') <> nil then
          LServicio.HoraTope := StrToTime(LJSON.GetValue<string>('hora_tope'));
        if LJSON.GetValue('prioridad') <> nil then
          LServicio.Prioridad := StringToTPrioridadServicio(LJSON.GetValue<string>('prioridad'));
        if LJSON.GetValue('direccion_origen') <> nil then
          LServicio.DireccionOrigen := LJSON.GetValue<string>('direccion_origen');
        if LJSON.GetValue('direccion_destino') <> nil then
          LServicio.DireccionDestino := LJSON.GetValue<string>('direccion_destino');
        if LJSON.GetValue('contacto_origen') <> nil then
          LServicio.ContactoOrigen := LJSON.GetValue<string>('contacto_origen');
        if LJSON.GetValue('contacto_destino') <> nil then
          LServicio.ContactoDestino := LJSON.GetValue<string>('contacto_destino');
        if LJSON.GetValue('telefono_origen') <> nil then
          LServicio.TelefonoOrigen := LJSON.GetValue<string>('telefono_origen');
        if LJSON.GetValue('telefono_destino') <> nil then
          LServicio.TelefonoDestino := LJSON.GetValue<string>('telefono_destino');
        if LJSON.GetValue('mercancia_tipo') <> nil then
          LServicio.MercanciaTipo := LJSON.GetValue<string>('mercancia_tipo');
        if LJSON.GetValue('mercancia_peso') <> nil then
          LServicio.MercanciaPeso := LJSON.GetValue<Double>('mercancia_peso');
        if LJSON.GetValue('mercancia_volumen') <> nil then
          LServicio.MercanciaVolumen := LJSON.GetValue<Double>('mercancia_volumen');
        if LJSON.GetValue('mercancia_refrigerada') <> nil then
          LServicio.MercanciaRefrigerada := LJSON.GetValue<Boolean>('mercancia_refrigerada');
        if LJSON.GetValue('valor_mercancia') <> nil then
          LServicio.ValorMercancia := LJSON.GetValue<Currency>('valor_mercancia');
        if LJSON.GetValue('notas') <> nil then
          LServicio.NotasAsignacion := LJSON.GetValue<string>('notas');
        
        LServicio.ActualizadoPor := LUsuarioID;
        
        // Actualizar servicio
        LResult := FServiciosService.UpdateServicio(LServicio);
        try
          if Assigned(LResult) then
          begin
            Render(LResult, HTTP_STATUS.OK);
          end
          else
          begin
            Render(TJSONObject.Create.AddPair('error', 'Servicio no encontrado o error al actualizar'), HTTP_STATUS.NotFound);
          end;
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LServicio.Free;
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.DeleteServicio(ID: Integer);
var
  LUsuarioID: Integer;
  LSuccess: Boolean;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    // Obtener ID del usuario del token
    LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
    if LUsuarioID = 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
      Exit;
    end;
    
    // Eliminar servicio (soft delete)
    LSuccess := FServiciosService.DeleteServicio(ID, LUsuarioID);
    
    if LSuccess then
    begin
      Render(TJSONObject.Create.AddPair('message', 'Servicio eliminado correctamente'), HTTP_STATUS.OK);
    end
    else
    begin
      Render(TJSONObject.Create.AddPair('error', 'Servicio no encontrado'), HTTP_STATUS.NotFound);
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.AsignarServicio(ID: Integer);
var
  LJSON: TJSONObject;
  LUsuarioID, LChoferID: Integer;
  LNotas: string;
  LSuccess: Boolean;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token (responsable)
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Obtener datos de asignación
      LChoferID := LJSON.GetValue<Integer>('chofer_id', 0);
      LNotas := LJSON.GetValue<string>('notas', '');
      
      if LChoferID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Chofer requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Asignar servicio
      LSuccess := FServiciosService.AsignarServicio(ID, LChoferID, LUsuarioID, LNotas);
      
      if LSuccess then
      begin
        Render(TJSONObject.Create.AddPair('message', 'Servicio asignado correctamente'), HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Error al asignar servicio'), HTTP_STATUS.BadRequest);
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.CambiarEstado(ID: Integer);
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LNuevoEstado, LNotas: string;
  LLatitud, LLongitud: Double;
  LSuccess: Boolean;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Obtener datos
      LNuevoEstado := LJSON.GetValue<string>('estado', '');
      LNotas := LJSON.GetValue<string>('notas', '');
      LLatitud := LJSON.GetValue<Double>('latitud', 0);
      LLongitud := LJSON.GetValue<Double>('longitud', 0);
      
      if LNuevoEstado.IsEmpty then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Estado requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Cambiar estado
      LSuccess := FServiciosService.CambiarEstado(ID, LNuevoEstado, LUsuarioID, LNotas, LLatitud, LLongitud);
      
      if LSuccess then
      begin
        Render(TJSONObject.Create.AddPair('message', 'Estado cambiado correctamente'), HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Error al cambiar estado'), HTTP_STATUS.BadRequest);
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetServiciosByEstado(ESTADO: string);
var
  LServicios: TJSONArray;
begin
  try
    if ESTADO.IsEmpty then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Estado requerido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LServicios := FServiciosService.GetServiciosByEstado(ESTADO);
    try
      Render(
        TJSONObject.Create
          .AddPair('estado', ESTADO)
          .AddPair('data', LServicios)
          .AddPair('total', TJSONNumber.Create(LServicios.Count))
      );
    finally
      LServicios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetServiciosByChofer(CHOFER_ID: Integer);
var
  LServicios: TJSONArray;
begin
  try
    if CHOFER_ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID de chofer inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LServicios := FServiciosService.GetServiciosByChofer(CHOFER_ID);
    try
      Render(
        TJSONObject.Create
          .AddPair('chofer_id', TJSONNumber.Create(CHOFER_ID))
          .AddPair('data', LServicios)
          .AddPair('total', TJSONNumber.Create(LServicios.Count))
      );
    finally
      LServicios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetServiciosByZona(ZONA_ID: Integer);
var
  LServicios: TJSONArray;
begin
  try
    if ZONA_ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID de zona inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LServicios := FServiciosService.GetServiciosByZona(ZONA_ID);
    try
      Render(
        TJSONObject.Create
          .AddPair('zona_id', TJSONNumber.Create(ZONA_ID))
          .AddPair('data', LServicios)
          .AddPair('total', TJSONNumber.Create(LServicios.Count))
      );
    finally
      LServicios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetServiciosUrgentes;
var
  LServicios: TJSONArray;
begin
  try
    LServicios := FServiciosService.GetServiciosUrgentes;
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LServicios)
          .AddPair('total', TJSONNumber.Create(LServicios.Count))
      );
    finally
      LServicios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetEventosServicio(ID: Integer);
var
  LEventos: TJSONArray;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LEventos := FServiciosService.GetEventosServicio(ID);
    try
      Render(
        TJSONObject.Create
          .AddPair('servicio_id', TJSONNumber.Create(ID))
          .AddPair('eventos', LEventos)
      );
    finally
      LEventos.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.AddEventoServicio(ID: Integer);
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LTipoEvento, LNotas: string;
  LLatitud, LLongitud: Double;
  LDatosAdicionales: TJSONObject;
  LSuccess: Boolean;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Obtener datos del evento
      LTipoEvento := LJSON.GetValue<string>('tipo_evento', '');
      LNotas := LJSON.GetValue<string>('notas', '');
      LLatitud := LJSON.GetValue<Double>('latitud', 0);
      LLongitud := LJSON.GetValue<Double>('longitud', 0);
      LDatosAdicionales := LJSON.GetValue<TJSONObject>('datos_adicionales', nil);
      
      if LTipoEvento.IsEmpty then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Tipo de evento requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Agregar evento
      LSuccess := FServiciosService.AddEventoServicio(ID, LTipoEvento, LUsuarioID, LNotas, 
                                                     LLatitud, LLongitud, LDatosAdicionales);
      
      if LSuccess then
      begin
        Render(TJSONObject.Create.AddPair('message', 'Evento agregado correctamente'), HTTP_STATUS.Created);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Error al agregar evento'), HTTP_STATUS.BadRequest);
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetServiciosConFiltros;
var
  LEstado, LPrioridad, LFechaInicio, LFechaFin, LCliente, LChofer, LOrden: string;
  LPage, LPageSize: Integer;
  LServicios: TJSONArray;
  LTotal: Integer;
begin
  try
    // Obtener parámetros de filtros
    LEstado := Context.Request.Params['estado'];
    LPrioridad := Context.Request.Params['prioridad'];
    LFechaInicio := Context.Request.Params['fecha_inicio'];
    LFechaFin := Context.Request.Params['fecha_fin'];
    LCliente := Context.Request.Params['cliente_id'];
    LChofer := Context.Request.Params['chofer_id'];
    LOrden := Context.Request.Params['orden'];
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    
    // Validar paginación
    if LPage < 1 then LPage := 1;
    if LPageSize < 1 then LPageSize := 50;
    if LPageSize > 1000 then LPageSize := 1000;
    
    // Obtener servicios con filtros
    LServicios := FServiciosService.GetServiciosConFiltros(
      LEstado, LPrioridad, LFechaInicio, LFechaFin, LCliente, LChofer, LOrden,
      LPage, LPageSize, LTotal
    );
    try
      // Preparar respuesta
      Render(
        TJSONObject.Create
          .AddPair('data', LServicios)
          .AddPair('filters',
            TJSONObject.Create
              .AddPair('estado', LEstado)
              .AddPair('prioridad', LPrioridad)
              .AddPair('fecha_inicio', LFechaInicio)
              .AddPair('fecha_fin', LFechaFin)
              .AddPair('cliente_id', LCliente)
              .AddPair('chofer_id', LChofer)
          )
          .AddPair('pagination',
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
    finally
      LServicios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.PlanificarServicio;
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LServicios: TJSONArray;
  LChoferID: Integer;
  LNotas: string;
  LIDs: TList<Integer>;
  i: Integer;
  LID: Integer;
  LSuccess: Boolean;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token (responsable)
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Obtener datos de planificación
      LServicios := LJSON.GetValue<TJSONArray>('servicio_ids', nil);
      LChoferID := LJSON.GetValue<Integer>('chofer_id', 0);
      LNotas := LJSON.GetValue<string>('notas', '');
      
      if not Assigned(LServicios) or (LServicios.Count = 0) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Servicios requeridos'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      if LChoferID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Chofer requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Crear lista de IDs
      LIDs := TList<Integer>.Create;
      try
        for i := 0 to LServicios.Count - 1 do
        begin
          if LServicios.Items[i].TryGetValue<Integer>(LID) then
            LIDs.Add(LID);
        end;
        
        // Planificar servicios (asignar en lote)
        LSuccess := FServiciosService.PlanificarServicios(LIDs, LChoferID, LUsuarioID, LNotas);
        
        if LSuccess then
        begin
          Render(TJSONObject.Create.AddPair('message', 'Servicios planificados correctamente')
                                    .AddPair('asignados', TJSONNumber.Create(LIDs.Count)), HTTP_STATUS.OK);
        end
        else
        begin
          Render(TJSONObject.Create.AddPair('error', 'Error al planificar servicios'), HTTP_STATUS.BadRequest);
        end;
        
      finally
        LIDs.Free;
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.ReasignarServicio(ID: Integer);
var
  LJSON: TJSONObject;
  LUsuarioID, LNuevoChoferID: Integer;
  LNotas: string;
  LSuccess: Boolean;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener ID del usuario del token (responsable)
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Obtener datos
      LNuevoChoferID := LJSON.GetValue<Integer>('nuevo_chofer_id', 0);
      LNotas := LJSON.GetValue<string>('notas', '');
      
      if LNuevoChoferID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Nuevo chofer requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Reasignar servicio
      LSuccess := FServiciosService.ReasignarServicio(ID, LNuevoChoferID, LUsuarioID, LNotas);
      
      if LSuccess then
      begin
        Render(TJSONObject.Create.AddPair('message', 'Servicio reasignado correctamente'), HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Error al reasignar servicio'), HTTP_STATUS.BadRequest);
      end;
      
    finally
      LJSON.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TServiciosController.GetEstadisticas;
var
  LUsuarioID: Integer;
  LFechaInicio, LFechaFin: string;
  LEstadisticas: TJSONObject;
begin
  try
    // Obtener ID del usuario del token
    LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
    if LUsuarioID = 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
      Exit;
    end;
    
    // Obtener parámetros de fecha
    LFechaInicio := Context.Request.Params['fecha_inicio'];
    LFechaFin := Context.Request.Params['fecha_fin'];
    
    // Obtener estadísticas
    LEstadisticas := FServiciosService.GetEstadisticas(LUsuarioID, LFechaInicio, LFechaFin);
    try
      Render(LEstadisticas, HTTP_STATUS.OK);
    finally
      if Assigned(LEstadisticas) then
        LEstadisticas.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

end.