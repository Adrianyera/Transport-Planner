unit ServiciosServiceU;

interface

uses
  System.SysUtils, System.Classes, System.JSON, System.Generics.Collections,
  System.DateUtils, CommonsU, EntitiesU, DataModuleU, NotificationServiceU;

type
  TServiciosService = class
  private
    FDataModule: TDataModule1;
    FNotificationService: TNotificationService;
  public
    constructor Create;
    destructor Destroy; override;
    
    // Gestión de servicios
    function GetServicios(Page, PageSize: Integer; const Estado, Prioridad, Orden: string; out Total: Integer): TJSONArray;
    function GetServicioByID(ID: Integer): TJSONObject;
    function CreateServicio(Servicio: TServicio): TJSONObject;
    function UpdateServicio(Servicio: TServicio): TJSONObject;
    function DeleteServicio(ID: Integer; UsuarioID: Integer): Boolean;
    
    // Asignación de servicios
    function AsignarServicio(ServicioID, ChoferID, ResponsableID: Integer; const Notas: string): Boolean;
    function ReasignarServicio(ServicioID, NuevoChoferID, ResponsableID: Integer; const Notas: string): Boolean;
    function PlanificarServicios(ServicioIDs: TList<Integer>; ChoferID, ResponsableID: Integer; const Notas: string): Boolean;
    
    // Estados de servicios
    function CambiarEstado(ServicioID: Integer; const NuevoEstado: string; UsuarioID: Integer; 
                          const Notas: string; Latitud, Longitud: Double): Boolean;
    
    // Consultas específicas
    function GetServiciosByEstado(const Estado: string): TJSONArray;
    function GetServiciosByChofer(ChoferID: Integer): TJSONArray;
    function GetServiciosByZona(ZonaID: Integer): TJSONArray;
    function GetServiciosUrgentes: TJSONArray;
    function GetServiciosConFiltros(const Estado, Prioridad, FechaInicio, FechaFin, 
                                   Cliente, Chofer, Orden: string; Page, PageSize: Integer; out Total: Integer): TJSONArray;
    
    // Trazabilidad
    function GetEventosServicio(ServicioID: Integer): TJSONArray;
    function AddEventoServicio(ServicioID: Integer; const TipoEvento: string; UsuarioID: Integer;
                              const Notas: string; Latitud, Longitud: Double; 
                              DatosAdicionales: TJSONObject): Boolean;
    
    // Estadísticas
    function GetEstadisticas(UsuarioID: Integer; const FechaInicio, FechaFin: string): TJSONObject;
    
    // Métodos auxiliares
    function ServicioToJSON(Servicio: TServicio): TJSONObject;
    function JSONToServicio(JSON: TJSONObject): TServicio;
    function ValidarAsignacion(ServicioID, ChoferID: Integer; out MensajeError: string): Boolean;
    function TieneConflictoHorario(ChoferID: Integer; Fecha: TDate; HoraInicio, HoraFin: TTime): Boolean;
  end;

implementation

{ TServiciosService }

constructor TServiciosService.Create;
begin
  inherited;
  FDataModule := TDataModule1.Create(nil);
  FNotificationService := TNotificationService.Create;
end;

destructor TServiciosService.Destroy;
begin
  FreeAndNil(FNotificationService);
  FreeAndNil(FDataModule);
  inherited;
end;

function TServiciosService.GetServicios(Page, PageSize: Integer; const Estado, Prioridad, Orden: string; out Total: Integer): TJSONArray;
var
  LSQL: string;
  LParams: TJSONArray;
  LOffset: Integer;
  LResult: TJSONArray;
begin
  try
    LOffset := (Page - 1) * PageSize;
    
    // Construir consulta base
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
            'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos, ' +
            'z.nombre as zona_nombre ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
            'LEFT JOIN zonas z ON s.zona_id = z.id ' +
            'WHERE 1=1';
    
    LParams := TJSONArray.Create;
    
    // Aplicar filtros
    if not Estado.IsEmpty then
    begin
      LSQL := LSQL + ' AND s.estado = :estado';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'estado').AddPair('value', Estado));
    end;
    
    if not Prioridad.IsEmpty then
    begin
      LSQL := LSQL + ' AND s.prioridad = :prioridad';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'prioridad').AddPair('value', Prioridad));
    end;
    
    // Ordenar
    if not Orden.IsEmpty then
    begin
      LSQL := LSQL + ' ORDER BY ' + Orden;
    end
    else
    begin
      LSQL := LSQL + ' ORDER BY s.fecha_servicio DESC, s.prioridad DESC';
    end;
    
    // Paginación
    LSQL := LSQL + ' LIMIT :limit OFFSET :offset';
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'limit').AddPair('value', PageSize));
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'offset').AddPair('value', LOffset));
    
    // Obtener datos
    LResult := FDataModule.ExecuteQuery(LSQL, LParams);
    
    // Contar total (sin paginación)
    LSQL := 'SELECT COUNT(*) as total FROM servicios s WHERE 1=1';
    if not Estado.IsEmpty then
      LSQL := LSQL + ' AND s.estado = ' + QuotedStr(Estado);
    if not Prioridad.IsEmpty then
      LSQL := LSQL + ' AND s.prioridad = ' + QuotedStr(Prioridad);
      
    with FDataModule.ExecuteQuery(LSQL, nil) do
    begin
      try
        if Count > 0 then
          Total := Items[0].GetValue<Integer>('total', 0)
        else
          Total := 0;
      finally
        Free;
      end;
    end;
    
    Result := LResult;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo servicios: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetServicioByID(ID: Integer): TJSONObject;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONArray;
