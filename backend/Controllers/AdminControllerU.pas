unit AdminControllerU;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Generics.Collections,
  MVCFramework, MVCFramework.Commons, MVCFramework.Serializer.Commons,
  EntitiesU, AdminServiceU, CommonsU;

type
  [MVCPath('/api/admin')]
  TAdminController = class(TMVCController)
  private
    FAdminService: TAdminService;
  protected
    procedure OnBeforeAction(Context: TWebContext; const AActionName: string; var AHandled: Boolean); override;
  public
    constructor Create; override;
    destructor Destroy; override;
    
    // Dashboard del administrador
    [MVCPath('/dashboard')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetDashboard;
    
    // Gestión de usuarios
    [MVCPath('/usuarios')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetUsuarios;
    
    [MVCPath('/usuarios/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetUsuarioByID(ID: Integer);
    
    [MVCPath('/usuarios')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CreateUsuario;
    
    [MVCPath('/usuarios/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateUsuario(ID: Integer);
    
    [MVCPath('/usuarios/($ID)')]
    [MVCHTTPMethod([httpDELETE])]
    [MVCAuthenticate]
    procedure DeleteUsuario(ID: Integer);
    
    // Gestión de zonas
    [MVCPath('/zonas')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetZonas;
    
    [MVCPath('/zonas/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetZonaByID(ID: Integer);
    
    [MVCPath('/zonas')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CreateZona;
    
    [MVCPath('/zonas/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateZona(ID: Integer);
    
    // Gestión de clientes
    [MVCPath('/clientes')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetClientes;
    
    [MVCPath('/clientes/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetClienteByID(ID: Integer);
    
    [MVCPath('/clientes')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CreateCliente;
    
    [MVCPath('/clientes/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateCliente(ID: Integer);
    
    // Gestión de configuración del sistema
    [MVCPath('/configuracion')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetConfiguracion;
    
    [MVCPath('/configuracion/($CLAVE)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetConfiguracionByClave(CLAVE: string);
    
    [MVCPath('/configuracion/($CLAVE)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateConfiguracion(CLAVE: string);
    
    // Gestión de diccionarios multiidioma
    [MVCPath('/diccionarios')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetDiccionarios;
    
    [MVCPath('/diccionarios/($ID)')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetDiccionarioByID(ID: Integer);
    
    [MVCPath('/diccionarios')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CreateDiccionario;
    
    [MVCPath('/diccionarios/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateDiccionario(ID: Integer);
    
    // Gestión de almacenes
    [MVCPath('/almacenes')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetAlmacenes;
    
    [MVCPath('/almacenes')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CreateAlmacen;
    
    [MVCPath('/almacenes/($ID)')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateAlmacen(ID: Integer);
    
    // Logs de auditoría
    [MVCPath('/auditoria')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetAuditoria;
    
    // Estadísticas del sistema
    [MVCPath('/estadisticas')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetEstadisticasSistema;
    
    // Gestión de temas y colores
    [MVCPath('/temas')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetTemas;
    
    [MVCPath('/temas/activo')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetTemaActivo;
    
    [MVCPath('/temas/activo')]
    [MVCHTTPMethod([httpPUT])]
    [MVCAuthenticate]
    procedure UpdateTemaActivo;
    
    // Gestión de notificaciones
    [MVCPath('/notificaciones')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetNotificaciones;
    
    [MVCPath('/notificaciones/enviar')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure EnviarNotificacion;
    
    // Gestión de backups
    [MVCPath('/backups')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetBackups;
    
    [MVCPath('/backups/crear')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure CrearBackup;
    
    // Gestión de logs del sistema
    [MVCPath('/logs')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetLogs;
    
    // Mantenimiento del sistema
    [MVCPath('/mantenimiento/limpiar-cache')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure LimpiarCache;
    
    [MVCPath('/mantenimiento/optimizar-bd')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure OptimizarBD;
    
    [MVCPath('/mantenimiento/reindexar')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure ReindexarBD;
  end;

implementation

uses
  System.DateUtils;

{ TAdminController }

constructor TAdminController.Create;
begin
  inherited;
  FAdminService := TAdminService.Create;
end;

destructor TAdminController.Destroy;
begin
  FreeAndNil(FAdminService);
  inherited;
end;

procedure TAdminController.OnBeforeAction(Context: TWebContext; const AActionName: string; var AHandled: Boolean);
begin
  inherited;
  // Configurar CORS
  Context.Response.SetCustomHeader('Access-Control-Allow-Origin', '*');
  Context.Response.SetCustomHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  Context.Response.SetCustomHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With');
  
  // Verificar que el usuario sea administrador
  if not Context.LoggedUser.Roles.Contains('ADMIN') then
  begin
    Render(TJSONObject.Create.AddPair('error', 'Acceso denegado. Se requieren permisos de administrador'), HTTP_STATUS.Forbidden);
    AHandled := True;
    Exit;
  end;
  
  if Context.Request.HTTPMethod = 'OPTIONS' then
  begin
    AHandled := True;
    Render(HTTP_STATUS.OK);
  end;
end;

procedure TAdminController.GetDashboard;
var
  LUsuarioID: Integer;
  LDashboard: TJSONObject;
begin
  try
    LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
    
    LDashboard := FAdminService.GetDashboardData(LUsuarioID);
    try
      Render(LDashboard, HTTP_STATUS.OK);
    finally
      if Assigned(LDashboard) then
        LDashboard.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetUsuarios;
var
  LPage, LPageSize: Integer;
  LRol, LActivo, LOrden: string;
  LUsuarios: TJSONArray;
  LTotal: Integer;
begin
  try
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    LRol := Context.Request.Params['rol'];
    LActivo := Context.Request.Params['activo'];
    LOrden := Context.Request.Params['orden'];
    
    LUsuarios := FAdminService.GetUsuarios(LPage, LPageSize, LRol, LActivo, LOrden, LTotal);
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LUsuarios)
          .AddPair('pagination',
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
    finally
      LUsuarios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetUsuarioByID(ID: Integer);
var
  LUsuario: TJSONObject;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LUsuario := FAdminService.GetUsuarioByID(ID);
    try
      if Assigned(LUsuario) then
      begin
        Render(LUsuario, HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no encontrado'), HTTP_STATUS.NotFound);
      end;
    finally
      if Assigned(LUsuario) then
        LUsuario.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.CreateUsuario;
var
  LJSON: TJSONObject;
  LUsuario: TUsuario;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LUsuario := TUsuario.Create;
      try
        LUsuario.Codigo := LJSON.GetValue<string>('codigo', '');
        LUsuario.Nombre := LJSON.GetValue<string>('nombre', '');
        LUsuario.Apellidos := LJSON.GetValue<string>('apellidos', '');
        LUsuario.Email := LJSON.GetValue<string>('email', '');
        LUsuario.Telefono := LJSON.GetValue<string>('telefono', '');
        LUsuario.PasswordHash := LJSON.GetValue<string>('password', '');
        LUsuario.Rol := StringToTRolUsuario(LJSON.GetValue<string>('rol', 'CHOFER'));
        LUsuario.ZonaID := LJSON.GetValue<Integer>('zona_id', 0);
        LUsuario.Activo := LJSON.GetValue<Boolean>('activo', True);
        LUsuario.CreatedBy := LUsuarioID;
        
        if LUsuario.Codigo.IsEmpty or LUsuario.Nombre.IsEmpty or 
           LUsuario.Apellidos.IsEmpty or LUsuario.Email.IsEmpty then
        begin
          Render(TJSONObject.Create.AddPair('error', 'Campos requeridos faltantes'), HTTP_STATUS.BadRequest);
          Exit;
        end;
        
        LResult := FAdminService.CreateUsuario(LUsuario);
        try
          Render(LResult, HTTP_STATUS.Created);
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LUsuario.Free;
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

procedure TAdminController.UpdateUsuario(ID: Integer);
var
  LJSON: TJSONObject;
  LUsuario: TUsuario;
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
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LUsuario := TUsuario.Create;
      try
        LUsuario.ID := ID;
        LUsuario.Version := LJSON.GetValue<Integer>('version', 1);
        
        if LJSON.GetValue('codigo') <> nil then
          LUsuario.Codigo := LJSON.GetValue<string>('codigo');
        if LJSON.GetValue('nombre') <> nil then
          LUsuario.Nombre := LJSON.GetValue<string>('nombre');
        if LJSON.GetValue('apellidos') <> nil then
          LUsuario.Apellidos := LJSON.GetValue<string>('apellidos');
        if LJSON.GetValue('email') <> nil then
          LUsuario.Email := LJSON.GetValue<string>('email');
        if LJSON.GetValue('telefono') <> nil then
          LUsuario.Telefono := LJSON.GetValue<string>('telefono');
        if LJSON.GetValue('rol') <> nil then
          LUsuario.Rol := StringToTRolUsuario(LJSON.GetValue<string>('rol'));
        if LJSON.GetValue('zona_id') <> nil then
          LUsuario.ZonaID := LJSON.GetValue<Integer>('zona_id');
        if LJSON.GetValue('activo') <> nil then
          LUsuario.Activo := LJSON.GetValue<Boolean>('activo');
        if LJSON.GetValue('foto_url') <> nil then
          LUsuario.FotoURL := LJSON.GetValue<string>('foto_url');
        if LJSON.GetValue('licencia_conducir') <> nil then
          LUsuario.LicenciaConducir := LJSON.GetValue<string>('licencia_conducir');
        if LJSON.GetValue('fecha_caducidad_licencia') <> nil then
          LUsuario.FechaCaducidadLicencia := ISO8601ToDate(LJSON.GetValue<string>('fecha_caducidad_licencia'));
        
        LUsuario.UpdatedBy := LUsuarioID;
        
        LResult := FAdminService.UpdateUsuario(LUsuario);
        try
          if Assigned(LResult) then
          begin
            Render(LResult, HTTP_STATUS.OK);
          end
          else
          begin
            Render(TJSONObject.Create.AddPair('error', 'Usuario no encontrado'), HTTP_STATUS.NotFound);
          end;
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LUsuario.Free;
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

procedure TAdminController.DeleteUsuario(ID: Integer);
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
    
    LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
    
    LSuccess := FAdminService.DeleteUsuario(ID, LUsuarioID);
    
    if LSuccess then
    begin
      Render(TJSONObject.Create.AddPair('message', 'Usuario eliminado correctamente'), HTTP_STATUS.OK);
    end
    else
    begin
      Render(TJSONObject.Create.AddPair('error', 'Usuario no encontrado'), HTTP_STATUS.NotFound);
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetZonas;
var
  LZonas: TJSONArray;
begin
  try
    LZonas := FAdminService.GetZonas;
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LZonas)
          .AddPair('total', TJSONNumber.Create(LZonas.Count))
      );
    finally
      LZonas.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetZonaByID(ID: Integer);
var
  LZona: TJSONObject;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LZona := FAdminService.GetZonaByID(ID);
    try
      if Assigned(LZona) then
      begin
        Render(LZona, HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Zona no encontrada'), HTTP_STATUS.NotFound);
      end;
    finally
      if Assigned(LZona) then
        LZona.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.CreateZona;
var
  LJSON: TJSONObject;
  LZona: TZona;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LZona := TZona.Create;
      try
        LZona.Codigo := LJSON.GetValue<string>('codigo', '');
        LZona.Nombre := LJSON.GetValue<string>('nombre', '');
        LZona.Descripcion := LJSON.GetValue<string>('descripcion', '');
        LZona.ColorHex := LJSON.GetValue<string>('color_hex', '#000000');
        LZona.ResponsableID := LJSON.GetValue<Integer>('responsable_id', 0);
        LZona.Activa := LJSON.GetValue<Boolean>('activa', True);
        LZona.CapacidadMaximaServicios := LJSON.GetValue<Integer>('capacidad_maxima_servicios', 10);
        
        if LZona.Codigo.IsEmpty or LZona.Nombre.IsEmpty then
        begin
          Render(TJSONObject.Create.AddPair('error', 'Código y nombre son requeridos'), HTTP_STATUS.BadRequest);
          Exit;
        end;
        
        LResult := FAdminService.CreateZona(LZona);
        try
          Render(LResult, HTTP_STATUS.Created);
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LZona.Free;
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

procedure TAdminController.UpdateZona(ID: Integer);
var
  LJSON: TJSONObject;
  LZona: TZona;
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
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LZona := TZona.Create;
      try
        LZona.ID := ID;
        LZona.Version := LJSON.GetValue<Integer>('version', 1);
        
        if LJSON.GetValue('codigo') <> nil then
          LZona.Codigo := LJSON.GetValue<string>('codigo');
        if LJSON.GetValue('nombre') <> nil then
          LZona.Nombre := LJSON.GetValue<string>('nombre');
        if LJSON.GetValue('descripcion') <> nil then
          LZona.Descripcion := LJSON.GetValue<string>('descripcion');
        if LJSON.GetValue('color_hex') <> nil then
          LZona.ColorHex := LJSON.GetValue<string>('color_hex');
        if LJSON.GetValue('responsable_id') <> nil then
          LZona.ResponsableID := LJSON.GetValue<Integer>('responsable_id');
        if LJSON.GetValue('activa') <> nil then
          LZona.Activa := LJSON.GetValue<Boolean>('activa');
        if LJSON.GetValue('capacidad_maxima_servicios') <> nil then
          LZona.CapacidadMaximaServicios := LJSON.GetValue<Integer>('capacidad_maxima_servicios');
        
        LResult := FAdminService.UpdateZona(LZona);
        try
          if Assigned(LResult) then
          begin
            Render(LResult, HTTP_STATUS.OK);
          end
          else
          begin
            Render(TJSONObject.Create.AddPair('error', 'Zona no encontrada'), HTTP_STATUS.NotFound);
          end;
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LZona.Free;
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

procedure TAdminController.GetClientes;
var
  LPage, LPageSize: Integer;
  LActivo, LOrden: string;
  LClientes: TJSONArray;
  LTotal: Integer;
begin
  try
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    LActivo := Context.Request.Params['activo'];
    LOrden := Context.Request.Params['orden'];
    
    LClientes := FAdminService.GetClientes(LPage, LPageSize, LActivo, LOrden, LTotal);
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LClientes)
          .AddPair('pagination',
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
    finally
      LClientes.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetClienteByID(ID: Integer);
var
  LCliente: TJSONObject;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LCliente := FAdminService.GetClienteByID(ID);
    try
      if Assigned(LCliente) then
      begin
        Render(LCliente, HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Cliente no encontrado'), HTTP_STATUS.NotFound);
      end;
    finally
      if Assigned(LCliente) then
        LCliente.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.CreateCliente;
var
  LJSON: TJSONObject;
  LCliente: TCliente;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LCliente := TCliente.Create;
      try
        LCliente.Codigo := LJSON.GetValue<string>('codigo', '');
        LCliente.NombreComercial := LJSON.GetValue<string>('nombre_comercial', '');
        LCliente.RazonSocial := LJSON.GetValue<string>('razon_social', '');
        LCliente.NIFCIF := LJSON.GetValue<string>('nif_cif', '');
        LCliente.TipoCliente := LJSON.GetValue<string>('tipo_cliente', 'EMPRESA');
        LCliente.DireccionFiscal := LJSON.GetValue<string>('direccion_fiscal', '');
        LCliente.Telefono := LJSON.GetValue<string>('telefono', '');
        LCliente.EmailContacto := LJSON.GetValue<string>('email_contacto', '');
        LCliente.PersonaContacto := LJSON.GetValue<string>('persona_contacto', '');
        LCliente.Activo := LJSON.GetValue<Boolean>('activo', True);
        LCliente.CreditoMaximo := LJSON.GetValue<Currency>('credito_maximo', 0);
        LCliente.FormaPago := LJSON.GetValue<string>('forma_pago', '');
        LCliente.DiasPago := LJSON.GetValue<Integer>('dias_pago', 30);
        
        if LCliente.Codigo.IsEmpty or LCliente.NombreComercial.IsEmpty then
        begin
          Render(TJSONObject.Create.AddPair('error', 'Código y nombre comercial son requeridos'), HTTP_STATUS.BadRequest);
          Exit;
        end;
        
        LResult := FAdminService.CreateCliente(LCliente);
        try
          Render(LResult, HTTP_STATUS.Created);
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LCliente.Free;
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

procedure TAdminController.UpdateCliente(ID: Integer);
var
  LJSON: TJSONObject;
  LCliente: TCliente;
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
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LCliente := TCliente.Create;
      try
        LCliente.ID := ID;
        LCliente.Version := LJSON.GetValue<Integer>('version', 1);
        
        if LJSON.GetValue('codigo') <> nil then
          LCliente.Codigo := LJSON.GetValue<string>('codigo');
        if LJSON.GetValue('nombre_comercial') <> nil then
          LCliente.NombreComercial := LJSON.GetValue<string>('nombre_comercial');
        if LJSON.GetValue('razon_social') <> nil then
          LCliente.RazonSocial := LJSON.GetValue<string>('razon_social');
        if LJSON.GetValue('nif_cif') <> nil then
          LCliente.NIFCIF := LJSON.GetValue<string>('nif_cif');
        if LJSON.GetValue('tipo_cliente') <> nil then
          LCliente.TipoCliente := LJSON.GetValue<string>('tipo_cliente');
        if LJSON.GetValue('direccion_fiscal') <> nil then
          LCliente.DireccionFiscal := LJSON.GetValue<string>('direccion_fiscal');
        if LJSON.GetValue('telefono') <> nil then
          LCliente.Telefono := LJSON.GetValue<string>('telefono');
        if LJSON.GetValue('email_contacto') <> nil then
          LCliente.EmailContacto := LJSON.GetValue<string>('email_contacto');
        if LJSON.GetValue('persona_contacto') <> nil then
          LCliente.PersonaContacto := LJSON.GetValue<string>('persona_contacto');
        if LJSON.GetValue('activo') <> nil then
          LCliente.Activo := LJSON.GetValue<Boolean>('activo');
        if LJSON.GetValue('credito_maximo') <> nil then
          LCliente.CreditoMaximo := LJSON.GetValue<Currency>('credito_maximo');
        if LJSON.GetValue('forma_pago') <> nil then
          LCliente.FormaPago := LJSON.GetValue<string>('forma_pago');
        if LJSON.GetValue('dias_pago') <> nil then
          LCliente.DiasPago := LJSON.GetValue<Integer>('dias_pago');
        
        LResult := FAdminService.UpdateCliente(LCliente);
        try
          if Assigned(LResult) then
          begin
            Render(LResult, HTTP_STATUS.OK);
          end
          else
          begin
            Render(TJSONObject.Create.AddPair('error', 'Cliente no encontrado'), HTTP_STATUS.NotFound);
          end;
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LCliente.Free;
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

procedure TAdminController.GetConfiguracion;
var
  LConfiguracion: TJSONArray;
begin
  try
    LConfiguracion := FAdminService.GetConfiguracion;
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LConfiguracion)
          .AddPair('total', TJSONNumber.Create(LConfiguracion.Count))
      );
    finally
      LConfiguracion.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetConfiguracionByClave(CLAVE: string);
var
  LConfig: TJSONObject;
begin
  try
    if CLAVE.IsEmpty then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Clave requerida'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LConfig := FAdminService.GetConfiguracionByClave(CLAVE);
    try
      if Assigned(LConfig) then
      begin
        Render(LConfig, HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Configuración no encontrada'), HTTP_STATUS.NotFound);
      end;
    finally
      if Assigned(LConfig) then
        LConfig.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.UpdateConfiguracion(CLAVE: string);
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LValor: string;
  LResult: TJSONObject;
begin
  try
    if CLAVE.IsEmpty then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Clave requerida'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LValor := LJSON.GetValue<string>('valor', '');
      
      LResult := FAdminService.UpdateConfiguracion(CLAVE, LValor, LUsuarioID);
      try
        if Assigned(LResult) then
        begin
          Render(LResult, HTTP_STATUS.OK);
        end
        else
        begin
          Render(TJSONObject.Create.AddPair('error', 'Configuración no encontrada o no editable'), HTTP_STATUS.NotFound);
        end;
      finally
        if Assigned(LResult) then
          LResult.Free;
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

procedure TAdminController.GetDiccionarios;
var
  LIdioma, LCategoria: string;
  LDiccionarios: TJSONArray;
begin
  try
    LIdioma := Context.Request.Params['idioma'];
    LCategoria := Context.Request.Params['categoria'];
    
    LDiccionarios := FAdminService.GetDiccionarios(LIdioma, LCategoria);
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LDiccionarios)
          .AddPair('total', TJSONNumber.Create(LDiccionarios.Count))
      );
    finally
      LDiccionarios.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetDiccionarioByID(ID: Integer);
var
  LDiccionario: TJSONObject;
begin
  try
    if ID <= 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'ID inválido'), HTTP_STATUS.BadRequest);
      Exit;
    end;
    
    LDiccionario := FAdminService.GetDiccionarioByID(ID);
    try
      if Assigned(LDiccionario) then
      begin
        Render(LDiccionario, HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Diccionario no encontrado'), HTTP_STATUS.NotFound);
      end;
    finally
      if Assigned(LDiccionario) then
        LDiccionario.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.CreateDiccionario;
var
  LJSON: TJSONObject;
  LDiccionario: TDiccionario;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LDiccionario := TDiccionario.Create;
      try
        LDiccionario.Codigo := LJSON.GetValue<string>('codigo', '');
        LDiccionario.Idioma := LJSON.GetValue<string>('idioma', '');
        LDiccionario.Texto := LJSON.GetValue<string>('texto', '');
        LDiccionario.Categoria := LJSON.GetValue<string>('categoria', '');
        LDiccionario.Descripcion := LJSON.GetValue<string>('descripcion', '');
        LDiccionario.Activo := LJSON.GetValue<Boolean>('activo', True);
        
        if LDiccionario.Codigo.IsEmpty or LDiccionario.Idioma.IsEmpty or LDiccionario.Texto.IsEmpty then
        begin
          Render(TJSONObject.Create.AddPair('error', 'Código, idioma y texto son requeridos'), HTTP_STATUS.BadRequest);
          Exit;
        end;
        
        LResult := FAdminService.CreateDiccionario(LDiccionario);
        try
          Render(LResult, HTTP_STATUS.Created);
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LDiccionario.Free;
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

procedure TAdminController.UpdateDiccionario(ID: Integer);
var
  LJSON: TJSONObject;
  LDiccionario: TDiccionario;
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
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LDiccionario := TDiccionario.Create;
      try
        LDiccionario.ID := ID;
        LDiccionario.Version := LJSON.GetValue<Integer>('version', 1);
        
        if LJSON.GetValue('codigo') <> nil then
          LDiccionario.Codigo := LJSON.GetValue<string>('codigo');
        if LJSON.GetValue('idioma') <> nil then
          LDiccionario.Idioma := LJSON.GetValue<string>('idioma');
        if LJSON.GetValue('texto') <> nil then
          LDiccionario.Texto := LJSON.GetValue<string>('texto');
        if LJSON.GetValue('categoria') <> nil then
          LDiccionario.Categoria := LJSON.GetValue<string>('categoria');
        if LJSON.GetValue('descripcion') <> nil then
          LDiccionario.Descripcion := LJSON.GetValue<string>('descripcion');
        if LJSON.GetValue('activo') <> nil then
          LDiccionario.Activo := LJSON.GetValue<Boolean>('activo');
        
        LResult := FAdminService.UpdateDiccionario(LDiccionario);
        try
          if Assigned(LResult) then
          begin
            Render(LResult, HTTP_STATUS.OK);
          end
          else
          begin
            Render(TJSONObject.Create.AddPair('error', 'Diccionario no encontrado'), HTTP_STATUS.NotFound);
          end;
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LDiccionario.Free;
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

procedure TAdminController.GetAlmacenes;
var
  LAlmacenes: TJSONArray;
begin
  try
    LAlmacenes := FAdminService.GetAlmacenes;
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LAlmacenes)
          .AddPair('total', TJSONNumber.Create(LAlmacenes.Count))
      );
    finally
      LAlmacenes.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.CreateAlmacen;
var
  LJSON: TJSONObject;
  LAlmacen: TAlmacen;
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LAlmacen := TAlmacen.Create;
      try
        LAlmacen.Codigo := LJSON.GetValue<string>('codigo', '');
        LAlmacen.Nombre := LJSON.GetValue<string>('nombre', '');
        LAlmacen.Tipo := LJSON.GetValue<string>('tipo', 'PROPIO');
        LAlmacen.Direccion := LJSON.GetValue<string>('direccion', '');
        LAlmacen.Ciudad := LJSON.GetValue<string>('ciudad', '');
        LAlmacen.Provincia := LJSON.GetValue<string>('provincia', '');
        LAlmacen.CodigoPostal := LJSON.GetValue<string>('codigo_postal', '');
        LAlmacen.Pais := LJSON.GetValue<string>('pais', 'España');
        LAlmacen.Contacto := LJSON.GetValue<string>('contacto', '');
        LAlmacen.Telefono := LJSON.GetValue<string>('telefono', '');
        LAlmacen.Email := LJSON.GetValue<string>('email', '');
        LAlmacen.CapacidadMaxima := LJSON.GetValue<Double>('capacidad_maxima', 0);
        LAlmacen.TemperaturaControlada := LJSON.GetValue<Boolean>('temperatura_controlada', False);
        LAlmacen.ZonaID := LJSON.GetValue<Integer>('zona_id', 0);
        LAlmacen.Activo := LJSON.GetValue<Boolean>('activo', True);
        
        if LAlmacen.Codigo.IsEmpty or LAlmacen.Nombre.IsEmpty then
        begin
          Render(TJSONObject.Create.AddPair('error', 'Código y nombre son requeridos'), HTTP_STATUS.BadRequest);
          Exit;
        end;
        
        LResult := FAdminService.CreateAlmacen(LAlmacen);
        try
          Render(LResult, HTTP_STATUS.Created);
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LAlmacen.Free;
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

procedure TAdminController.UpdateAlmacen(ID: Integer);
var
  LJSON: TJSONObject;
  LAlmacen: TAlmacen;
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
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LAlmacen := TAlmacen.Create;
      try
        LAlmacen.ID := ID;
        LAlmacen.Version := LJSON.GetValue<Integer>('version', 1);
        
        if LJSON.GetValue('codigo') <> nil then
          LAlmacen.Codigo := LJSON.GetValue<string>('codigo');
        if LJSON.GetValue('nombre') <> nil then
          LAlmacen.Nombre := LJSON.GetValue<string>('nombre');
        if LJSON.GetValue('tipo') <> nil then
          LAlmacen.Tipo := LJSON.GetValue<string>('tipo');
        if LJSON.GetValue('direccion') <> nil then
          LAlmacen.Direccion := LJSON.GetValue<string>('direccion');
        if LJSON.GetValue('ciudad') <> nil then
          LAlmacen.Ciudad := LJSON.GetValue<string>('ciudad');
        if LJSON.GetValue('provincia') <> nil then
          LAlmacen.Provincia := LJSON.GetValue<string>('provincia');
        if LJSON.GetValue('codigo_postal') <> nil then
          LAlmacen.CodigoPostal := LJSON.GetValue<string>('codigo_postal');
        if LJSON.GetValue('pais') <> nil then
          LAlmacen.Pais := LJSON.GetValue<string>('pais');
        if LJSON.GetValue('contacto') <> nil then
          LAlmacen.Contacto := LJSON.GetValue<string>('contacto');
        if LJSON.GetValue('telefono') <> nil then
          LAlmacen.Telefono := LJSON.GetValue<string>('telefono');
        if LJSON.GetValue('email') <> nil then
          LAlmacen.Email := LJSON.GetValue<string>('email');
        if LJSON.GetValue('capacidad_maxima') <> nil then
          LAlmacen.CapacidadMaxima := LJSON.GetValue<Double>('capacidad_maxima');
        if LJSON.GetValue('temperatura_controlada') <> nil then
          LAlmacen.TemperaturaControlada := LJSON.GetValue<Boolean>('temperatura_controlada');
        if LJSON.GetValue('zona_id') <> nil then
          LAlmacen.ZonaID := LJSON.GetValue<Integer>('zona_id');
        if LJSON.GetValue('activo') <> nil then
          LAlmacen.Activo := LJSON.GetValue<Boolean>('activo');
        
        LResult := FAdminService.UpdateAlmacen(LAlmacen);
        try
          if Assigned(LResult) then
          begin
            Render(LResult, HTTP_STATUS.OK);
          end
          else
          begin
            Render(TJSONObject.Create.AddPair('error', 'Almacén no encontrado'), HTTP_STATUS.NotFound);
          end;
        finally
          if Assigned(LResult) then
            LResult.Free;
        end;
        
      finally
        LAlmacen.Free;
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

procedure TAdminController.GetAuditoria;
var
  LPage, LPageSize: Integer;
  LTabla, LUsuario, LFechaInicio, LFechaFin: string;
  LAuditoria: TJSONArray;
  LTotal: Integer;
begin
  try
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    LTabla := Context.Request.Params['tabla'];
    LUsuario := Context.Request.Params['usuario'];
    LFechaInicio := Context.Request.Params['fecha_inicio'];
    LFechaFin := Context.Request.Params['fecha_fin'];
    
    LAuditoria := FAdminService.GetAuditoria(LPage, LPageSize, LTabla, LUsuario, LFechaInicio, LFechaFin, LTotal);
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LAuditoria)
          .AddPair('pagination',
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
    finally
      LAuditoria.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetEstadisticasSistema;
var
  LEstadisticas: TJSONObject;
begin
  try
    LEstadisticas := FAdminService.GetEstadisticasSistema;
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

procedure TAdminController.GetTemas;
var
  LTemas: TJSONArray;
begin
  try
    LTemas := FAdminService.GetTemas;
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LTemas)
          .AddPair('total', TJSONNumber.Create(LTemas.Count))
      );
    finally
      LTemas.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetTemaActivo;
var
  LTema: TJSONObject;
begin
  try
    LTema := FAdminService.GetTemaActivo;
    try
      Render(LTema, HTTP_STATUS.OK);
    finally
      if Assigned(LTema) then
        LTema.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.UpdateTemaActivo;
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LTema: string;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LTema := LJSON.GetValue<string>('tema', '');
      
      if LTema.IsEmpty then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Tema requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      LResult := FAdminService.UpdateTemaActivo(LTema, LUsuarioID);
      try
        if Assigned(LResult) then
        begin
          Render(LResult, HTTP_STATUS.OK);
        end
        else
        begin
          Render(TJSONObject.Create.AddPair('error', 'Error al actualizar tema'), HTTP_STATUS.BadRequest);
        end;
      finally
        if Assigned(LResult) then
          LResult.Free;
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

procedure TAdminController.GetNotificaciones;
var
  LPage, LPageSize: Integer;
  LUsuario, LLeida: string;
  LNotificaciones: TJSONArray;
  LTotal: Integer;
begin
  try
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    LUsuario := Context.Request.Params['usuario'];
    LLeida := Context.Request.Params['leida'];
    
    LNotificaciones := FAdminService.GetNotificaciones(LPage, LPageSize, LUsuario, LLeida, LTotal);
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LNotificaciones)
          .AddPair('pagination',
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
    finally
      LNotificaciones.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.EnviarNotificacion;
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LTipo, LTitulo, LMensaje: string;
  LUsuarioDestino, LServicioID: Integer;
  LPrioridad: string;
  LResult: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
      
      LUsuarioDestino := LJSON.GetValue<Integer>('usuario_destino', 0);
      LTipo := LJSON.GetValue<string>('tipo', 'SISTEMA');
      LTitulo := LJSON.GetValue<string>('titulo', '');
      LMensaje := LJSON.GetValue<string>('mensaje', '');
      LPrioridad := LJSON.GetValue<string>('prioridad', 'MEDIA');
      LServicioID := LJSON.GetValue<Integer>('servicio_id', 0);
      
      if LTitulo.IsEmpty or LMensaje.IsEmpty then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Título y mensaje son requeridos'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      LResult := FAdminService.EnviarNotificacion(
        LUsuarioDestino, LTipo, LTitulo, LMensaje, LPrioridad, LServicioID, LUsuarioID
      );
      try
        if Assigned(LResult) then
        begin
          Render(LResult, HTTP_STATUS.Created);
        end
        else
        begin
          Render(TJSONObject.Create.AddPair('error', 'Error al enviar notificación'), HTTP_STATUS.BadRequest);
        end;
      finally
        if Assigned(LResult) then
          LResult.Free;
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

procedure TAdminController.GetBackups;
var
  LBackups: TJSONArray;
begin
  try
    LBackups := FAdminService.GetBackups;
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LBackups)
          .AddPair('total', TJSONNumber.Create(LBackups.Count))
      );
    finally
      LBackups.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.CrearBackup;
var
  LUsuarioID: Integer;
  LResult: TJSONObject;
begin
  try
    LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
    
    LResult := FAdminService.CrearBackup(LUsuarioID);
    try
      if Assigned(LResult) then
      begin
        Render(LResult, HTTP_STATUS.Created);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Error al crear backup'), HTTP_STATUS.InternalServerError);
      end;
    finally
      if Assigned(LResult) then
        LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.GetLogs;
var
  LPage, LPageSize: Integer;
  LNivel, LFechaInicio, LFechaFin: string;
  LLogs: TJSONArray;
  LTotal: Integer;
begin
  try
    LPage := StrToIntDef(Context.Request.Params['page'], 1);
    LPageSize := StrToIntDef(Context.Request.Params['page_size'], 50);
    LNivel := Context.Request.Params['nivel'];
    LFechaInicio := Context.Request.Params['fecha_inicio'];
    LFechaFin := Context.Request.Params['fecha_fin'];
    
    LLogs := FAdminService.GetLogs(LPage, LPageSize, LNivel, LFechaInicio, LFechaFin, LTotal);
    try
      Render(
        TJSONObject.Create
          .AddPair('data', LLogs)
          .AddPair('pagination',
            TJSONObject.Create
              .AddPair('page', TJSONNumber.Create(LPage))
              .AddPair('page_size', TJSONNumber.Create(LPageSize))
              .AddPair('total', TJSONNumber.Create(LTotal))
              .AddPair('total_pages', TJSONNumber.Create(Ceil(LTotal / LPageSize)))
          )
      );
    finally
      LLogs.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.LimpiarCache;
var
  LResult: TJSONObject;
begin
  try
    LResult := FAdminService.LimpiarCache;
    try
      Render(LResult, HTTP_STATUS.OK);
    finally
      if Assigned(LResult) then
        LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.OptimizarBD;
var
  LResult: TJSONObject;
begin
  try
    LResult := FAdminService.OptimizarBD;
    try
      Render(LResult, HTTP_STATUS.OK);
    finally
      if Assigned(LResult) then
        LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAdminController.ReindexarBD;
var
  LResult: TJSONObject;
begin
  try
    LResult := FAdminService.ReindexarBD;
    try
      Render(LResult, HTTP_STATUS.OK);
    finally
      if Assigned(LResult) then
        LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

end.