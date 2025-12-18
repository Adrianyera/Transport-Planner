unit AuthControllerU;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.DateUtils,
  MVCFramework, MVCFramework.Commons, MVCFramework.Serializer.Commons,
  MVCFramework.JWT, CommonsU, EntitiesU, AuthServiceU, JWTServiceU;

type
  [MVCPath('/api/auth')]
  TAuthController = class(TMVCController)
  private
    FAuthService: TAuthService;
    FJWTService: TJWTService;
  protected
    procedure OnBeforeAction(Context: TWebContext; const AActionName: string; var AHandled: Boolean); override;
  public
    constructor Create; override;
    destructor Destroy; override;
    
    // Login
    [MVCPath('/login')]
    [MVCHTTPMethod([httpPOST])]
    procedure Login;
    
    // Logout
    [MVCPath('/logout')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure Logout;
    
    // Refresh token
    [MVCPath('/refresh')]
    [MVCHTTPMethod([httpPOST])]
    procedure RefreshToken;
    
    // Get current user info
    [MVCPath('/me')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure GetCurrentUser;
    
    // Change password
    [MVCPath('/change-password')]
    [MVCHTTPMethod([httpPOST])]
    [MVCAuthenticate]
    procedure ChangePassword;
    
    // Reset password
    [MVCPath('/reset-password')]
    [MVCHTTPMethod([httpPOST])]
    procedure ResetPassword;
    
    // Validate token
    [MVCPath('/validate')]
    [MVCHTTPMethod([httpGET])]
    [MVCAuthenticate]
    procedure ValidateToken;
  end;

implementation

uses
  System.NetEncoding;

{ TAuthController }

constructor TAuthController.Create;
begin
  inherited;
  FAuthService := TAuthService.Create;
  FJWTService := TJWTService.Create;
end;

destructor TAuthController.Destroy;
begin
  FreeAndNil(FAuthService);
  FreeAndNil(FJWTService);
  inherited;
end;

procedure TAuthController.OnBeforeAction(Context: TWebContext; const AActionName: string; var AHandled: Boolean);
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

procedure TAuthController.Login;
var
  LJSON: TJSONObject;
  LEmail, LPassword: string;
  LUsuario: TUsuario;
  LToken, LRefreshToken: string;
  LResponse: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Validar entrada
      if not LJSON.TryGetValue<string>('email', LEmail) or 
         not LJSON.TryGetValue<string>('password', LPassword) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Email y contraseña son requeridos'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Autenticar usuario
      LUsuario := FAuthService.Authenticate(LEmail, LPassword);
      if not Assigned(LUsuario) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Credenciales inválidas'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Verificar si el usuario está activo
      if not LUsuario.Activo then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario desactivado'), HTTP_STATUS.Forbidden);
        Exit;
      end;
      
      // Verificar si está bloqueado
      if LUsuario.IsBloqueado then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario bloqueado temporalmente'), HTTP_STATUS.Forbidden);
        Exit;
      end;
      
      // Generar tokens
      LToken := FJWTService.GenerateToken(LUsuario);
      LRefreshToken := FJWTService.GenerateRefreshToken(LUsuario);
      
      // Actualizar último acceso
      FAuthService.UpdateLastAccess(LUsuario.ID);
      
      // Resetear intentos fallidos
      FAuthService.ResetFailedAttempts(LUsuario.ID);
      
      // Preparar respuesta
      LResponse := TJSONObject.Create;
      try
        LResponse.AddPair('access_token', LToken);
        LResponse.AddPair('refresh_token', LRefreshToken);
        LResponse.AddPair('token_type', 'Bearer');
        LResponse.AddPair('expires_in', TJSONNumber.Create(3600));
        
        // Información del usuario
        LResponse.AddPair('user', 
          TJSONObject.Create
            .AddPair('id', TJSONNumber.Create(LUsuario.ID))
            .AddPair('codigo', LUsuario.Codigo)
            .AddPair('nombre', LUsuario.Nombre)
            .AddPair('apellidos', LUsuario.Apellidos)
            .AddPair('email', LUsuario.Email)
            .AddPair('rol', TRolUsuarioToString(LUsuario.Rol))
            .AddPair('zona_id', TJSONNumber.Create(LUsuario.ZonaID))
            .AddPair('activo', TJSONBool.Create(LUsuario.Activo))
        );
        
        Render(LResponse, HTTP_STATUS.OK);
        
      except
        LResponse.Free;
        raise;
      end;
      
    finally
      LJSON.Free;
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

procedure TAuthController.Logout;
var
  LAuthorization: string;
  LToken: string;
begin
  try
    // Obtener token del header
    LAuthorization := Context.Request.Headers['Authorization'];
    if LAuthorization.StartsWith('Bearer ') then
    begin
      LToken := LAuthorization.Substring(7);
      
      // Invalidar token
      FJWTService.InvalidateToken(LToken);
      
      // Opcionalmente, limpiar datos de sesión
      FAuthService.LogoutSession(Context.Session.ID);
      
      Render(TJSONObject.Create.AddPair('message', 'Sesión cerrada correctamente'), HTTP_STATUS.OK);
    end
    else
    begin
      Render(TJSONObject.Create.AddPair('error', 'Token no proporcionado'), HTTP_STATUS.BadRequest);
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAuthController.RefreshToken;
var
  LJSON: TJSONObject;
  LRefreshToken: string;
  LUsuarioID: Integer;
  LUsuario: TUsuario;
  LNewAccessToken, LNewRefreshToken: string;
  LResponse: TJSONObject;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener refresh token
      if not LJSON.TryGetValue<string>('refresh_token', LRefreshToken) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Refresh token requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Validar refresh token
      LUsuarioID := FJWTService.ValidateRefreshToken(LRefreshToken);
      if LUsuarioID = 0 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Refresh token inválido o expirado'), HTTP_STATUS.Unauthorized);
        Exit;
      end;
      
      // Obtener usuario
      LUsuario := FAuthService.GetUsuarioByID(LUsuarioID);
      if not Assigned(LUsuario) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Usuario no encontrado'), HTTP_STATUS.NotFound);
        Exit;
      end;
      
      try
        // Generar nuevos tokens
        LNewAccessToken := FJWTService.GenerateToken(LUsuario);
        LNewRefreshToken := FJWTService.GenerateRefreshToken(LUsuario);
        
        // Invalidar refresh token antiguo
        FJWTService.InvalidateRefreshToken(LRefreshToken);
        
        // Preparar respuesta
        LResponse := TJSONObject.Create;
        LResponse.AddPair('access_token', LNewAccessToken);
        LResponse.AddPair('refresh_token', LNewRefreshToken);
        LResponse.AddPair('token_type', 'Bearer');
        LResponse.AddPair('expires_in', TJSONNumber.Create(3600));
        
        Render(LResponse, HTTP_STATUS.OK);
        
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

procedure TAuthController.GetCurrentUser;
var
  LUsuarioID: Integer;
  LUsuario: TUsuario;
  LResponse: TJSONObject;
begin
  try
    // Obtener ID del usuario del token
    LUsuarioID := StrToIntDef(Context.LoggedUser.UserName, 0);
    if LUsuarioID = 0 then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Usuario no válido'), HTTP_STATUS.Unauthorized);
      Exit;
    end;
    
    // Obtener usuario
    LUsuario := FAuthService.GetUsuarioByID(LUsuarioID);
    if not Assigned(LUsuario) then
    begin
      Render(TJSONObject.Create.AddPair('error', 'Usuario no encontrado'), HTTP_STATUS.NotFound);
      Exit;
    end;
    
    try
      // Preparar respuesta
      LResponse := TJSONObject.Create;
      LResponse.AddPair('id', TJSONNumber.Create(LUsuario.ID));
      LResponse.AddPair('codigo', LUsuario.Codigo);
      LResponse.AddPair('nombre', LUsuario.Nombre);
      LResponse.AddPair('apellidos', LUsuario.Apellidos);
      LResponse.AddPair('email', LUsuario.Email);
      LResponse.AddPair('telefono', LUsuario.Telefono);
      LResponse.AddPair('rol', TRolUsuarioToString(LUsuario.Rol));
      LResponse.AddPair('zona_id', TJSONNumber.Create(LUsuario.ZonaID));
      LResponse.AddPair('activo', TJSONBool.Create(LUsuario.Activo));
      LResponse.AddPair('foto_url', LUsuario.FotoURL);
      LResponse.AddPair('licencia_valida', TJSONBool.Create(LUsuario.IsLicenciaValida));
      LResponse.AddPair('bloqueado', TJSONBool.Create(LUsuario.IsBloqueado));
      
      if LUsuario.FechaCaducidadLicencia > 0 then
        LResponse.AddPair('fecha_caducidad_licencia', FormatDateTime('yyyy-mm-dd', LUsuario.FechaCaducidadLicencia));
      
      if LUsuario.UltimoAcceso > 0 then
        LResponse.AddPair('ultimo_acceso', FormatDateTime('yyyy-mm-dd hh:nn:ss', LUsuario.UltimoAcceso));
      
      Render(LResponse, HTTP_STATUS.OK);
      
    finally
      LUsuario.Free;
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

procedure TAuthController.ChangePassword;
var
  LJSON: TJSONObject;
  LUsuarioID: Integer;
  LOldPassword, LNewPassword: string;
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
      
      // Obtener contraseñas
      if not LJSON.TryGetValue<string>('old_password', LOldPassword) or 
         not LJSON.TryGetValue<string>('new_password', LNewPassword) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Contraseñas requeridas'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Validar nueva contraseña
      if Length(LNewPassword) < 8 then
      begin
        Render(TJSONObject.Create.AddPair('error', 'La contraseña debe tener al menos 8 caracteres'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Cambiar contraseña
      if FAuthService.ChangePassword(LUsuarioID, LOldPassword, LNewPassword) then
      begin
        Render(TJSONObject.Create.AddPair('message', 'Contraseña cambiada correctamente'), HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Contraseña actual incorrecta'), HTTP_STATUS.BadRequest);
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

procedure TAuthController.ResetPassword;
var
  LJSON: TJSONObject;
  LEmail: string;
begin
  try
    LJSON := Context.Request.BodyAsJSONObject;
    try
      // Obtener email
      if not LJSON.TryGetValue<string>('email', LEmail) then
      begin
        Render(TJSONObject.Create.AddPair('error', 'Email requerido'), HTTP_STATUS.BadRequest);
        Exit;
      end;
      
      // Enviar email de recuperación (simulado)
      if FAuthService.SendPasswordResetEmail(LEmail) then
      begin
        Render(TJSONObject.Create.AddPair('message', 'Email de recuperación enviado'), HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('error', 'Email no encontrado'), HTTP_STATUS.NotFound);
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

procedure TAuthController.ValidateToken;
var
  LAuthorization: string;
  LToken: string;
  LIsValid: Boolean;
begin
  try
    // Obtener token del header
    LAuthorization := Context.Request.Headers['Authorization'];
    if LAuthorization.StartsWith('Bearer ') then
    begin
      LToken := LAuthorization.Substring(7);
      
      // Validar token
      LIsValid := FJWTService.ValidateToken(LToken);
      
      if LIsValid then
      begin
        Render(TJSONObject.Create.AddPair('valid', TJSONBool.Create(True)), HTTP_STATUS.OK);
      end
      else
      begin
        Render(TJSONObject.Create.AddPair('valid', TJSONBool.Create(False))
                                  .AddPair('error', 'Token inválido o expirado'), HTTP_STATUS.Unauthorized);
      end;
    end
    else
    begin
      Render(TJSONObject.Create.AddPair('error', 'Token no proporcionado'), HTTP_STATUS.BadRequest);
    end;
    
  except
    on E: Exception do
    begin
      Render(TJSONObject.Create.AddPair('error', E.Message), HTTP_STATUS.InternalServerError);
    end;
  end;
end;

end.