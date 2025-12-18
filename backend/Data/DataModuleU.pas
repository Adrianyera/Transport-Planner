unit DataModuleU;

interface

uses
  System.SysUtils, System.Classes, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Error, FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.MySQL,
  FireDAC.Phys.MySQLDef, FireDAC.VCLUI.Wait, FireDAC.Comp.Client,
  MyDAC.Data.DBMySQL, MyAccess, Data.DB, System.JSON;

type
  TDataModule1 = class(TDataModule)
    FDConnection: TFDConnection;
    FDPhysMySQLDriverLink: TFDPhysMySQLDriverLink;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    { Private declarations }
    FMyConnection: TMyConnection;
  public
    { Public declarations }
    property MyConnection: TMyConnection read FMyConnection;
    
    procedure ConnectToDatabase(const Server, Port, Database, Username, Password: string);
    procedure DisconnectFromDatabase;
    function IsConnected: Boolean;
    
    // Métodos de utilidad para ejecutar consultas
    function ExecuteQuery(const SQL: string; Params: TJSONArray = nil): TJSONArray;
    function ExecuteCommand(const SQL: string; Params: TJSONArray = nil): Integer;
    function ExecuteStoredProc(const ProcName: string; Params: TJSONArray = nil): TJSONArray;
    
    // Transacciones
    procedure BeginTransaction;
    procedure CommitTransaction;
    procedure RollbackTransaction;
    
    // Métodos específicos
    function GetServiciosPorEstadoZona(Estado: string; ZonaID: Integer): TJSONArray;
    function AsignarServicioAChofer(ServicioID, ChoferID, ResponsableID: Integer; Notas: string): Boolean;
    function CambiarEstadoServicio(ServicioID: Integer; NuevoEstado: string; UsuarioID: Integer; 
                                   Notas: string; Latitud, Longitud: Double): Boolean;
    function GetDashboardData(UsuarioID: Integer; Rol: string; ZonaID: Integer): TJSONObject;
  end;

var
  DataModule1: TDataModule1;

implementation

{%CLASSGROUP 'System.Classes.TPersistent'}

{$R *.dfm}

procedure TDataModule1.DataModuleCreate(Sender: TObject);
begin
  FMyConnection := TMyConnection.Create(nil);
  FMyConnection.LoginPrompt := False;
  FMyConnection.Options.UseUnicode := True;
  FMyConnection.Options.Charset := 'utf8mb4';
  FMyConnection.Options.Collation := 'utf8mb4_unicode_ci';
end;

procedure TDataModule1.DataModuleDestroy(Sender: TObject);
begin
  DisconnectFromDatabase;
  FreeAndNil(FMyConnection);
end;

procedure TDataModule1.ConnectToDatabase(const Server, Port, Database, Username, Password: string);
begin
  try
    DisconnectFromDatabase;
    
    // Configurar conexión MyDAC
    FMyConnection.Server := Server;
    FMyConnection.Port := StrToInt(Port);
    FMyConnection.Database := Database;
    FMyConnection.Username := Username;
    FMyConnection.Password := Password;
    
    // Configurar conexión FireDAC como backup
    FDConnection.Params.Values['DriverID'] := 'MySQL';
    FDConnection.Params.Values['Server'] := Server;
    FDConnection.Params.Values['Port'] := Port;
    FDConnection.Params.Values['Database'] := Database;
    FDConnection.Params.Values['User_Name'] := Username;
    FDConnection.Params.Values['Password'] := Password;
    FDConnection.Params.Values['UseUnicode'] := 'True';
    FDConnection.Params.Values['Charset'] := 'utf8mb4';
    
    // Conectar
    FMyConnection.Connect;
    FDConnection.Connected := True;
    
    // Configurar opciones de conexión
    FMyConnection.Options.UseUnicode := True;
    FMyConnection.Options.Charset := 'utf8mb4';
    FMyConnection.Options.Collation := 'utf8mb4_unicode_ci';
    FMyConnection.Options.Protocol := mpDefault;
    FMyConnection.Options.Compression := True;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error connecting to database: ' + E.Message);
    end;
  end;
end;

procedure TDataModule1.DisconnectFromDatabase;
begin
  if FMyConnection.Connected then
    FMyConnection.Disconnect;
    
  if FDConnection.Connected then
    FDConnection.Connected := False;
end;

function TDataModule1.IsConnected: Boolean;
begin
  Result := FMyConnection.Connected and FDConnection.Connected;
end;

procedure TDataModule1.BeginTransaction;
begin
  FMyConnection.StartTransaction;
end;

procedure TDataModule1.CommitTransaction;
begin
  FMyConnection.Commit;
end;

procedure TDataModule1.RollbackTransaction;
begin
  FMyConnection.Rollback;
end;

function TDataModule1.ExecuteQuery(const SQL: string; Params: TJSONArray): TJSONArray;
var
  qry: TMyQuery;
  i: Integer;
  jsonResult: TJSONArray;
  jsonObject: TJSONObject;
  field: TField;
