unit AuthServiceU;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.DateUtils,
  Data.DB, BCrypt, CommonsU, EntitiesU, DataModuleU;

type
  TAuthService = class
  private
    FDataModule: TDataModule1;
  public
    constructor Create;
    destructor Destroy; override;
    
    function Authenticate(const Email, Password: string): TUsuario;
    function GetUsuarioByID(ID: Integer): TUsuario;
    function GetUsuarioByEmail(Email: string): TUsuario;
    function UpdateLastAccess(UsuarioID: Integer): Boolean;
    function ResetFailedAttempts(UsuarioID: Integer): Boolean;
    function IncrementFailedAttempts(UsuarioID: Integer): Boolean;
    function ChangePassword(UsuarioID: Integer; const OldPassword, NewPassword: string): Boolean;
    function SendPasswordResetEmail(const Email: string): Boolean;
    procedure LogoutSession(SessionID: string);
    
    // Métodos de utilidad
    function HashPassword(const Password: string): string;
    function VerifyPassword(const Password, Hash: string): Boolean;
    function GenerateRandomPassword(Length: Integer = 8): string;
  end;

implementation

uses
  System.NetEncoding, System.Hash;

{ TAuthService }

constructor TAuthService.Create;
begin
  inherited;
  FDataModule := TDataModule1.Create(nil);
end;

destructor TAuthService.Destroy;
begin
  FreeAndNil(FDataModule);
  inherited;
end;

function TAuthService.Authenticate(const Email, Password: string): TUsuario;
var
  LUsuario: TUsuario;
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONArray;
  LJSON: TJSONObject;
begin
  Result := nil;
  
  try
    // Buscar usuario por email
    LSQL := 'SELECT * FROM usuarios WHERE email = :email AND activo = TRUE';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'email').AddPair('value', Email)
    );
    
    try
      LResult := FDataModule.ExecuteQuery(LSQL, LParams);
      if Assigned(LResult) and (LResult.Count > 0) then
      begin
        LJSON := TJSONObject(LResult.Items[0]);
        
        // Verificar contraseña
        if VerifyPassword(Password, LJSON.GetValue<string>('password_hash', '')) then
        begin
          // Crear objeto usuario
          LUsuario := TUsuario.Create;
          LUsuario.ID := LJSON.GetValue<Integer>('id', 0);
          LUsuario.Codigo := LJSON.GetValue<string>('codigo', '');
          LUsuario.Nombre := LJSON.GetValue<string>('nombre', '');
          LUsuario.Apellidos := LJSON.GetValue<string>('apellidos', '');
          LUsuario.Email := LJSON.GetValue<string>('email', '');
          LUsuario.Telefono := LJSON.GetValue<string>('telefono', '');
          LUsuario.PasswordHash := LJSON.GetValue<string>('password_hash', '');
          LUsuario.Rol := StringToTRolUsuario(LJSON.GetValue<string>('rol', 'CHOFER'));
          LUsuario.ZonaID := LJSON.GetValue<Integer>('zona_id', 0);
          LUsuario.Activo := LJSON.GetValue<Boolean>('activo', True);
          LUsuario.FechaBaja := ISO8601ToDate(LJSON.GetValue<string>('fecha_baja', ''));
          LUsuario.UltimoAcceso := ISO8601ToDate(LJSON.GetValue<string>('ultimo_acceso', ''));
          LUsuario.IntentosFallidos := LJSON.GetValue<Integer>('intentos_fallidos', 0);
          LUsuario.BloqueadoHasta := ISO8601ToDate(LJSON.GetValue<string>('bloqueado_hasta', ''));
          LUsuario.FotoURL := LJSON.GetValue<string>('foto_url', '');
          LUsuario.DocumentoIdentidad := LJSON.GetValue<string>('documento_identidad', '');
          LUsuario.LicenciaConducir := LJSON.GetValue<string>('licencia_conducir', '');
          LUsuario.FechaCaducidadLicencia := ISO8601ToDate(LJSON.GetValue<string>('fecha_caducidad_licencia', ''));
          LUsuario.Notas := LJSON.GetValue<string>('notas', '');
          LUsuario.Version := LJSON.GetValue<Integer>('version', 1);
          LUsuario.CreatedAt := ISO8601ToDate(LJSON.GetValue<string>('fecha_alta', ''));
          LUsuario.UpdatedAt := ISO8601ToDate(LJSON.GetValue<string>('updated_at', ''));
          
          Result := LUsuario;
        end
        else
        begin
          // Contraseña incorrecta, incrementar intentos fallidos
          IncrementFailedAttempts(LJSON.GetValue<Integer>('id', 0));
        end;
      end;
      
    finally
      LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error en autenticación: ' + E.Message);
    end;
  end;
end;

function TAuthService.GetUsuarioByID(ID: Integer): TUsuario;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONArray;
  LJSON: TJSONObject;
