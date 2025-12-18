unit DialogPlanificador;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.JSON, WebLib.REST, TranslationService, AuthService, NotificationService;

type
  TfrmDialogPlanificador = class(TWebForm)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    pnlBody: TWebPanel;
    lblServicio: TWebLabel;
    cbServicio: TWebComboBox;
    lblTransportista: TWebLabel;
    cbTransportista: TWebComboBox;
    lblVehiculo: TWebLabel;
    cbVehiculo: TWebComboBox;
    lblFechaHora: TWebLabel;
    dtFechaHora: TWebDateTimePicker;
    lblPrioridad: TWebLabel;
    cbPrioridad: TWebComboBox;
    lblNotas: TWebLabel;
    memNotas: TWebMemo;
    pnlFooter: TWebPanel;
    btnPlanificar: TWebButton;
    btnCancelar: TWebButton;
    btnOptimizarRuta: TWebButton;
    lblOrigen: TWebLabel;
    edtOrigen: TWebEdit;
    lblDestino: TWebLabel;
    edtDestino: TWebEdit;
    procedure WebFormCreate(Sender: TObject);
    procedure btnPlanificarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnOptimizarRutaClick(Sender: TObject);
    procedure cbServicioChange(Sender: TObject);
  private
    { Private declarations }
    FServicios: TJSONArray;
    FTransportistas: TJSONArray;
    FVehiculos: TJSONArray;
    procedure InitializeComponents;
    procedure LoadServicios;
    procedure LoadTransportistas;
    procedure LoadVehiculos;
    procedure PlanificarServicio;
    procedure OptimizarRuta;
    procedure LoadServicioDetails(ServicioId: Integer);
    procedure ValidateForm;
  public
    { Public declarations }
    OnSaved: TNotifyEvent;
  end;

implementation

{$R *.dfm}

procedure TfrmDialogPlanificador.WebFormCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  LoadServicios;
  LoadTransportistas;
  LoadVehiculos;
  
  // Configurar fecha/hora actual
  dtFechaHora.DateTime := Now;
end;

procedure TfrmDialogPlanificador.InitializeComponents;
begin
  // Configurar formulario
  Width := 700;
  Height := 600;
  Position := poScreenCenter;
  ElementClassName := 'modal-form';
  
  // Etiquetas
  lblTitle.Caption := TTranslationService.Translate('planner.plan_service');
  lblServicio.Caption := TTranslationService.Translate('services.service') + ':*';
  lblTransportista.Caption := TTranslationService.Translate('planner.driver') + ':*';
  lblVehiculo.Caption := TTranslationService.Translate('planner.vehicle') + ':*';
  lblFechaHora.Caption := TTranslationService.Translate('services.date') + ':*';
  lblPrioridad.Caption := TTranslationService.Translate('services.priority');
  lblNotas.Caption := TTranslationService.Translate('common.notes');
  lblOrigen.Caption := TTranslationService.Translate('services.origin');
  lblDestino.Caption := TTranslationService.Translate('services.destination');
  
  // Botones
  btnPlanificar.Caption := TTranslationService.Translate('planner.plan');
  btnCancelar.Caption := TTranslationService.Translate('common.cancel');
  btnOptimizarRuta.Caption := TTranslationService.Translate('planner.optimize_route');
  
  // Configurar combo de prioridades
  cbPrioridad.Items.Clear;
  cbPrioridad.Items.Add('Baja');
  cbPrioridad.Items.Add('Normal');
  cbPrioridad.Items.Add('Alta');
  cbPrioridad.Items.Add('Urgente');
  cbPrioridad.ItemIndex := 1;
  
  // Configurar memo
  memNotas.ElementClassName := 'form-control';
  memNotas.Height := 80;
  
  // Configurar origen y destino como solo lectura inicialmente
  edtOrigen.ReadOnly := True;
  edtDestino.ReadOnly := True;
end;

procedure TfrmDialogPlanificador.LoadServicios;
var
  LClient: TWebHTTPRequest;