begin
  Result := nil;
  
  try
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
            'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos, ' +
            'u2.nombre as responsable_nombre, u2.apellidos as responsable_apellidos, ' +
            'z.nombre as zona_nombre, z.color_hex as zona_color ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
            'LEFT JOIN usuarios u2 ON s.responsable_asignacion_id = u2.id ' +
            'LEFT JOIN zonas z ON s.zona_id = z.id ' +
            'WHERE s.id = :id';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', ID)
    );
    
    try
      LResult := FDataModule.ExecuteQuery(LSQL, LParams);
      if Assigned(LResult) and (LResult.Count > 0) then
      begin
        Result := TJSONObject(LResult.Items[0].Clone);
      end;
      
    finally
      LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.CreateServicio(Servicio: TServicio): TJSONObject;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONObject;
begin
  Result := nil;
  
  try
    // Generar código si no se proporciona
    if Servicio.Codigo.IsEmpty then
    begin
      Servicio.Codigo := 'SRV' + FormatDateTime('yyyymmddhhnnss', Now);
    end;
    
    LSQL := 'INSERT INTO servicios (codigo, tipo_servicio, cliente_id, zona_id, fecha_servicio, ' +
            'hora_inicio, hora_fin, hora_tope, prioridad, direccion_origen, direccion_destino, ' +
            'contacto_origen, contacto_destino, telefono_origen, telefono_destino, email_origen, ' +
            'email_destino, mercancia_tipo, mercancia_peso, mercancia_volumen, mercancia_refrigerada, ' +
            'temperatura_minima, temperatura_maxima, requiere_hielo_seco, cantidad_hielo_seco, ' +
            'requiere_embalaje_especial, tipo_embalaje, valor_mercancia, seguro_activo, ' +
            'numero_albaran, codigo_barras_albaran, notas_asignacion, creado_por) ' +
            'VALUES (:codigo, :tipo_servicio, :cliente_id, :zona_id, :fecha_servicio, ' +
            ':hora_inicio, :hora_fin, :hora_tope, :prioridad, :direccion_origen, :direccion_destino, ' +
            ':contacto_origen, :contacto_destino, :telefono_origen, :telefono_destino, :email_origen, ' +
            ':email_destino, :mercancia_tipo, :mercancia_peso, :mercancia_volumen, :mercancia_refrigerada, ' +
            ':temperatura_minima, :temperatura_maxima, :requiere_hielo_seco, :cantidad_hielo_seco, ' +
            ':requiere_embalaje_especial, :tipo_embalaje, :valor_mercancia, :seguro_activo, ' +
            ':numero_albaran, :codigo_barras_albaran, :notas_asignacion, :creado_por)';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'codigo').AddPair('value', Servicio.Codigo),
      TJSONObject.Create.AddPair('name', 'tipo_servicio').AddPair('value', TPrioridadServicioToString(Servicio.TipoServicio)),
      TJSONObject.Create.AddPair('name', 'cliente_id').AddPair('value', Servicio.ClienteID),
      TJSONObject.Create.AddPair('name', 'zona_id').AddPair('value', Servicio.ZonaID),
      TJSONObject.Create.AddPair('name', 'fecha_servicio').AddPair('value', FormatDateTime('yyyy-mm-dd', Servicio.FechaServicio)),
      TJSONObject.Create.AddPair('name', 'hora_inicio').AddPair('value', FormatDateTime('hh:nn:ss', Servicio.HoraInicio)),
      TJSONObject.Create.AddPair('name', 'hora_fin').AddPair('value', FormatDateTime('hh:nn:ss', Servicio.HoraFin)),
      TJSONObject.Create.AddPair('name', 'hora_tope').AddPair('value', FormatDateTime('hh:nn:ss', Servicio.HoraTope)),
      TJSONObject.Create.AddPair('name', 'prioridad').AddPair('value', TPrioridadServicioToString(Servicio.Prioridad)),
      TJSONObject.Create.AddPair('name', 'direccion_origen').AddPair('value', Servicio.DireccionOrigen),
      TJSONObject.Create.AddPair('name', 'direccion_destino').AddPair('value', Servicio.DireccionDestino),
      TJSONObject.Create.AddPair('name', 'contacto_origen').AddPair('value', Servicio.ContactoOrigen),
      TJSONObject.Create.AddPair('name', 'contacto_destino').AddPair('value', Servicio.ContactoDestino),
      TJSONObject.Create.AddPair('name', 'telefono_origen').AddPair('value', Servicio.TelefonoOrigen),
      TJSONObject.Create.AddPair('name', 'telefono_destino').AddPair('value', Servicio.TelefonoDestino),
      TJSONObject.Create.AddPair('name', 'email_origen').AddPair('value', Servicio.EmailOrigen),
      TJSONObject.Create.AddPair('name', 'email_destino').AddPair('value', Servicio.EmailDestino),
      TJSONObject.Create.AddPair('name', 'mercancia_tipo').AddPair('value', Servicio.MercanciaTipo),
      TJSONObject.Create.AddPair('name', 'mercancia_peso').AddPair('value', Servicio.MercanciaPeso),
      TJSONObject.Create.AddPair('name', 'mercancia_volumen').AddPair('value', Servicio.MercanciaVolumen),
      TJSONObject.Create.AddPair('name', 'mercancia_refrigerada').AddPair('value', Servicio.MercanciaRefrigerada),
      TJSONObject.Create.AddPair('name', 'temperatura_minima').AddPair('value', Servicio.TemperaturaMinima),
      TJSONObject.Create.AddPair('name', 'temperatura_maxima').AddPair('value', Servicio.TemperaturaMaxima),
      TJSONObject.Create.AddPair('name', 'requiere_hielo_seco').AddPair('value', Servicio.RequiereHieloSeco),
      TJSONObject.Create.AddPair('name', 'cantidad_hielo_seco').AddPair('value', Servicio.CantidadHieloSeco),
      TJSONObject.Create.AddPair('name', 'requiere_embalaje_especial').AddPair('value', Servicio.RequiereEmbalajeEspecial),
      TJSONObject.Create.AddPair('name', 'tipo_embalaje').AddPair('value', Servicio.TipoEmbalaje),
      TJSONObject.Create.AddPair('name', 'valor_mercancia').AddPair('value', Servicio.ValorMercancia),
      TJSONObject.Create.AddPair('name', 'seguro_activo').AddPair('value', Servicio.SeguroActivo),
      TJSONObject.Create.AddPair('name', 'numero_albaran').AddPair('value', Servicio.NumeroAlbaran),
      TJSONObject.Create.AddPair('name', 'codigo_barras_albaran').AddPair('value', Servicio.CodigoBarrasAlbaran),
      TJSONObject.Create.AddPair('name', 'notas_asignacion').AddPair('value', Servicio.NotasAsignacion),
      TJSONObject.Create.AddPair('name', 'creado_por').AddPair('value', Servicio.CreadoPor)
    );
    
    try
      FDataModule.ExecuteCommand(LSQL, LParams);
      
      // Obtener el servicio recién creado
      LResult := GetServicioByID(FDataModule.MyConnection.GetLastInsertID);
      if Assigned(LResult) then
      begin
        Result := LResult.Clone as TJSONObject;
        LResult.Free;
      end;
      
      // Enviar notificación si está asignado a un chofer
      if Servicio.ChoferAsignadoID > 0 then
      begin
        FNotificationService.SendNotification(
          Servicio.ChoferAsignadoID,
          'ASIGNACION',
          'Nuevo servicio asignado',
          Format('Se le ha asignado el servicio %s para el %s',
            [Servicio.Codigo, FormatDateTime('dd/mm/yyyy', Servicio.FechaServicio)]),
          'MEDIA',
          0,
          Servicio.CreadoPor
        );
      end;
      
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error creando servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.UpdateServicio(Servicio: TServicio): TJSONObject;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONObject;
begin
  Result := nil;
  
  try
    LSQL := 'UPDATE servicios SET ';
    LParams := TJSONArray.Create;
    
    // Construir consulta dinámicamente
    if not Servicio.Codigo.IsEmpty then
    begin
      LSQL := LSQL + 'codigo = :codigo, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'codigo').AddPair('value', Servicio.Codigo));
    end;
    
    if Servicio.TipoServicio <> Low(TTipoServicio) then
    begin
      LSQL := LSQL + 'tipo_servicio = :tipo_servicio, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'tipo_servicio').AddPair('value', TPrioridadServicioToString(Servicio.TipoServicio)));
    end;
    
    if Servicio.ClienteID > 0 then
    begin
      LSQL := LSQL + 'cliente_id = :cliente_id, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'cliente_id').AddPair('value', Servicio.ClienteID));
    end;
    
    if Servicio.ZonaID > 0 then
    begin
      LSQL := LSQL + 'zona_id = :zona_id, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'zona_id').AddPair('value', Servicio.ZonaID));
    end;
    
    if Servicio.FechaServicio > 0 then
    begin
      LSQL := LSQL + 'fecha_servicio = :fecha_servicio, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'fecha_servicio').AddPair('value', FormatDateTime('yyyy-mm-dd', Servicio.FechaServicio)));
    end;
    
    if Servicio.HoraInicio > 0 then
    begin
      LSQL := LSQL + 'hora_inicio = :hora_inicio, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'hora_inicio').AddPair('value', FormatDateTime('hh:nn:ss', Servicio.HoraInicio)));
    end;
    
    if Servicio.HoraFin > 0 then
    begin
      LSQL := LSQL + 'hora_fin = :hora_fin, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'hora_fin').AddPair('value', FormatDateTime('hh:nn:ss', Servicio.HoraFin)));
    end;
    
    if Servicio.HoraTope > 0 then
    begin
      LSQL := LSQL + 'hora_tope = :hora_tope, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'hora_tope').AddPair('value', FormatDateTime('hh:nn:ss', Servicio.HoraTope)));
    end;
    
    if Servicio.Prioridad <> Low(TPrioridadServicio) then
    begin
      LSQL := LSQL + 'prioridad = :prioridad, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'prioridad').AddPair('value', TPrioridadServicioToString(Servicio.Prioridad)));
    end;
    
    if Servicio.Estado <> Low(TEstadoServicio) then
    begin
      LSQL := LSQL + 'estado = :estado, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'estado').AddPair('value', TEstadoServicioToString(Servicio.Estado)));
    end;
    
    if Servicio.ChoferAsignadoID > 0 then
    begin
      LSQL := LSQL + 'chofer_asignado_id = :chofer_asignado_id, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'chofer_asignado_id').AddPair('value', Servicio.ChoferAsignadoID));
    end;
    
    if Servicio.ResponsableAsignacionID > 0 then
    begin
      LSQL := LSQL + 'responsable_asignacion_id = :responsable_asignacion_id, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'responsable_asignacion_id').AddPair('value', Servicio.ResponsableAsignacionID));
    end;
    
    if Servicio.FechaAsignacion > 0 then
    begin
      LSQL := LSQL + 'fecha_asignacion = :fecha_asignacion, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'fecha_asignacion').AddPair('value', FormatDateTime('yyyy-mm-dd hh:nn:ss', Servicio.FechaAsignacion)));
    end;
    
    if not Servicio.NotasAsignacion.IsEmpty then
    begin
      LSQL := LSQL + 'notas_asignacion = :notas_asignacion, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'notas_asignacion').AddPair('value', Servicio.NotasAsignacion));
    end;
    
    if not Servicio.DireccionOrigen.IsEmpty then
    begin
      LSQL := LSQL + 'direccion_origen = :direccion_origen, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'direccion_origen').AddPair('value', Servicio.DireccionOrigen));
    end;
    
    if not Servicio.DireccionDestino.IsEmpty then
    begin
      LSQL := LSQL + 'direccion_destino = :direccion_destino, ';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'direccion_destino').AddPair('value', Servicio.DireccionDestino));
    end;
    
    // Campos restantes...
    LSQL := LSQL + 'actualizado_por = :actualizado_por, version = version + 1 ' +
            'WHERE id = :id AND version = :version';
    
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'actualizado_por').AddPair('value', Servicio.ActualizadoPor));
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'id').AddPair('value', Servicio.ID));
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'version').AddPair('value', Servicio.Version));
    
    try
      if FDataModule.ExecuteCommand(LSQL, LParams) > 0 then
      begin
        // Obtener el servicio actualizado
        LResult := GetServicioByID(Servicio.ID);
        if Assigned(LResult) then
        begin
          Result := LResult.Clone as TJSONObject;
          LResult.Free;
        end;
      end;
      
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error actualizando servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.DeleteServicio(ID: Integer; UsuarioID: Integer): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    // Soft delete - actualizar estado a ANULADO
    LSQL := 'UPDATE servicios SET estado = ''ANULADO'', actualizado_por = :actualizado_por, ' +
            'version = version + 1 WHERE id = :id';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'actualizado_por').AddPair('value', UsuarioID),
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', ID)
    );
    
    try
      Result := FDataModule.ExecuteCommand(LSQL, LParams) > 0;
      
      if Result then
      begin
        // Registrar evento de trazabilidad
        AddEventoServicio(ID, 'ANULACION', UsuarioID, 'Servicio anulado', 0, 0, nil);
      end;
      
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error eliminando servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.AsignarServicio(ServicioID, ChoferID, ResponsableID: Integer; const Notas: string): Boolean;
var
  LMensajeError: string;