begin
  qry := TMyQuery.Create(nil);
  try
    qry.Connection := FMyConnection;
    qry.SQL.Text := SQL;
    
    // Asignar parámetros
    if Assigned(Params) and (Params.Count > 0) then
    begin
      for i := 0 to Params.Count - 1 do
      begin
        if Params.Items[i] is TJSONObject then
        begin
          with TJSONObject(Params.Items[i]) do
          begin
            qry.ParamByName(GetValue('name').Value).Value := GetValue('value').Value;
          end;
        end;
      end;
    end;
    
    qry.Open;
    
    jsonResult := TJSONArray.Create;
    try
      while not qry.Eof do
      begin
        jsonObject := TJSONObject.Create;
        for field in qry.Fields do
        begin
          case field.DataType of
            ftString, ftWideString, ftMemo, ftWideMemo:
              jsonObject.AddPair(field.FieldName, field.AsString);
            ftInteger, ftWord, ftSmallint, ftLargeint:
              jsonObject.AddPair(field.FieldName, TJSONNumber.Create(field.AsInteger));
            ftFloat, ftCurrency, ftBCD, ftFMTBcd:
              jsonObject.AddPair(field.FieldName, TJSONNumber.Create(field.AsFloat));
            ftDate, ftTime, ftDateTime, ftTimeStamp:
              jsonObject.AddPair(field.FieldName, FormatDateTime('yyyy-mm-dd hh:nn:ss', field.AsDateTime));
            ftBoolean:
              jsonObject.AddPair(field.FieldName, TJSONBool.Create(field.AsBoolean));
          else
            jsonObject.AddPair(field.FieldName, field.AsString);
          end;
        end;
        jsonResult.AddElement(jsonObject);
        qry.Next;
      end;
      
      Result := jsonResult.Clone as TJSONArray;
    finally
      jsonResult.Free;
    end;
    
  finally
    qry.Free;
  end;
end;

function TDataModule1.ExecuteCommand(const SQL: string; Params: TJSONArray): Integer;
var
  cmd: TMyCommand;
  i: Integer;
begin
  cmd := TMyCommand.Create(nil);
  try
    cmd.Connection := FMyConnection;
    cmd.SQL.Text := SQL;
    
    // Asignar parámetros
    if Assigned(Params) and (Params.Count > 0) then
    begin
      for i := 0 to Params.Count - 1 do
      begin
        if Params.Items[i] is TJSONObject then
        begin
          with TJSONObject(Params.Items[i]) do
          begin
            cmd.ParamByName(GetValue('name').Value).Value := GetValue('value').Value;
          end;
        end;
      end;
    end;
    
    cmd.Execute;
    Result := cmd.RowsAffected;
    
  finally
    cmd.Free;
  end;
end;

function TDataModule1.ExecuteStoredProc(const ProcName: string; Params: TJSONArray): TJSONArray;
var
  sp: TMyStoredProc;
  i: Integer;
  jsonResult: TJSONArray;
begin
  sp := TMyStoredProc.Create(nil);
  try
    sp.Connection := FMyConnection;
    sp.StoredProcName := ProcName;
    
    // Asignar parámetros
    if Assigned(Params) and (Params.Count > 0) then
    begin
      for i := 0 to Params.Count - 1 do
      begin
        if Params.Items[i] is TJSONObject then
        begin
          with TJSONObject(Params.Items[i]) do
          begin
            sp.ParamByName(GetValue('name').Value).Value := GetValue('value').Value;
          end;
        end;
      end;
    end;
    
    sp.ExecProc;
    
    // Obtener resultados si hay
    if sp.Active then
    begin
      jsonResult := TJSONArray.Create;
      try
        // Procesar resultados
        Result := jsonResult.Clone as TJSONArray;
      finally
        jsonResult.Free;
      end;
    end
    else
      Result := nil;
      
  finally
    sp.Free;
  end;
end;

function TDataModule1.GetServiciosPorEstadoZona(Estado: string; ZonaID: Integer): TJSONArray;
var
  sql: string;
begin
  sql := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
         'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos, ' +
         'z.nombre as zona_nombre ' +
         'FROM servicios s ' +
         'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
         'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
         'LEFT JOIN zonas z ON s.zona_id = z.id ' +
         'WHERE s.estado = :estado';
  
  if ZonaID > 0 then
    sql := sql + ' AND s.zona_id = :zona_id';
    
  sql := sql + ' ORDER BY s.fecha_servicio DESC, s.prioridad DESC';
  
  Result := ExecuteQuery(sql, 
    TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'estado').AddPair('value', Estado)
    )
  );
end;

function TDataModule1.AsignarServicioAChofer(ServicioID, ChoferID, ResponsableID: Integer; Notas: string): Boolean;
var
  params: TJSONArray;
begin
  params := TJSONArray.Create(
    TJSONObject.Create.AddPair('name', 'p_servicio_id').AddPair('value', ServicioID),
    TJSONObject.Create.AddPair('name', 'p_chofer_id').AddPair('value', ChoferID),
    TJSONObject.Create.AddPair('name', 'p_responsable_id').AddPair('value', ResponsableID),
    TJSONObject.Create.AddPair('name', 'p_notas').AddPair('value', Notas)
  );
  
  try
    ExecuteStoredProc('AsignarServicioAChofer', params);
    Result := True;
  except
    Result := False;
  end;