begin
  Result := nil;
  
  try
    LSQL := 'SELECT * FROM usuarios WHERE id = :id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', ID)
    );
    
    try
      LResult := FDataModule.ExecuteQuery(LSQL, LParams);
      if Assigned(LResult) and (LResult.Count > 0) then
      begin
        LJSON := TJSONObject(LResult.Items[0]);
        
        Result := TUsuario.Create;
        Result.ID := LJSON.GetValue<Integer>('id', 0);
        Result.Codigo := LJSON.GetValue<string>('codigo', '');
        Result.Nombre := LJSON.GetValue<string>('nombre', '');
        Result.Apellidos := LJSON.GetValue<string>('apellidos', '');
        Result.Email := LJSON.GetValue<string>('email', '');
        Result.Telefono := LJSON.GetValue<string>('telefono', '');
        Result.PasswordHash := LJSON.GetValue<string>('password_hash', '');
        Result.Rol := StringToTRolUsuario(LJSON.GetValue<string>('rol', 'CHOFER'));
        Result.ZonaID := LJSON.GetValue<Integer>('zona_id', 0);
        Result.Activo := LJSON.GetValue<Boolean>('activo', True);
        Result.FechaBaja := ISO8601ToDate(LJSON.GetValue<string>('fecha_baja', ''));
        Result.UltimoAcceso := ISO8601ToDate(LJSON.GetValue<string>('ultimo_acceso', ''));
        Result.IntentosFallidos := LJSON.GetValue<Integer>('intentos_fallidos', 0);
        Result.BloqueadoHasta := ISO8601ToDate(LJSON.GetValue<string>('bloqueado_hasta', ''));
        Result.FotoURL := LJSON.GetValue<string>('foto_url', '');
        Result.DocumentoIdentidad := LJSON.GetValue<string>('documento_identidad', '');
        Result.LicenciaConducir := LJSON.GetValue<string>('licencia_conducir', '');
        Result.FechaCaducidadLicencia := ISO8601ToDate(LJSON.GetValue<string>('fecha_caducidad_licencia', ''));
        Result.Notas := LJSON.GetValue<string>('notas', '');
        Result.Version := LJSON.GetValue<Integer>('version', 1);
        Result.CreatedAt := ISO8601ToDate(LJSON.GetValue<string>('fecha_alta', ''));
        Result.UpdatedAt := ISO8601ToDate(LJSON.GetValue<string>('updated_at', ''));
      end;
      
    finally
      LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo usuario: ' + E.Message);
    end;
  end;
end;

function TAuthService.GetUsuarioByEmail(Email: string): TUsuario;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONArray;
  LJSON: TJSONObject;
begin
  Result := nil;
  
  try
    LSQL := 'SELECT * FROM usuarios WHERE email = :email';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'email').AddPair('value', Email)
    );
    
    try
      LResult := FDataModule.ExecuteQuery(LSQL, LParams);
      if Assigned(LResult) and (LResult.Count > 0) then
      begin
        LJSON := TJSONObject(LResult.Items[0]);
        
        Result := TUsuario.Create;
        Result.ID := LJSON.GetValue<Integer>('id', 0);
        Result.Codigo := LJSON.GetValue<string>('codigo', '');
        Result.Nombre := LJSON.GetValue<string>('nombre', '');
        Result.Apellidos := LJSON.GetValue<string>('apellidos', '');
        Result.Email := LJSON.GetValue<string>('email', '');
        Result.Telefono := LJSON.GetValue<string>('telefono', '');
        Result.PasswordHash := LJSON.GetValue<string>('password_hash', '');
        Result.Rol := StringToTRolUsuario(LJSON.GetValue<string>('rol', 'CHOFER'));
        Result.ZonaID := LJSON.GetValue<Integer>('zona_id', 0);
        Result.Activo := LJSON.GetValue<Boolean>('activo', True);
      end;
      
    finally
      LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo usuario por email: ' + E.Message);
    end;
  end;
end;

function TAuthService.UpdateLastAccess(UsuarioID: Integer): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    LSQL := 'UPDATE usuarios SET ultimo_acceso = NOW() WHERE id = :id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', UsuarioID)
    );
    
    try
      Result := FDataModule.ExecuteCommand(LSQL, LParams) > 0;
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      Result := False;
    end;
  end;
end;

function TAuthService.ResetFailedAttempts(UsuarioID: Integer): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    LSQL := 'UPDATE usuarios SET intentos_fallidos = 0, bloqueado_hasta = NULL WHERE id = :id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', UsuarioID)
    );
    
    try
      Result := FDataModule.ExecuteCommand(LSQL, LParams) > 0;
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      Result := False;
    end;
  end;
end;

function TAuthService.IncrementFailedAttempts(UsuarioID: Integer): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
  LMaxIntentos: Integer;
  LBloquearHasta: TDateTime;