begin
  try
    // Validar asignación
    if not ValidarAsignacion(ServicioID, ChoferID, LMensajeError) then
    begin
      raise Exception.Create(LMensajeError);
    end;
    
    // Usar procedimiento almacenado
    Result := FDataModule.AsignarServicioAChofer(ServicioID, ChoferID, ResponsableID, Notas);
    
    if Result then
    begin
      // Enviar notificación al chofer
      FNotificationService.SendNotification(
        ChoferID,
        'ASIGNACION',
        'Nuevo servicio asignado',
        Format('Se le ha asignado el servicio %d', [ServicioID]),
        'MEDIA',
        ServicioID,
        ResponsableID
      );
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error asignando servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.ReasignarServicio(ServicioID, NuevoChoferID, ResponsableID: Integer; const Notas: string): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
  LMensajeError: string;
  LAntiguoChoferID: Integer;
begin
  try
    // Obtener chofer actual
    LSQL := 'SELECT chofer_asignado_id FROM servicios WHERE id = :id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', ServicioID)
    );
    
    try
      with FDataModule.ExecuteQuery(LSQL, LParams) do
      begin
        try
          if Count > 0 then
            LAntiguoChoferID := Items[0].GetValue<Integer>('chofer_asignado_id', 0)
          else
            LAntiguoChoferID := 0;
        finally
          Free;
        end;
      end;
      
      // Validar nueva asignación
      if not ValidarAsignacion(ServicioID, NuevoChoferID, LMensajeError) then
      begin
        raise Exception.Create(LMensajeError);
      end;
      
      // Actualizar asignación
      LSQL := 'UPDATE servicios SET chofer_asignado_id = :chofer_id, ' +
              'responsable_asignacion_id = :responsable_id, fecha_asignacion = NOW(), ' +
              'notas_asignacion = :notas, actualizado_por = :responsable_id, version = version + 1 ' +
              'WHERE id = :id';
      
      LParams.Free;
      LParams := TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'chofer_id').AddPair('value', NuevoChoferID),
        TJSONObject.Create.AddPair('name', 'responsable_id').AddPair('value', ResponsableID),
        TJSONObject.Create.AddPair('name', 'notas').AddPair('value', Notas),
        TJSONObject.Create.AddPair('name', 'id').AddPair('value', ServicioID)
      );
      
      Result := FDataModule.ExecuteCommand(LSQL, LParams) > 0;
      
      if Result then
      begin
        // Notificar a antiguo chofer
        if LAntiguoChoferID > 0 then
        begin
          FNotificationService.SendNotification(
            LAntiguoChoferID,
            'REASIGNACION',
            'Servicio reasignado',
            Format('El servicio %d ha sido reasignado a otro chofer', [ServicioID]),
            'MEDIA',
            ServicioID,
            ResponsableID
          );
        end;
        
        // Notificar a nuevo chofer
        FNotificationService.SendNotification(
          NuevoChoferID,
          'ASIGNACION',
          'Servicio reasignado',
          Format('Se le ha reasignado el servicio %d', [ServicioID]),
          'MEDIA',
          ServicioID,
          ResponsableID
        );
        
        // Registrar evento de trazabilidad
        AddEventoServicio(ServicioID, 'REASIGNACION', ResponsableID, 
                         'Servicio reasignado de chofer ' + LAntiguoChoferID.ToString + 
                         ' a chofer ' + NuevoChoferID.ToString + '. ' + Notas, 0, 0, nil);
      end;
      
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error reasignando servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.PlanificarServicios(ServicioIDs: TList<Integer>; ChoferID, ResponsableID: Integer; const Notas: string): Boolean;
var
  i: Integer;
  LSuccess: Boolean;