begin
  cbServicio.Items.Clear;
  cbServicio.Items.Add('');
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/pendientes';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
      I: Integer;
      LItem: TJSONObject;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          FServicios := TJSONArray(LJSONData);
          
          for I := 0 to FServicios.Count - 1 do
          begin
            LItem := TJSONObject(FServicios.Items[I]);
            cbServicio.Items.Add(LItem.Get('codigo', '') + ' - ' + LItem.Get('cliente_nombre', ''));
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando servicios: ' + E.Message);
      end;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error de conexión: ' + AError);
    end;
    
    LClient.GET;
  finally
    LClient.Free;
  end;
end;

procedure TfrmDialogPlanificador.LoadTransportistas;
var
  LClient: TWebHTTPRequest;
begin
  cbTransportista.Items.Clear;
  cbTransportista.Items.Add('');
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/transportistas/disponibles';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
      I: Integer;
      LItem: TJSONObject;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          FTransportistas := TJSONArray(LJSONData);
          
          for I := 0 to FTransportistas.Count - 1 do
          begin
            LItem := TJSONObject(FTransportistas.Items[I]);
            cbTransportista.Items.Add(LItem.Get('nombre', '') + ' (' + LItem.Get('zona_nombre', '') + ')');
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando transportistas: ' + E.Message);
      end;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error de conexión: ' + AError);
    end;
    
    LClient.GET;
  finally
    LClient.Free;
  end;
end;

procedure TfrmDialogPlanificador.LoadVehiculos;
var
  LClient: TWebHTTPRequest;
begin
  cbVehiculo.Items.Clear;
  cbVehiculo.Items.Add('');
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/vehiculos/disponibles';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
      I: Integer;
      LItem: TJSONObject;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          FVehiculos := TJSONArray(LJSONData);
          
          for I := 0 to FVehiculos.Count - 1 do
          begin
            LItem := TJSONObject(FVehiculos.Items[I]);
            cbVehiculo.Items.Add(LItem.Get('matricula', '') + ' - ' + LItem.Get('marca_modelo', ''));
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando vehículos: ' + E.Message);
      end;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error de conexión: ' + AError);
    end;
    
    LClient.GET;
  finally
    LClient.Free;
  end;
end;

procedure TfrmDialogPlanificador.PlanificarServicio;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
  LServicioIndex: Integer;
  LTransportistaIndex: Integer;
  LVehiculoIndex: Integer;
begin
  LServicioIndex := cbServicio.ItemIndex - 1;
  LTransportistaIndex := cbTransportista.ItemIndex - 1;
  LVehiculoIndex := cbVehiculo.ItemIndex - 1;
  
  if (LServicioIndex < 0) or (LTransportistaIndex < 0) or (LVehiculoIndex < 0) then
  begin
    TNotificationService.ShowWarning('Debe seleccionar servicio, transportista y vehículo');
    Exit;
  end;
  
  LJSON := TJSONObject.Create;
  try
    // IDs de las selecciones
    LJSON.Add('servicio_id', TJSONObject(FServicios.Items[LServicioIndex]).Get('id', 0));
    LJSON.Add('transportista_id', TJSONObject(FTransportistas.Items[LTransportistaIndex]).Get('id', 0));
    LJSON.Add('vehiculo_id', TJSONObject(FVehiculos.Items[LVehiculoIndex]).Get('id', 0));
    
    // Fecha y hora
    LJSON.Add('fecha_hora_planificada', FormatDateTime('yyyy-mm-dd hh:nn:ss', dtFechaHora.DateTime));
    
    // Prioridad
    case cbPrioridad.ItemIndex of
      0: LJSON.Add('prioridad', 'baja');
      1: LJSON.Add('prioridad', 'normal');
      2: LJSON.Add('prioridad', 'alta');
      3: LJSON.Add('prioridad', 'urgente');
    end;
    
    // Notas
    LJSON.Add('notas_planificacion', memNotas.Text);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/planificar';
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Servicio planificado correctamente');
        if Assigned(OnSaved) then
          OnSaved(Self);
        Close;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error planificando servicio: ' + AError);
      end;
      
      LClient.POST;
    finally
      LClient.Free;
    end;
  finally
    LJSON.Free;
  end;
end;

procedure TfrmDialogPlanificador.OptimizarRuta;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
  LServicioIndex: Integer;
