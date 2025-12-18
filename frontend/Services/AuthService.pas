unit AuthService;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.DateUtils,
  WEBLib.REST, WEBLib.Storage, WEBLib.Crypto,
  UserModel;

type
  TAuthCallback = reference to procedure(Response: TJSONObject);
  TAuthErrorCallback = reference to procedure(Error: string);
  TAuthSuccessCallback = reference to procedure(Success: Boolean);
  TAuthStringCallback = reference to procedure(Msg: string);

  TAuthService = class
  private
    FRESTClient: TWebRESTClient;
    FStorageService: TWebLocalStorageService;
    FCurrentUser: TUser;
    FToken: string;
    FRefreshToken: string;
    FTokenExpiry: TDateTime;
    
    procedure SetAuthToken(const Token: string);
    procedure SetRefreshToken(const Token: string);
    procedure SetCurrentUser(UserData: TJSONObject);
    procedure UpdateTokenExpiry(ExpiresIn: Integer);
    function IsTokenExpired: Boolean;
    
  public
    constructor Create;
    destructor Destroy; override;
    
    // Authentication methods
    procedure Login(const Email, Password: string; RememberMe: Boolean; 
                    SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
    procedure Logout(SuccessCallback: TAuthSuccessCallback; ErrorCallback: TAuthErrorCallback);
    procedure RefreshToken(SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
    procedure ValidateToken(SuccessCallback: TAuthSuccessCallback; ErrorCallback: TAuthErrorCallback);
    
    // User management
    procedure GetCurrentUser(SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
    procedure UpdateProfile(ProfileData: TJSONObject; SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
    procedure ChangePassword(const OldPassword, NewPassword: string; SuccessCallback: TAuthStringCallback; ErrorCallback: TAuthErrorCallback);
    procedure ForgotPassword(const Email: string; SuccessCallback: TAuthStringCallback; ErrorCallback: TAuthErrorCallback);
    
    // Session management
    function IsAuthenticated: Boolean;
    function GetCurrentUserObject: TUser;
    procedure ClearSession;
    
    // Remember me functionality
    function HasRememberedEmail: Boolean;
    function GetRememberedEmail: string;
    procedure SetRememberedEmail(const Email: string);
    procedure ClearRememberedEmail;
    
    // Token management
    function GetAuthToken: string;
    function GetRefreshToken: string;
    procedure ClearTokens;
    
    // Permissions
    function HasPermission(const Permission: string): Boolean;
    function IsAdmin: Boolean;
    function IsResponsableZona: Boolean;
    function IsChofer: Boolean;
    function IsOficina: Boolean;
    
  end;

implementation

uses
  System.NetEncoding;

{ TAuthService }

constructor TAuthService.Create;
begin
  inherited;
  
  FRESTClient := TWebRESTClient.Create(nil);
  FStorageService := TWebLocalStorageService.Create;
  FCurrentUser := nil;
  FToken := '';
  FRefreshToken := '';
  FTokenExpiry := 0;
  
  // Load stored session
  LoadStoredSession;
end;

destructor TAuthService.Destroy;
begin
  FreeAndNil(FCurrentUser);
  FreeAndNil(FRESTClient);
  FreeAndNil(FStorageService);
  
  inherited;
end;

procedure TAuthService.Login(const Email, Password: string; RememberMe: Boolean;
  SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
var
  LRequest: TJSONObject;
  LHeaders: TStringList;
begin
  try
    // Prepare request
    LRequest := TJSONObject.Create;
    try
      LRequest.AddPair('email', Email);
      LRequest.AddPair('password', Password);
      
      // Set headers
      LHeaders := TStringList.Create;
      try
        LHeaders.Values['Content-Type'] := 'application/json';
        
        // Make request
        FRESTClient.Post(
          '/api/auth/login',
          LHeaders,
          LRequest.ToJSON,
          procedure(Response: string)
          begin
            try
              var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
              try
                if Assigned(LResponse) then
                begin
                  if LResponse.GetValue<Boolean>('success', False) then
                  begin
                    // Store tokens
                    SetAuthToken(LResponse.GetValue<string>('access_token', ''));
                    SetRefreshToken(LResponse.GetValue<string>('refresh_token', ''));
                    UpdateTokenExpiry(LResponse.GetValue<Integer>('expires_in', 3600));
                    
                    // Store user data
                    SetCurrentUser(LResponse.GetValue<TJSONObject>('user', nil));
                    
                    // Handle remember me
                    if RememberMe then
                    begin
                      SetRememberedEmail(Email);
                    end
                    else
                    begin
                      ClearRememberedEmail;
                    end;
                    
                    // Call success callback
                    if Assigned(SuccessCallback) then
                    begin
                      SuccessCallback(LResponse);
                    end;
                  end
                  else
                  begin
                    // Handle error
                    var LError := LResponse.GetValue<string>('error', 'Login failed');
                    if Assigned(ErrorCallback) then
                    begin
                      ErrorCallback(LError);
                    end;
                  end;
                end
                else
                begin
                  if Assigned(ErrorCallback) then
                  begin
                    ErrorCallback('Invalid response format');
                  end;
                end;
              finally
                LResponse.Free;
              end;
            except
              on E: Exception do
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Error parsing response: ' + E.Message);
                end;
              end;
            end;
          end,
          procedure(Error: string)
          begin
            if Assigned(ErrorCallback) then
            begin
              ErrorCallback(Error);
            end;
          end
        );
        
      finally
        LHeaders.Free;
      end;
      
    finally
      LRequest.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error during login: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.Logout(SuccessCallback: TAuthSuccessCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
begin
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Authorization'] := 'Bearer ' + FToken;
      LHeaders.Values['Content-Type'] := 'application/json';
      
      FRESTClient.Post(
        '/api/auth/logout',
        LHeaders,
        '',
        procedure(Response: string)
        begin
          try
            // Clear session regardless of response
            ClearSession;
            
            if Assigned(SuccessCallback) then
            begin
              SuccessCallback(True);
            end;
          except
            on E: Exception do
            begin
              if Assigned(ErrorCallback) then
              begin
                ErrorCallback('Error during logout: ' + E.Message);
              end;
            end;
          end;
        end,
        procedure(Error: string)
        begin
          // Clear session even if request fails
          ClearSession;
          
          if Assigned(SuccessCallback) then
          begin
            SuccessCallback(True);
          end;
        end
      );
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error during logout: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.RefreshToken(SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
  LRequest: TJSONObject;
begin
  if FRefreshToken.IsEmpty then
  begin
    if Assigned(ErrorCallback) then
    begin
      ErrorCallback('No refresh token available');
    end;
    Exit;
  end;
  
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Content-Type'] := 'application/json';
      
      LRequest := TJSONObject.Create;
      try
        LRequest.AddPair('refresh_token', FRefreshToken);
        
        FRESTClient.Post(
          '/api/auth/refresh',
          LHeaders,
          LRequest.ToJSON,
          procedure(Response: string)
          begin
            try
              var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
              try
                if Assigned(LResponse) and LResponse.GetValue<Boolean>('success', False) then
                begin
                  // Update tokens
                  SetAuthToken(LResponse.GetValue<string>('access_token', ''));
                  SetRefreshToken(LResponse.GetValue<string>('refresh_token', ''));
                  UpdateTokenExpiry(LResponse.GetValue<Integer>('expires_in', 3600));
                  
                  if Assigned(SuccessCallback) then
                  begin
                    SuccessCallback(LResponse);
                  end;
                end
                else
                begin
                  // Refresh failed, clear session
                  ClearSession;
                  
                  if Assigned(ErrorCallback) then
                  begin
                    ErrorCallback('Token refresh failed');
                  end;
                end;
              finally
                LResponse.Free;
              end;
            except
              on E: Exception do
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Error parsing refresh response: ' + E.Message);
                end;
              end;
            end;
          end,
          procedure(Error: string)
          begin
            // Refresh failed, clear session
            ClearSession;
            
            if Assigned(ErrorCallback) then
            begin
              ErrorCallback(Error);
            end;
          end
        );
        
      finally
        LRequest.Free;
      end;
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error refreshing token: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.ValidateToken(SuccessCallback: TAuthSuccessCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
begin
  if FToken.IsEmpty then
  begin
    if Assigned(ErrorCallback) then
    begin
      ErrorCallback('No token available');
    end;
    Exit;
  end;
  
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Authorization'] := 'Bearer ' + FToken;
      
      FRESTClient.Get(
        '/api/auth/validate',
        LHeaders,
        procedure(Response: string)
        begin
          try
            var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
            try
              if Assigned(LResponse) then
              begin
                var LValid := LResponse.GetValue<Boolean>('valid', False);
                
                if LValid then
                begin
                  if Assigned(SuccessCallback) then
                  begin
                    SuccessCallback(True);
                  end;
                end
                else
                begin
                  if Assigned(ErrorCallback) then
                  begin
                    ErrorCallback('Token is not valid');
                  end;
                end;
              end
              else
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Invalid validation response');
                end;
              end;
            finally
              LResponse.Free;
            end;
          except
            on E: Exception do
            begin
              if Assigned(ErrorCallback) then
              beginn
                ErrorCallback('Error parsing validation response: ' + E.Message);
              end;
            end;
          end;
        end,
        procedure(Error: string)
        begin
          if Assigned(ErrorCallback) then
          begin
            ErrorCallback(Error);
          end;
        end
      );
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error validating token: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.GetCurrentUser(SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
begin
  if IsTokenExpired then
  begin
    // Try to refresh token first
    RefreshToken(
      procedure(Response: TJSONObject)
      begin
        // Token refreshed, retry getting user
        GetCurrentUser(SuccessCallback, ErrorCallback);
      end,
      procedure(Error: string)
      begin
        // Refresh failed
        if Assigned(ErrorCallback) then
        begin
          ErrorCallback('Session expired');
        end;
      end
    );
    Exit;
  end;
  
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Authorization'] := 'Bearer ' + FToken;
      
      FRESTClient.Get(
        '/api/auth/me',
        LHeaders,
        procedure(Response: string)
        begin
          try
            var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
            try
              if Assigned(LResponse) then
              begin
                // Update current user
                SetCurrentUser(LResponse);
                
                if Assigned(SuccessCallback) then
                begin
                  SuccessCallback(LResponse);
                end;
              end
              else
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Invalid user response');
                end;
              end;
            finally
              LResponse.Free;
            end;
          except
            on E: Exception do
            begin
              if Assigned(ErrorCallback) then
              begin
                ErrorCallback('Error parsing user response: ' + E.Message);
              end;
            end;
          end;
        end,
        procedure(Error: string)
        begin
          if Assigned(ErrorCallback) then
          begin
            ErrorCallback(Error);
          end;
        end
      );
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error getting current user: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.UpdateProfile(ProfileData: TJSONObject; SuccessCallback: TAuthCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
begin
  if IsTokenExpired then
  begin
    RefreshToken(
      procedure(Response: TJSONObject)
      begin
        UpdateProfile(ProfileData, SuccessCallback, ErrorCallback);
      end,
      ErrorCallback
    );
    Exit;
  end;
  
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Authorization'] := 'Bearer ' + FToken;
      LHeaders.Values['Content-Type'] := 'application/json';
      
      FRESTClient.Put(
        '/api/auth/profile',
        LHeaders,
        ProfileData.ToJSON,
        procedure(Response: string)
        begin
          try
            var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
            try
              if Assigned(LResponse) then
              begin
                // Update current user
                SetCurrentUser(LResponse);
                
                if Assigned(SuccessCallback) then
                begin
                  SuccessCallback(LResponse);
                end;
              end
              else
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Invalid profile response');
                end;
              end;
            finally
              LResponse.Free;
            end;
          except
            on E: Exception do
            begin
              if Assigned(ErrorCallback) then
              begin
                ErrorCallback('Error parsing profile response: ' + E.Message);
              end;
            end;
          end;
        end,
        procedure(Error: string)
        begin
          if Assigned(ErrorCallback) then
          begin
            ErrorCallback(Error);
          end;
        end
      );
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error updating profile: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.ChangePassword(const OldPassword, NewPassword: string; SuccessCallback: TAuthStringCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
  LRequest: TJSONObject;
begin
  if IsTokenExpired then
  begin
    RefreshToken(
      procedure(Response: TJSONObject)
      begin
        ChangePassword(OldPassword, NewPassword, SuccessCallback, ErrorCallback);
      end,
      ErrorCallback
    );
    Exit;
  end;
  
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Authorization'] := 'Bearer ' + FToken;
      LHeaders.Values['Content-Type'] := 'application/json';
      
      LRequest := TJSONObject.Create;
      try
        LRequest.AddPair('old_password', OldPassword);
        LRequest.AddPair('new_password', NewPassword);
        
        FRESTClient.Post(
          '/api/auth/change-password',
          LHeaders,
          LRequest.ToJSON,
          procedure(Response: string)
          begin
            try
              var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
              try
                if Assigned(LResponse) and LResponse.GetValue<Boolean>('success', False) then
                begin
                  if Assigned(SuccessCallback) then
                  begin
                    SuccessCallback(LResponse.GetValue<string>('message', 'Password changed successfully'));
                  end;
                end
                else
                begin
                  if Assigned(ErrorCallback) then
                  begin
                    ErrorCallback(LResponse.GetValue<string>('error', 'Password change failed'));
                  end;
                end;
              finally
                LResponse.Free;
              end;
            except
              on E: Exception do
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Error parsing password response: ' + E.Message);
                end;
              end;
            end;
          end,
          procedure(Error: string)
          begin
            if Assigned(ErrorCallback) then
            begin
              ErrorCallback(Error);
            end;
          end
        );
        
      finally
        LRequest.Free;
      end;
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      begin
        ErrorCallback('Error changing password: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.ForgotPassword(const Email: string; SuccessCallback: TAuthStringCallback; ErrorCallback: TAuthErrorCallback);
var
  LHeaders: TStringList;
  LRequest: TJSONObject;
begin
  try
    LHeaders := TStringList.Create;
    try
      LHeaders.Values['Content-Type'] := 'application/json';
      
      LRequest := TJSONObject.Create;
      try
        LRequest.AddPair('email', Email);
        
        FRESTClient.Post(
          '/api/auth/reset-password',
          LHeaders,
          LRequest.ToJSON,
          procedure(Response: string)
          begin
            try
              var LResponse := TJSONObject.ParseJSONValue(Response) as TJSONObject;
              try
                if Assigned(LResponse) and LResponse.GetValue<Boolean>('success', False) then
                begin
                  if Assigned(SuccessCallback) then
                  begin
                    SuccessCallback(LResponse.GetValue<string>('message', 'Password reset email sent'));
                  end;
                end
                else
                begin
                  if Assigned(ErrorCallback) then
                  begin
                    ErrorCallback(LResponse.GetValue<string>('error', 'Password reset failed'));
                  end;
                end;
              finally
                LResponse.Free;
              end;
            except
              on E: Exception do
              begin
                if Assigned(ErrorCallback) then
                begin
                  ErrorCallback('Error parsing password reset response: ' + E.Message);
                end;
              end;
            end;
          end,
          procedure(Error: string)
          begin
            if Assigned(ErrorCallback) then
            begin
              ErrorCallback(Error);
            end;
          end
        );
        
      finally
        LRequest.Free;
      end;
      
    finally
      LHeaders.Free;
    end;
    
  except
    on E: Exception do
    begin
      if Assigned(ErrorCallback) then
      beginn
        ErrorCallback('Error sending password reset: ' + E.Message);
      end;
    end;
  end;
end;

procedure TAuthService.SetAuthToken(const Token: string);
begin
  FToken := Token;
  FStorageService.SetValue('auth_token', Token);
end;

procedure TAuthService.SetRefreshToken(const Token: string);
begin
  FRefreshToken := Token;
  FStorageService.SetValue('refresh_token', Token);
end;

procedure TAuthService.SetCurrentUser(UserData: TJSONObject);
begin
  FreeAndNil(FCurrentUser);
  
  if Assigned(UserData) then
  begin
    FCurrentUser := TUser.Create;
    FCurrentUser.ID := UserData.GetValue<Integer>('id', 0);
    FCurrentUser.Codigo := UserData.GetValue<string>('codigo', '');
    FCurrentUser.Nombre := UserData.GetValue<string>('nombre', '');
    FCurrentUser.Apellidos := UserData.GetValue<string>('apellidos', '');
    FCurrentUser.Email := UserData.GetValue<string>('email', '');
    FCurrentUser.Telefono := UserData.GetValue<string>('telefono', '');
    FCurrentUser.Rol := UserData.GetValue<string>('rol', '');
    FCurrentUser.ZonaID := UserData.GetValue<Integer>('zona_id', 0);
    FCurrentUser.Activo := UserData.GetValue<Boolean>('activo', True);
    FCurrentUser.FotoURL := UserData.GetValue<string>('foto_url', '');
    FCurrentUser.LicenciaValida := UserData.GetValue<Boolean>('licencia_valida', False);
    FCurrentUser.Bloqueado := UserData.GetValue<Boolean>('bloqueado', False);
  end;
  
  // Store user data
  if Assigned(UserData) then
  begin
    FStorageService.SetValue('current_user', UserData.ToJSON);
  end;
end;

procedure TAuthService.UpdateTokenExpiry(ExpiresIn: Integer);
begin
  FTokenExpiry := IncSecond(Now, ExpiresIn);
  FStorageService.SetValue('token_expiry', DateTimeToStr(FTokenExpiry));
end;

function TAuthService.IsTokenExpired: Boolean;
begin
  Result := (FTokenExpiry > 0) and (Now > FTokenExpiry);
end;

procedure TAuthService.LoadStoredSession;
var
  LUserData: TJSONObject;
begin
  // Load tokens
  FToken := FStorageService.GetValue('auth_token', '');
  FRefreshToken := FStorageService.GetValue('refresh_token', '');
  
  // Load token expiry
  var LExpiryStr := FStorageService.GetValue('token_expiry', '');
  if not LExpiryStr.IsEmpty then
  begin
    try
      FTokenExpiry := StrToDateTime(LExpiryStr);
    except
      FTokenExpiry := 0;
    end;
  end;
  
  // Load user data
  var LUserDataStr := FStorageService.GetValue('current_user', '');
  if not LUserDataStr.IsEmpty then
  begin
    try
      LUserData := TJSONObject.ParseJSONValue(LUserDataStr) as TJSONObject;
      try
        SetCurrentUser(LUserData);
      finally
        LUserData.Free;
      end;
    except
      // Ignore errors loading user data
    end;
  end;
end;

function TAuthService.IsAuthenticated: Boolean;
begin
  Result := (not FToken.IsEmpty) and (not IsTokenExpired) and Assigned(FCurrentUser);
end;

function TAuthService.GetCurrentUserObject: TUser;
begin
  Result := FCurrentUser;
end;

procedure TAuthService.ClearSession;
begin
  FreeAndNil(FCurrentUser);
  FToken := '';
  FRefreshToken := '';
  FTokenExpiry := 0;
  
  // Clear storage
  FStorageService.RemoveValue('auth_token');
  FStorageService.RemoveValue('refresh_token');
  FStorageService.RemoveValue('token_expiry');
  FStorageService.RemoveValue('current_user');
end;

function TAuthService.HasRememberedEmail: Boolean;
begin
  Result := not FStorageService.GetValue('remembered_email', '').IsEmpty;
end;

function TAuthService.GetRememberedEmail: string;
begin
  Result := FStorageService.GetValue('remembered_email', '');
end;

procedure TAuthService.SetRememberedEmail(const Email: string);
begin
  FStorageService.SetValue('remembered_email', Email);
end;

procedure TAuthService.ClearRememberedEmail;
begin
  FStorageService.RemoveValue('remembered_email');
end;

function TAuthService.GetAuthToken: string;
begin
  if IsTokenExpired and not FRefreshToken.IsEmpty then
  begin
    // Try to refresh token synchronously (for simplicity, in real app should be async)
    RefreshToken(nil, nil);
  end;
  
  Result := FToken;
end;

function TAuthService.GetRefreshToken: string;
begin
  Result := FRefreshToken;
end;

procedure TAuthService.ClearTokens;
begin
  FToken := '';
  FRefreshToken := '';
  FTokenExpiry := 0;
  
  FStorageService.RemoveValue('auth_token');
  FStorageService.RemoveValue('refresh_token');
  FStorageService.RemoveValue('token_expiry');
end;

function TAuthService.HasPermission(const Permission: string): Boolean;
begin
  Result := False;
  
  if not Assigned(FCurrentUser) then Exit;
  
  // Check based on role
  if Permission = 'admin' then
    Result := IsAdmin
  else if Permission = 'manage_users' then
    Result := IsAdmin
  else if Permission = 'manage_services' then
    Result := IsAdmin or IsResponsableZona
  else if Permission = 'assign_services' then
    Result := IsAdmin or IsResponsableZona
  else if Permission = 'view_all_services' then
    Result := IsAdmin or IsResponsableZona
  else if Permission = 'view_own_services' then
    Result := IsChofer
  else if Permission = 'update_service_status' then
    Result := IsAdmin or IsResponsableZona or IsChofer
  else if Permission = 'view_reports' then
    Result := IsAdmin or IsResponsableZona or IsOficina;
end;

function TAuthService.IsAdmin: Boolean;
begin
  Result := Assigned(FCurrentUser) and (FCurrentUser.Rol = 'ADMIN');
end;

function TAuthService.IsResponsableZona: Boolean;
begin
  Result := Assigned(FCurrentUser) and (FCurrentUser.Rol = 'RESPONSABLE_ZONA');
end;

function TAuthService.IsChofer: Boolean;
begin
  Result := Assigned(FCurrentUser) and (FCurrentUser.Rol = 'CHOFER');
end;

function TAuthService.IsOficina: Boolean;
begin
  Result := Assigned(FCurrentUser) and (FCurrentUser.Rol = 'OFICINA');
end;

end.