begin
  Result := True;
  
  try
    FDataModule.BeginTransaction;
    try
      for i := 0 to ServicioIDs.Count - 1 do
      begin
        LSuccess := AsignarServicio(ServicioIDs[i], ChoferID, ResponsableID, Notas);
        if not LSuccess then
        begin
          Result := False;
          Break;
        end;
      end;
      
      if Result then
      begin
        FDataModule.CommitTransaction;
      end
      else
      begin
        FDataModule.RollbackTransaction;
      end;
      
    except
      FDataModule.RollbackTransaction;
      raise;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error planificando servicios: ' + E.Message);
    end;
  end;
end;

function TServiciosService.CambiarEstado(ServicioID: Integer; const NuevoEstado: string; UsuarioID: Integer;
  const Notas: string; Latitud, Longitud: Double): Boolean;
begin
  try
    Result := FDataModule.CambiarEstadoServicio(ServicioID, NuevoEstado, UsuarioID, Notas, Latitud, Longitud);
    
    if Result then
    begin
      // Enviar notificaciones según el estado
      if NuevoEstado = 'COMPLETADO' then
      begin
        FNotificationService.SendNotification(
          UsuarioID,
          'ESTADO',
          'Servicio completado',
          Format('El servicio %d ha sido marcado como completado', [ServicioID]),
          'BAJA',
          ServicioID,
          UsuarioID
        );
      end
      else if NuevoEstado = 'EN_PROBLEMA' then
      begin
        FNotificationService.SendNotification(
          UsuarioID,
          'PROBLEMA',
          'Problema en servicio',
          Format('El servicio %d tiene un problema: %s', [ServicioID, Notas]),
          'ALTA',
          ServicioID,
          UsuarioID
        );
      end;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error cambiando estado: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetServiciosByEstado(const Estado: string): TJSONArray;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
            'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos, ' +
            'z.nombre as zona_nombre ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
            'LEFT JOIN zonas z ON s.zona_id = z.id ' +
            'WHERE s.estado = :estado ' +
            'ORDER BY s.fecha_servicio DESC, s.prioridad DESC';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'estado').AddPair('value', Estado)
    );
    
    try
      Result := FDataModule.ExecuteQuery(LSQL, LParams);
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo servicios por estado: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetServiciosByChofer(ChoferID: Integer): TJSONArray;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'WHERE s.chofer_asignado_id = :chofer_id ' +
            'AND s.fecha_servicio = CURDATE() ' +
            'AND s.estado IN (''ASIGNADO'', ''EN_CURSO'') ' +
            'ORDER BY s.hora_inicio ASC';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'chofer_id').AddPair('value', ChoferID)
    );
    
    try
      Result := FDataModule.ExecuteQuery(LSQL, LParams);
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo servicios por chofer: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetServiciosByZona(ZonaID: Integer): TJSONArray;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
            'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
            'WHERE s.zona_id = :zona_id ' +
            'AND s.fecha_servicio = CURDATE() ' +
            'ORDER BY s.prioridad DESC, s.hora_inicio ASC';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'zona_id').AddPair('value', ZonaID)
    );
    
    try
      Result := FDataModule.ExecuteQuery(LSQL, LParams);
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo servicios por zona: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetServiciosUrgentes: TJSONArray;
var
  LSQL: string;