end;

function TDataModule1.CambiarEstadoServicio(ServicioID: Integer; NuevoEstado: string; UsuarioID: Integer;
  Notas: string; Latitud, Longitud: Double): Boolean;
var
  params: TJSONArray;
begin
  params := TJSONArray.Create(
    TJSONObject.Create.AddPair('name', 'p_servicio_id').AddPair('value', ServicioID),
    TJSONObject.Create.AddPair('name', 'p_nuevo_estado').AddPair('value', NuevoEstado),
    TJSONObject.Create.AddPair('name', 'p_usuario_id').AddPair('value', UsuarioID),
    TJSONObject.Create.AddPair('name', 'p_notas').AddPair('value', Notas),
    TJSONObject.Create.AddPair('name', 'p_latitud').AddPair('value', Latitud),
    TJSONObject.Create.AddPair('name', 'p_longitud').AddPair('value', Longitud)
  );
  
  try
    ExecuteStoredProc('CambiarEstadoServicio', params);
    Result := True;
  except
    Result := False;
  end;
end;

function TDataModule1.GetDashboardData(UsuarioID: Integer; Rol: string; ZonaID: Integer): TJSONObject;
var
  qry: TMyQuery;
  jsonResult: TJSONObject;
  serviciosPorEstado: TJSONArray;
  serviciosPorChofer: TJSONArray;
  jsonItem: TJSONObject;
begin
  jsonResult := TJSONObject.Create;
  serviciosPorEstado := TJSONArray.Create;
  serviciosPorChofer := TJSONArray.Create;
  
  qry := TMyQuery.Create(nil);
  try
    qry.Connection := FMyConnection;
    
    // Servicios por estado
    qry.SQL.Text := 'SELECT estado, COUNT(*) as total ' +
                    'FROM servicios ' +
                    'WHERE (:rol = ''ADMIN'' OR zona_id = :zona_id) ' +
                    'AND fecha_servicio = CURDATE() ' +
                    'GROUP BY estado';
    qry.ParamByName('rol').AsString := Rol;
    qry.ParamByName('zona_id').AsInteger := ZonaID;
    qry.Open;
    
    while not qry.Eof do
    begin
      jsonItem := TJSONObject.Create;
      jsonItem.AddPair('estado', qry.FieldByName('estado').AsString);
      jsonItem.AddPair('total', TJSONNumber.Create(qry.FieldByName('total').AsInteger));
      serviciosPorEstado.AddElement(jsonItem);
      qry.Next;
    end;
    qry.Close;
    
    // Servicios por chofer (solo para admin y responsables)
    if Rol in ['ADMIN', 'RESPONSABLE_ZONA'] then
    begin
      qry.SQL.Text := 'SELECT u.nombre, u.apellidos, COUNT(s.id) as total_servicios ' +
                      'FROM usuarios u ' +
                      'LEFT JOIN servicios s ON u.id = s.chofer_asignado_id ' +
                      'AND s.estado IN (''ASIGNADO'', ''EN_CURSO'') ' +
                      'AND s.fecha_servicio = CURDATE() ' +
                      'WHERE u.rol = ''CHOFER'' AND u.activo = TRUE ' +
                      'AND (:rol = ''ADMIN'' OR u.zona_id = :zona_id) ' +
                      'GROUP BY u.id, u.nombre, u.apellidos';
      qry.ParamByName('rol').AsString := Rol;
      qry.ParamByName('zona_id').AsInteger := ZonaID;
      qry.Open;
      
      while not qry.Eof do
      begin
        jsonItem := TJSONObject.Create;
        jsonItem.AddPair('nombre', qry.FieldByName('nombre').AsString);
        jsonItem.AddPair('apellidos', qry.FieldByName('apellidos').AsString);
        jsonItem.AddPair('total_servicios', TJSONNumber.Create(qry.FieldByName('total_servicios').AsInteger));
        serviciosPorChofer.AddElement(jsonItem);
        qry.Next;
      end;
      qry.Close;
    end;
    
    // Servicios urgentes de hoy
    qry.SQL.Text := 'SELECT COUNT(*) as urgentes_hoy ' +
                    'FROM servicios ' +
                    'WHERE prioridad = ''URGENTE'' ' +
                    'AND fecha_servicio = CURDATE() ' +
                    'AND estado IN (''PENDIENTE'', ''ASIGNADO'') ' +
                    'AND (:rol = ''ADMIN'' OR zona_id = :zona_id)';
    qry.ParamByName('rol').AsString := Rol;
    qry.ParamByName('zona_id').AsInteger := ZonaID;
    qry.Open;
    
    jsonResult.AddPair('servicios_por_estado', serviciosPorEstado);
    jsonResult.AddPair('servicios_por_chofer', serviciosPorChofer);
    jsonResult.AddPair('urgentes_hoy', TJSONNumber.Create(qry.FieldByName('urgentes_hoy').AsInteger));
    
    Result := jsonResult;
    
  finally
    qry.Free;
  end;
end;

end.