begin
  LServicioIndex := cbServicio.ItemIndex - 1;
  
  if LServicioIndex < 0 then
  begin
    TNotificationService.ShowWarning('Debe seleccionar un servicio');
    Exit;
  end;
  
  LJSON := TJSONObject.Create;
  try
    LJSON.Add('servicio_id', TJSONObject(FServicios.Items[LServicioIndex]).Get('id', 0));
    LJSON.Add('transportista_id', 0); // Para optimización automática
    LJSON.Add('vehiculo_id', 0); // Para optimización automática
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/optimizar-ruta';
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      var
        LResult: TJSONObject;
      begin
        try
          LResult := TJSONObject(GetJSON(AResponse));
          
          // Mostrar resultados de optimización
          TNotificationService.ShowInfo(
            'Ruta optimizada. Distancia: ' + 
            FloatToStr(LResult.Get('distancia_km', 0)) + ' km, ' +
            'Tiempo estimado: ' + 
            FloatToStr(LResult.Get('tiempo_minutos', 0)) + ' minutos'
          );
          
          LResult.Free;
        except
          on E: Exception do
            TNotificationService.ShowError('Error procesando resultados: ' + E.Message);
        end;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error optimizando ruta: ' + AError);
      end;
      
      LClient.POST;
    finally
      LClient.Free;
    end;
  finally
    LJSON.Free;
  end;
end;

procedure TfrmDialogPlanificador.LoadServicioDetails(ServicioId: Integer);
var
  LClient: TWebHTTPRequest;
  LIndex: Integer;
begin
  if ServicioId <= 0 then Exit;
  
  LIndex := ServicioId - 1;
  if (LIndex >= 0) and (LIndex < FServicios.Count) then
  begin
    // Cargar detalles del servicio seleccionado
    edtOrigen.Text := TJSONObject(FServicios.Items[LIndex]).Get('direccion_origen', '');
    edtDestino.Text := TJSONObject(FServicios.Items[LIndex]).Get('direccion_destino', '');
    
    // Configurar fecha/hora del servicio
    dtFechaHora.DateTime := StrToDateTime(
      TJSONObject(FServicios.Items[LIndex]).Get('fecha_hora', FormatDateTime('yyyy-mm-dd hh:nn:ss', Now))
    );
    
    // Prioridad del servicio
    case TJSONObject(FServicios.Items[LIndex]).Get('prioridad', 'normal') of
      'baja': cbPrioridad.ItemIndex := 0;
      'normal': cbPrioridad.ItemIndex := 1;
      'alta': cbPrioridad.ItemIndex := 2;
      'urgente': cbPrioridad.ItemIndex := 3;
    end;
  end;
end;

procedure TfrmDialogPlanificador.ValidateForm;
var
  LErrors: TStringList;
begin
  LErrors := TStringList.Create;
  try
    if cbServicio.ItemIndex <= 0 then
      LErrors.Add('Debe seleccionar un servicio');
      
    if cbTransportista.ItemIndex <= 0 then
      LErrors.Add('Debe seleccionar un transportista');
      
    if cbVehiculo.ItemIndex <= 0 then
      LErrors.Add('Debe seleccionar un vehículo');
      
    if dtFechaHora.DateTime < Now then
      LErrors.Add('La fecha/hora debe ser futura');
      
    if LErrors.Count > 0 then
      raise Exception.Create(LErrors.Text);
      
  finally
    LErrors.Free;
  end;
end;

procedure TfrmDialogPlanificador.btnPlanificarClick(Sender: TObject);
begin
  try
    ValidateForm;
    PlanificarServicio;
  except
    on E: Exception do
      TNotificationService.ShowError(E.Message);
  end;
end;

procedure TfrmDialogPlanificador.btnCancelarClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmDialogPlanificador.btnOptimizarRutaClick(Sender: TObject);
begin
  OptimizarRuta;
end;

procedure TfrmDialogPlanificador.cbServicioChange(Sender: TObject);
var
  LIndex: Integer;
begin
  LIndex := cbServicio.ItemIndex - 1;
  if LIndex >= 0 then
    LoadServicioDetails(LIndex + 1);
end;

end.