begin
  try
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
            'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
            'WHERE s.prioridad = ''URGENTE'' ' +
            'AND s.fecha_servicio = CURDATE() ' +
            'AND s.estado IN (''PENDIENTE'', ''ASIGNADO'') ' +
            'ORDER BY s.hora_tope ASC';
    
    Result := FDataModule.ExecuteQuery(LSQL, nil);
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo servicios urgentes: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetServiciosConFiltros(const Estado, Prioridad, FechaInicio, FechaFin, 
  Cliente, Chofer, Orden: string; Page, PageSize: Integer; out Total: Integer): TJSONArray;
var
  LSQL, LWhere: string;
  LParams: TJSONArray;
  LOffset: Integer;
  LCountResult: TJSONArray;
begin
  try
    LOffset := (Page - 1) * PageSize;
    LWhere := '';
    LParams := TJSONArray.Create;
    
    // Construir WHERE dinámicamente
    if not Estado.IsEmpty then
    begin
      LWhere := LWhere + ' AND s.estado = :estado';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'estado').AddPair('value', Estado));
    end;
    
    if not Prioridad.IsEmpty then
    begin
      LWhere := LWhere + ' AND s.prioridad = :prioridad';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'prioridad').AddPair('value', Prioridad));
    end;
    
    if not FechaInicio.IsEmpty then
    begin
      LWhere := LWhere + ' AND s.fecha_servicio >= :fecha_inicio';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'fecha_inicio').AddPair('value', FechaInicio));
    end;
    
    if not FechaFin.IsEmpty then
    begin
      LWhere := LWhere + ' AND s.fecha_servicio <= :fecha_fin';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'fecha_fin').AddPair('value', FechaFin));
    end;
    
    if not Cliente.IsEmpty then
    begin
      LWhere := LWhere + ' AND s.cliente_id = :cliente_id';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'cliente_id').AddPair('value', StrToInt(Cliente)));
    end;
    
    if not Chofer.IsEmpty then
    begin
      LWhere := LWhere + ' AND s.chofer_asignado_id = :chofer_id';
      LParams.AddElement(TJSONObject.Create.AddPair('name', 'chofer_id').AddPair('value', StrToInt(Chofer)));
    end;
    
    // Consulta principal
    LSQL := 'SELECT s.*, c.nombre_comercial as cliente_nombre, ' +
            'u.nombre as chofer_nombre, u.apellidos as chofer_apellidos, ' +
            'z.nombre as zona_nombre ' +
            'FROM servicios s ' +
            'LEFT JOIN clientes c ON s.cliente_id = c.id ' +
            'LEFT JOIN usuarios u ON s.chofer_asignado_id = u.id ' +
            'LEFT JOIN zonas z ON s.zona_id = z.id ' +
            'WHERE 1=1' + LWhere;
    
    // Ordenar
    if not Orden.IsEmpty then
    begin
      LSQL := LSQL + ' ORDER BY ' + Orden;
    end
    else
    begin
      LSQL := LSQL + ' ORDER BY s.fecha_servicio DESC, s.prioridad DESC';
    end;
    
    // Paginación
    LSQL := LSQL + ' LIMIT :limit OFFSET :offset';
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'limit').AddPair('value', PageSize));
    LParams.AddElement(TJSONObject.Create.AddPair('name', 'offset').AddPair('value', LOffset));
    
    // Obtener datos
    Result := FDataModule.ExecuteQuery(LSQL, LParams);
    
    // Contar total
    LSQL := 'SELECT COUNT(*) as total FROM servicios s WHERE 1=1' + LWhere;
    LCountResult := FDataModule.ExecuteQuery(LSQL, LParams);
    try
      if LCountResult.Count > 0 then
        Total := LCountResult.Items[0].GetValue<Integer>('total', 0)
      else
        Total := 0;
    finally
      LCountResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      LParams.Free;
      raise Exception.Create('Error obteniendo servicios con filtros: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetEventosServicio(ServicioID: Integer): TJSONArray;
var
  LSQL: string;
  LParams: TJSONArray;
begin
  try
    LSQL := 'SELECT e.*, u.nombre, u.apellidos ' +
            'FROM eventos_trazabilidad e ' +
            'LEFT JOIN usuarios u ON e.usuario_id = u.id ' +
            'WHERE e.servicio_id = :servicio_id ' +
            'ORDER BY e.timestamp_evento DESC';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'servicio_id').AddPair('value', ServicioID)
    );
    
    try
      Result := FDataModule.ExecuteQuery(LSQL, LParams);
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error obteniendo eventos del servicio: ' + E.Message);
    end;
  end;