begin
  try
    LMaxIntentos := 5; // Máximo de intentos antes de bloquear
    
    // Obtener intentos actuales
    LSQL := 'SELECT intentos_fallidos FROM usuarios WHERE id = :id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', UsuarioID)
    );
    
    try
      // Incrementar intentos
      LSQL := 'UPDATE usuarios SET intentos_fallidos = intentos_fallidos + 1 WHERE id = :id';
      FDataModule.ExecuteCommand(LSQL, LParams);
      
      // Verificar si se debe bloquear
      if GetUsuarioByID(UsuarioID).IntentosFallidos >= LMaxIntentos then
      begin
        LBloquearHasta := IncMinute(Now, 30); // Bloquear por 30 minutos
        LSQL := 'UPDATE usuarios SET bloqueado_hasta = :bloqueado_hasta WHERE id = :id';
        LParams.Free;
        LParams := TJSONArray.Create(
          TJSONObject.Create.AddPair('name', 'id').AddPair('value', UsuarioID),
          TJSONObject.Create.AddPair('name', 'bloqueado_hasta').AddPair('value', FormatDateTime('yyyy-mm-dd hh:nn:ss', LBloquearHasta))
        );
        FDataModule.ExecuteCommand(LSQL, LParams);
      end;
      
      Result := True;
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      Result := False;
    end;
  end;
end;

function TAuthService.ChangePassword(UsuarioID: Integer; const OldPassword, NewPassword: string): Boolean;
var
  LUsuario: TUsuario;
  LSQL: string;
  LParams: TJSONArray;
begin
  Result := False;
  
  try
    // Obtener usuario
    LUsuario := GetUsuarioByID(UsuarioID);
    if not Assigned(LUsuario) then
      Exit;
      
    try
      // Verificar contraseña actual
      if not VerifyPassword(OldPassword, LUsuario.PasswordHash) then
        Exit;
        
      // Actualizar contraseña
      LSQL := 'UPDATE usuarios SET password_hash = :password_hash WHERE id = :id';
      LParams := TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'id').AddPair('value', UsuarioID),
        TJSONObject.Create.AddPair('name', 'password_hash').AddPair('value', HashPassword(NewPassword))
      );
      
      try
        Result := FDataModule.ExecuteCommand(LSQL, LParams) > 0;
      finally
        LParams.Free;
      end;
      
    finally
      LUsuario.Free;
    end;
    
  except
    on E: Exception do
    begin
      Result := False;
    end;
  end;
end;

function TAuthService.SendPasswordResetEmail(const Email: string): Boolean;
var
  LUsuario: TUsuario;
  LToken: string;
  LSQL: string;
  LParams: TJSONArray;
begin
  Result := False;
  
  try
    // Buscar usuario
    LUsuario := GetUsuarioByEmail(Email);
    if not Assigned(LUsuario) then
      Exit;
      
    try
      // Generar token de recuperación
      LToken := TNetEncoding.Base64.Encode(
        THashSHA2.GetHashString(Email + LUsuario.ID.ToString + DateTimeToStr(Now))
      );
      
      // Guardar token en base de datos (tabla de recuperación de contraseñas)
      LSQL := 'INSERT INTO password_resets (usuario_id, token, fecha_creacion) ' +
              'VALUES (:usuario_id, :token, NOW())';
      LParams := TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'usuario_id').AddPair('value', LUsuario.ID),
        TJSONObject.Create.AddPair('name', 'token').AddPair('value', LToken)
      );
      
      try
        FDataModule.ExecuteCommand(LSQL, LParams);
        
        // En producción aquí se enviaría el email real
        // Por ahora solo simulamos el envío
        Result := True;
        
      finally
        LParams.Free;
      end;
      
    finally
      LUsuario.Free;
    end;
    
  except
    on E: Exception do
    begin
      Result := False;
    end;
  end;
end;

procedure TAuthService.LogoutSession(SessionID: string);
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    // Invalidar sesión en base de datos
    LSQL := 'UPDATE sesiones_web SET estado = ''EXPIRADA'' WHERE id = :session_id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'session_id').AddPair('value', SessionID)
    );
    
    try
      FDataModule.ExecuteCommand(LSQL, LParams);
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      // Silenciar error de logout
    end;
  end;
end;

function TAuthService.HashPassword(const Password: string): string;
begin
  // Usar BCrypt para hashear la contraseña
  Result := TBCrypt.HashPassword(Password, TBCrypt.GenerateSalt);
end;

function TAuthService.VerifyPassword(const Password, Hash: string): Boolean;
begin
  // Verificar contraseña con BCrypt
  Result := TBCrypt.CheckPassword(Password, Hash);
end;

function TAuthService.GenerateRandomPassword(Length: Integer): string;
var
  i: Integer;
  LChars: string;
  LRandom: Integer;
begin
  // Caracteres permitidos
  LChars := 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*';
  
  Result := '';
  Randomize;
  
  for i := 1 to Length do
  begin
    LRandom := Random(Length(LChars)) + 1;
    Result := Result + LChars[LRandom];
  end;
end;

end.