end;

function TServiciosService.AddEventoServicio(ServicioID: Integer; const TipoEvento: string; UsuarioID: Integer;
  const Notas: string; Latitud, Longitud: Double; DatosAdicionales: TJSONObject): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
  LDatosJSON: string;
begin
  try
    if Assigned(DatosAdicionales) then
      LDatosJSON := DatosAdicionales.ToJSON
    else
      LDatosJSON := '';
    
    LSQL := 'INSERT INTO eventos_trazabilidad ' +
            '(servicio_id, tipo_evento, usuario_id, latitud, longitud, notas, datos_adicionales) ' +
            'VALUES (:servicio_id, :tipo_evento, :usuario_id, :latitud, :longitud, :notas, :datos_adicionales)';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'servicio_id').AddPair('value', ServicioID),
      TJSONObject.Create.AddPair('name', 'tipo_evento').AddPair('value', TipoEvento),
      TJSONObject.Create.AddPair('name', 'usuario_id').AddPair('value', UsuarioID),
      TJSONObject.Create.AddPair('name', 'latitud').AddPair('value', Latitud),
      TJSONObject.Create.AddPair('name', 'longitud').AddPair('value', Longitud),
      TJSONObject.Create.AddPair('name', 'notas').AddPair('value', Notas),
      TJSONObject.Create.AddPair('name', 'datos_adicionales').AddPair('value', LDatosJSON)
    );
    
    try
      Result := FDataModule.ExecuteCommand(LSQL, LParams) > 0;
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error agregando evento: ' + E.Message);
    end;
  end;
end;

function TServiciosService.GetEstadisticas(UsuarioID: Integer; const FechaInicio, FechaFin: string): TJSONObject;
var
  LEstadisticas: TJSONObject;
  LSQL: string;
  LResult: TJSONArray;
  LFechaInicio, LFechaFin: TDate;
begin
  Result := TJSONObject.Create;
  
  try
    // Procesar fechas
    if FechaInicio.IsEmpty then
      LFechaInicio := StartOfTheMonth(Now)
    else
      LFechaInicio := ISO8601ToDate(FechaInicio);
      
    if FechaFin.IsEmpty then
      LFechaFin := EndOfTheMonth(Now)
    else
      LFechaFin := ISO8601ToDate(FechaFin);
    
    // Total de servicios por estado
    LSQL := 'SELECT estado, COUNT(*) as total ' +
            'FROM servicios ' +
            'WHERE fecha_servicio BETWEEN :fecha_inicio AND :fecha_fin ' +
            'GROUP BY estado';
    
    LResult := FDataModule.ExecuteQuery(LSQL, 
      TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'fecha_inicio').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaInicio)),
        TJSONObject.Create.AddPair('name', 'fecha_fin').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaFin))
      )
    );
    
    try
      Result.AddPair('servicios_por_estado', LResult.Clone as TJSONArray);
    finally
      LResult.Free;
    end;
    
    // Total de servicios por chofer
    LSQL := 'SELECT u.nombre, u.apellidos, COUNT(s.id) as total_servicios ' +
            'FROM usuarios u ' +
            'LEFT JOIN servicios s ON u.id = s.chofer_asignado_id ' +
            'AND s.fecha_servicio BETWEEN :fecha_inicio AND :fecha_fin ' +
            'WHERE u.rol = ''CHOFER'' AND u.activo = TRUE ' +
            'GROUP BY u.id, u.nombre, u.apellidos ' +
            'ORDER BY total_servicios DESC';
    
    LResult := FDataModule.ExecuteQuery(LSQL, 
      TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'fecha_inicio').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaInicio)),
        TJSONObject.Create.AddPair('name', 'fecha_fin').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaFin))
      )
    );
    
    try
      Result.AddPair('servicios_por_chofer', LResult.Clone as TJSONArray);
    finally
      LResult.Free;
    end;
    
    // Total de servicios por zona
    LSQL := 'SELECT z.nombre, COUNT(s.id) as total_servicios ' +
            'FROM zonas z ' +
            'LEFT JOIN servicios s ON z.id = s.zona_id ' +
            'AND s.fecha_servicio BETWEEN :fecha_inicio AND :fecha_fin ' +
            'WHERE z.activa = TRUE ' +
            'GROUP BY z.id, z.nombre ' +
            'ORDER BY total_servicios DESC';
    
    LResult := FDataModule.ExecuteQuery(LSQL, 
      TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'fecha_inicio').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaInicio)),
        TJSONObject.Create.AddPair('name', 'fecha_fin').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaFin))
      )
    );
    
    try
      Result.AddPair('servicios_por_zona', LResult.Clone as TJSONArray);
    finally
      LResult.Free;
    end;
    
    // Totales generales
    LSQL := 'SELECT COUNT(*) as total, ' +
            'COUNT(CASE WHEN estado = ''COMPLETADO'' THEN 1 END) as completados, ' +
            'COUNT(CASE WHEN prioridad = ''URGENTE'' THEN 1 END) as urgentes ' +
            'FROM servicios ' +
            'WHERE fecha_servicio BETWEEN :fecha_inicio AND :fecha_fin';
    
    LResult := FDataModule.ExecuteQuery(LSQL, 
      TJSONArray.Create(
        TJSONObject.Create.AddPair('name', 'fecha_inicio').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaInicio)),
        TJSONObject.Create.AddPair('name', 'fecha_fin').AddPair('value', FormatDateTime('yyyy-mm-dd', LFechaFin))
      )
    );
    
    try
      if LResult.Count > 0 then
      begin
        Result.AddPair('total_servicios', TJSONNumber.Create(LResult.Items[0].GetValue<Integer>('total', 0)));
        Result.AddPair('total_completados', TJSONNumber.Create(LResult.Items[0].GetValue<Integer>('completados', 0)));
        Result.AddPair('total_urgentes', TJSONNumber.Create(LResult.Items[0].GetValue<Integer>('urgentes', 0)));
      end;
    finally
      LResult.Free;
    end;
    
  except
    on E: Exception do
    begin
      FreeAndNil(Result);
      raise Exception.Create('Error obteniendo estadísticas: ' + E.Message);
    end;
  end;
end;

function TServiciosService.ServicioToJSON(Servicio: TServicio): TJSONObject;
begin
  Result := TJSONObject.Create;
  try
    Result.AddPair('id', TJSONNumber.Create(Servicio.ID));
    Result.AddPair('codigo', Servicio.Codigo);
    Result.AddPair('tipo_servicio', TPrioridadServicioToString(Servicio.TipoServicio));
    Result.AddPair('cliente_id', TJSONNumber.Create(Servicio.ClienteID));
    Result.AddPair('zona_id', TJSONNumber.Create(Servicio.ZonaID));
    Result.AddPair('fecha_servicio', FormatDateTime('yyyy-mm-dd', Servicio.FechaServicio));
    Result.AddPair('hora_inicio', FormatDateTime('hh:nn:ss', Servicio.HoraInicio));
    Result.AddPair('hora_fin', FormatDateTime('hh:nn:ss', Servicio.HoraFin));
    Result.AddPair('estado', TEstadoServicioToString(Servicio.Estado));
    Result.AddPair('prioridad', TPrioridadServicioToString(Servicio.Prioridad));
    Result.AddPair('chofer_asignado_id', TJSONNumber.Create(Servicio.ChoferAsignadoID));
    Result.AddPair('mercancia_tipo', Servicio.MercanciaTipo);
    Result.AddPair('mercancia_peso', TJSONNumber.Create(Servicio.MercanciaPeso));
    Result.AddPair('mercancia_volumen', TJSONNumber.Create(Servicio.MercanciaVolumen));
    Result.AddPair('mercancia_refrigerada', TJSONBool.Create(Servicio.MercanciaRefrigerada));
    Result.AddPair('valor_mercancia', TJSONNumber.Create(Servicio.ValorMercancia));
    Result.AddPair('version', TJSONNumber.Create(Servicio.Version));
    
  except
    on E: Exception do
    begin
      FreeAndNil(Result);
      raise;
    end;
  end;
end;

function TServiciosService.JSONToServicio(JSON: TJSONObject): TServicio;
begin
  Result := TServicio.Create;
  try
    Result.ID := JSON.GetValue<Integer>('id', 0);
    Result.Codigo := JSON.GetValue<string>('codigo', '');
    Result.TipoServicio := StringToTTipoServicio(JSON.GetValue<string>('tipo_servicio', 'TRANSPORTE'));
    Result.ClienteID := JSON.GetValue<Integer>('cliente_id', 0);
    Result.ZonaID := JSON.GetValue<Integer>('zona_id', 0);
    Result.FechaServicio := ISO8601ToDate(JSON.GetValue<string>('fecha_servicio', ''));
    Result.HoraInicio := StrToTime(JSON.GetValue<string>('hora_inicio', '00:00'));
    Result.HoraFin := StrToTime(JSON.GetValue<string>('hora_fin', '23:59'));
    Result.Estado := StringToTEstadoServicio(JSON.GetValue<string>('estado', 'PENDIENTE'));
    Result.Prioridad := StringToTPrioridadServicio(JSON.GetValue<string>('prioridad', 'MEDIA'));
    Result.ChoferAsignadoID := JSON.GetValue<Integer>('chofer_asignado_id', 0);
    Result.Version := JSON.GetValue<Integer>('version', 1);
    
  except
    on E: Exception do
    begin
      FreeAndNil(Result);
      raise;
    end;
  end;
end;

function TServiciosService.ValidarAsignacion(ServicioID, ChoferID: Integer; out MensajeError: string): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONArray;
  LServicio: TJSONObject;
  LChofer: TJSONObject;
  LZonaServicio, LZonaChofer: Integer;
  LMaxServicios: Integer;
  LTotalAsignados: Integer;
begin
  Result := False;
  MensajeError := '';
  
  try
    // 1. Verificar que el servicio existe y está pendiente
    LSQL := 'SELECT estado, zona_id FROM servicios WHERE id = :id';
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', ServicioID)
    );
    
    try
      LResult := FDataModule.ExecuteQuery(LSQL, LParams);
      if not (Assigned(LResult) and (LResult.Count > 0)) then
      begin
        MensajeError := 'Servicio no encontrado';
        Exit;
      end;
      
      LServicio := TJSONObject(LResult.Items[0]);
      if LServicio.GetValue<string>('estado', '') <> 'PENDIENTE' then
      begin
        MensajeError := 'El servicio no está disponible para asignación';
        Exit;
      end;
      
      LZonaServicio := LServicio.GetValue<Integer>('zona_id', 0);
      
    finally
      LResult.Free;
    end;
    
    // 2. Verificar que el chofer existe y está activo
    LSQL := 'SELECT activo, zona_id FROM usuarios WHERE id = :id AND rol = ''CHOFER''';
    LParams.Free;
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'id').AddPair('value', ChoferID)
    );
    
    LResult := FDataModule.ExecuteQuery(LSQL, LParams);
    try
      if not (Assigned(LResult) and (LResult.Count > 0)) then
      begin
        MensajeError := 'Chofer no encontrado';
        Exit;
      end;
      
      LChofer := TJSONObject(LResult.Items[0]);
      if not LChofer.GetValue<Boolean>('activo', False) then
      begin
        MensajeError := 'El chofer no está activo';
        Exit;
      end;
      
      LZonaChofer := LChofer.GetValue<Integer>('zona_id', 0);
      
    finally
      LResult.Free;
    end;
    
    // 3. Verificar que el chofer pertenece a la misma zona (si aplica)
    if (LZonaServicio > 0) and (LZonaChofer > 0) and (LZonaServicio <> LZonaChofer) then
    begin
      MensajeError := 'El chofer no pertenece a la zona del servicio';
      Exit;
    end;
    
    // 4. Verificar límite de servicios por chofer
    LMaxServicios := 10; // Configurable
    
    LSQL := 'SELECT COUNT(*) as total FROM servicios ' +
            'WHERE chofer_asignado_id = :chofer_id AND fecha_servicio = CURDATE() ' +
            'AND estado IN (''ASIGNADO'', ''EN_CURSO'')';
    
    LParams.Free;
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'chofer_id').AddPair('value', ChoferID)
    );
    
    LResult := FDataModule.ExecuteQuery(LSQL, LParams);
    try
      if Assigned(LResult) and (LResult.Count > 0) then
      begin
        LTotalAsignados := LResult.Items[0].GetValue<Integer>('total', 0);
        if LTotalAsignados >= LMaxServicios then
        begin
          MensajeError := Format('El chofer ya tiene %d servicios asignados para hoy', [LTotalAsignados]);
          Exit;
        end;
      end;
      
    finally
      LResult.Free;
    end;
    
    // 5. Verificar conflictos de horario
    // (Implementar lógica de verificación de horarios)
    
    Result := True;
    
  except
    on E: Exception do
    begin
      MensajeError := 'Error validando asignación: ' + E.Message;
    end;
  end;
end;

function TServiciosService.TieneConflictoHorario(ChoferID: Integer; Fecha: TDate; HoraInicio, HoraFin: TTime): Boolean;
var
  LSQL: string;
  LParams: TJSONArray;
  LResult: TJSONArray;
begin
  Result := False;
  
  try
    // Verificar si hay superposición de horarios
    LSQL := 'SELECT COUNT(*) as conflictos FROM servicios ' +
            'WHERE chofer_asignado_id = :chofer_id AND fecha_servicio = :fecha ' +
            'AND estado IN (''ASIGNADO'', ''EN_CURSO'') ' +
            'AND ((hora_inicio <= :hora_fin AND hora_fin >= :hora_inicio))';
    
    LParams := TJSONArray.Create(
      TJSONObject.Create.AddPair('name', 'chofer_id').AddPair('value', ChoferID),
      TJSONObject.Create.AddPair('name', 'fecha').AddPair('value', FormatDateTime('yyyy-mm-dd', Fecha)),
      TJSONObject.Create.AddPair('name', 'hora_inicio').AddPair('value', FormatDateTime('hh:nn:ss', HoraInicio)),
      TJSONObject.Create.AddPair('name', 'hora_fin').AddPair('value', FormatDateTime('hh:nn:ss', HoraFin))
    );
    
    try
      LResult := FDataModule.ExecuteQuery(LSQL, LParams);
      try
        if Assigned(LResult) and (LResult.Count > 0) then
        begin
          Result := LResult.Items[0].GetValue<Integer>('conflictos', 0) > 0;
        end;
        
      finally
        LResult.Free;
      end;
      
    finally
      LParams.Free;
    end;
    
  except
    on E: Exception do
    begin
      raise Exception.Create('Error verificando conflictos de horario: ' + E.Message);
    end;
  end;
end;

end.