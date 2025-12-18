unit PlanificadorForm;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.DBGrids, WEBLib.DBCtrls, Data.DB, WEBLib.JSON, WebLib.REST,
  BaseFrame, TranslationService, AuthService, NotificationService, MapService;

type
  TPlanificadorFrame = class(TBaseFrame)
    pcPlanificador: TWebPageControl;
    tsPlanificar: TWebTabSheet;
    tsSeguimiento: TWebTabSheet;
    tsMapa: TWebTabSheet;
    pnlPlanificar: TWebPanel;
    pnlSeguimiento: TWebPanel;
    pnlMapa: TWebPanel;
    pnlPlanificarLeft: TWebPanel;
    pnlPlanificarRight: TWebPanel;
    pnlServiciosPendientes: TWebPanel;
    pnlTransportistas: TWebPanel;
    pnlVehiculos: TWebPanel;
    lblServiciosPendientes: TWebLabel;
    gridServiciosPendientes: TWebDBGrid;
    lblTransportistas: TWebLabel;
    gridTransportistas: TWebDBGrid;
    lblVehiculos: TWebLabel;
    gridVehiculos: TWebDBGrid;
    pnlMapaContainer: TWebPanel;
    mapRutas: TWebHTMLDiv;
    pnlSeguimientoTop: TWebPanel;
    pnlSeguimientoGrid: TWebPanel;
    gridSeguimiento: TWebDBGrid;
    pnlFiltros: TWebPanel;
    lblFiltroFecha: TWebLabel;
    dtFechaDesde: TWebDatePicker;
    lblFiltroFechaHasta: TWebLabel;
    dtFechaHasta: TWebDatePicker;
    lblFiltroEstado: TWebLabel;
    cbFiltroEstado: TWebComboBox;
    lblFiltroZona: TWebLabel;
    cbFiltroZona: TWebComboBox;
    btnFiltrar: TWebButton;
    btnLimpiarFiltros: TWebButton;
    pnlAcciones: TWebPanel;
    btnPlanificarRuta: TWebButton;
    btnAsignarServicio: TWebButton;
    btnReprogramar: TWebButton;
    btnCancelarServicio: TWebButton;
    btnCompletarServicio: TWebButton;
    btnVerMapa: TWebButton;
    pnlMapaControls: TWebPanel;
    btnCentrarMapa: TWebButton;
    btnMostrarRutas: TWebButton;
    btnMostrarVehiculos: TWebButton;
    btnToggleTraffic: TWebButton;
    pnlEstadisticas: TWebPanel;
    lblTotalServicios: TWebLabel;
    lblServiciosCompletados: TWebLabel;
    lblServiciosPendientes: TWebLabel;
    lblServiciosEnProgreso: TWebLabel;
    procedure WebFrameCreate(Sender: TObject);
    procedure btnPlanificarRutaClick(Sender: TObject);
    procedure btnAsignarServicioClick(Sender: TObject);
    procedure btnReprogramarClick(Sender: TObject);
    procedure btnCancelarServicioClick(Sender: TObject);
    procedure btnCompletarServicioClick(Sender: TObject);
    procedure btnVerMapaClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimpiarFiltrosClick(Sender: TObject);
    procedure pcPlanificadorChange(Sender: TObject);
    procedure btnCentrarMapaClick(Sender: TObject);
    procedure btnMostrarRutasClick(Sender: TObject);
    procedure btnMostrarVehiculosClick(Sender: TObject);
    procedure btnToggleTrafficClick(Sender: TObject);
    procedure gridServiciosPendientesCellClick(Sender: TObject; ACol, ARow: Integer);
    procedure gridTransportistasCellClick(Sender: TObject; ACol, ARow: Integer);
    procedure gridVehiculosCellClick(Sender: TObject; ACol, ARow: Integer);
  private
    { Private declarations }
    FServiciosDS: TDataSource;
    FTransportistasDS: TDataSource;
    FVehiculosDS: TDataSource;
    FSeguimientoDS: TDataSource;
    FMapService: TMapService;
    FSelectedServicio: Integer;
    FSelectedTransportista: Integer;
    FSelectedVehiculo: Integer;
    procedure InitializeComponents;
    procedure LoadServiciosPendientes;
    procedure LoadTransportistas;
    procedure LoadVehiculos;
    procedure LoadSeguimiento;
    procedure LoadZonas;
    procedure UpdateEstadisticas;
    procedure PlanificarRuta;
    procedure AsignarServicio;
    procedure ReprogramarServicio;
    procedure CancelarServicio;
    procedure CompletarServicio;
    procedure InitializeMap;
    procedure ShowServicioDetail;
    procedure ShowPlanificadorModal;
    procedure FilterData;
    procedure ClearFilters;
  public
    { Public declarations }
    procedure AfterConstruction; override;
    procedure RefreshData;
  end;

implementation

{$R *.dfm}

uses MainForm, DialogPlanificador, DialogReprogramar;

procedure TPlanificadorFrame.AfterConstruction;
begin
  inherited;
  Name := 'PlanificadorFrame';
  FSelectedServicio := 0;
  FSelectedTransportista := 0;
  FSelectedVehiculo := 0;
end;

procedure TPlanificadorFrame.WebFrameCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  FMapService := TMapService.Create(mapRutas);
  LoadZonas;
  pcPlanificador.ActivePage := tsPlanificar;
  LoadServiciosPendientes;
  LoadTransportistas;
  LoadVehiculos;
  UpdateEstadisticas;
end;

procedure TPlanificadorFrame.InitializeComponents;
begin
  // Configurar grids
  gridServiciosPendientes.Options := [goRowSelect];
  gridTransportistas.Options := [goRowSelect];
  gridVehiculos.Options := [goRowSelect];
  gridSeguimiento.Options := [goRowSelect];
  
  // Configurar comboboxes
  cbFiltroEstado.Items.Add('Todos');
  cbFiltroEstado.Items.Add('Pendiente');
  cbFiltroEstado.Items.Add('Asignado');
  cbFiltroEstado.Items.Add('En Progreso');
  cbFiltroEstado.Items.Add('Completado');
  cbFiltroEstado.Items.Add('Cancelado');
  cbFiltroEstado.ItemIndex := 0;
  
  // Aplicar traducciones
  pcPlanificador.Pages[0].Caption := TTranslationService.Translate('planner.plan');
  pcPlanificador.Pages[1].Caption := TTranslationService.Translate('planner.tracking');
  pcPlanificador.Pages[2].Caption := TTranslationService.Translate('planner.map');
  
  lblServiciosPendientes.Caption := TTranslationService.Translate('planner.pending_services');
  lblTransportistas.Caption := TTranslationService.Translate('planner.drivers');
  lblVehiculos.Caption := TTranslationService.Translate('planner.vehicles');
  
  btnPlanificarRuta.Caption := TTranslationService.Translate('planner.plan_route');
  btnAsignarServicio.Caption := TTranslationService.Translate('planner.assign_service');
  btnReprogramar.Caption := TTranslationService.Translate('planner.reschedule');
  btnCancelarServicio.Caption := TTranslationService.Translate('planner.cancel_service');
  btnCompletarServicio.Caption := TTranslationService.Translate('planner.complete_service');
  btnVerMapa.Caption := TTranslationService.Translate('planner.view_map');
  
  btnFiltrar.Caption := TTranslationService.Translate('common.filter');
  btnLimpiarFiltros.Caption := TTranslationService.Translate('common.clear');
  
  btnCentrarMapa.Caption := TTranslationService.Translate('map.center');
  btnMostrarRutas.Caption := TTranslationService.Translate('map.show_routes');
  btnMostrarVehiculos.Caption := TTranslationService.Translate('map.show_vehicles');
  btnToggleTraffic.Caption := TTranslationService.Translate('map.traffic');
  
  // Estadísticas
  lblTotalServicios.Caption := TTranslationService.Translate('planner.total_services') + ': 0';
  lblServiciosCompletados.Caption := TTranslationService.Translate('planner.completed_services') + ': 0';
  lblServiciosPendientes.Caption := TTranslationService.Translate('planner.pending_services') + ': 0';
  lblServiciosEnProgreso.Caption := TTranslationService.Translate('planner.in_progress_services') + ': 0';
  
  // Fechas por defecto
  dtFechaDesde.Date := Now;
  dtFechaHasta.Date := Now + 7;
end;

procedure TPlanificadorFrame.pcPlanificadorChange(Sender: TObject);
begin
  case pcPlanificador.ActivePageIndex of
    0: 
      begin
        LoadServiciosPendientes;
        LoadTransportistas;
        LoadVehiculos;
      end;
    1: LoadSeguimiento;
    2: InitializeMap;
  end;
end;

procedure TPlanificadorFrame.LoadServiciosPendientes;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/pendientes';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          
          if not Assigned(FServiciosDS) then
            FServiciosDS := TDataSource.Create(nil);
          
          FServiciosDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridServiciosPendientes.DataSource := FServiciosDS;
          
          // Configurar columnas
          gridServiciosPendientes.Columns.Clear;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'codigo';
            Title.Caption := TTranslationService.Translate('services.code');
            Width := 80;
          end;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'cliente_nombre';
            Title.Caption := TTranslationService.Translate('services.client');
            Width := 150;
          end;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'tipo_servicio';
            Title.Caption := TTranslationService.Translate('services.type');
            Width := 100;
          end;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'direccion_origen';
            Title.Caption := TTranslationService.Translate('services.origin');
            Width := 200;
          end;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'fecha_hora';
            Title.Caption := TTranslationService.Translate('services.date');
            Width := 120;
          end;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'prioridad';
            Title.Caption := TTranslationService.Translate('services.priority');
            Width := 80;
          end;
          
          with gridServiciosPendientes.Columns.Add do
          begin
            FieldName := 'estado';
            Title.Caption := TTranslationService.Translate('services.status');
            Width := 100;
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

procedure TPlanificadorFrame.LoadTransportistas;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/transportistas/disponibles';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          
          if not Assigned(FTransportistasDS) then
            FTransportistasDS := TDataSource.Create(nil);
          
          FTransportistasDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridTransportistas.DataSource := FTransportistasDS;
          
          // Configurar columnas
          gridTransportistas.Columns.Clear;
          
          with gridTransportistas.Columns.Add do
          begin
            FieldName := 'codigo';
            Title.Caption := TTranslationService.Translate('drivers.code');
            Width := 80;
          end;
          
          with gridTransportistas.Columns.Add do
          begin
            FieldName := 'nombre';
            Title.Caption := TTranslationService.Translate('drivers.name');
            Width := 150;
          end;
          
          with gridTransportistas.Columns.Add do
          begin
            FieldName := 'telefono';
            Title.Caption := TTranslationService.Translate('common.phone');
            Width := 100;
          end;
          
          with gridTransportistas.Columns.Add do
          begin
            FieldName := 'zona_nombre';
            Title.Caption := TTranslationService.Translate('drivers.zone');
            Width := 120;
          end;
          
          with gridTransportistas.Columns.Add do
          begin
            FieldName := 'estado';
            Title.Caption := TTranslationService.Translate('drivers.status');
            Width := 80;
          end;
          
          with gridTransportistas.Columns.Add do
          begin
            FieldName := 'servicios_activos';
            Title.Caption := TTranslationService.Translate('drivers.active_services');
            Width := 80;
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

procedure TPlanificadorFrame.LoadVehiculos;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/vehiculos/disponibles';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          
          if not Assigned(FVehiculosDS) then
            FVehiculosDS := TDataSource.Create(nil);
          
          FVehiculosDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridVehiculos.DataSource := FVehiculosDS;
          
          // Configurar columnas
          gridVehiculos.Columns.Clear;
          
          with gridVehiculos.Columns.Add do
          begin
            FieldName := 'matricula';
            Title.Caption := TTranslationService.Translate('vehicles.plate');
            Width := 80;
          end;
          
          with gridVehiculos.Columns.Add do
          begin
            FieldName := 'marca_modelo';
            Title.Caption := TTranslationService.Translate('vehicles.brand_model');
            Width := 150;
          end;
          
          with gridVehiculos.Columns.Add do
          begin
            FieldName := 'tipo';
            Title.Caption := TTranslationService.Translate('vehicles.type');
            Width := 100;
          end;
          
          with gridVehiculos.Columns.Add do
          begin
            FieldName := 'capacidad';
            Title.Caption := TTranslationService.Translate('vehicles.capacity');
            Width := 80;
          end;
          
          with gridVehiculos.Columns.Add do
          begin
            FieldName := 'estado';
            Title.Caption := TTranslationService.Translate('vehicles.status');
            Width := 80;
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

procedure TPlanificadorFrame.LoadSeguimiento;
var
  LClient: TWebHTTPRequest;
  LURL: string;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LURL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/seguimiento';
    
    // Agregar filtros a la URL
    if cbFiltroEstado.ItemIndex > 0 then
      LURL := LURL + '?estado=' + cbFiltroEstado.Items[cbFiltroEstado.ItemIndex];
    
    LClient.URL := LURL;
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          
          if not Assigned(FSeguimientoDS) then
            FSeguimientoDS := TDataSource.Create(nil);
          
          FSeguimientoDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridSeguimiento.DataSource := FSeguimientoDS;
          
          // Configurar columnas
          gridSeguimiento.Columns.Clear;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'codigo';
            Title.Caption := TTranslationService.Translate('services.code');
            Width := 80;
          end;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'cliente_nombre';
            Title.Caption := TTranslationService.Translate('services.client');
            Width := 150;
          end;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'transportista_nombre';
            Title.Caption := TTranslationService.Translate('services.driver');
            Width := 120;
          end;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'vehiculo_matricula';
            Title.Caption := TTranslationService.Translate('services.vehicle');
            Width := 80;
          end;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'estado';
            Title.Caption := TTranslationService.Translate('services.status');
            Width := 100;
          end;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'progreso';
            Title.Caption := TTranslationService.Translate('services.progress');
            Width := 80;
          end;
          
          with gridSeguimiento.Columns.Add do
          begin
            FieldName := 'fecha_hora';
            Title.Caption := TTranslationService.Translate('services.date');
            Width := 120;
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando seguimiento: ' + E.Message);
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

procedure TPlanificadorFrame.LoadZonas;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/zonas';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
      I: Integer;
    begin
      try
        cbFiltroZona.Items.Clear;
        cbFiltroZona.Items.Add('Todas');
        
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          
          for I := 0 to LJSONArray.Count - 1 do
          begin
            cbFiltroZona.Items.Add(TJSONObject(LJSONArray.Items[I]).Get('nombre', ''));
          end;
        end;
        
        cbFiltroZona.ItemIndex := 0;
        LJSONArray.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando zonas: ' + E.Message);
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

procedure TPlanificadorFrame.UpdateEstadisticas;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/estadisticas';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        
        lblTotalServicios.Caption := TTranslationService.Translate('planner.total_services') + ': ' + 
                                   IntToStr(LJSON.Get('total', 0));
        lblServiciosCompletados.Caption := TTranslationService.Translate('planner.completed_services') + ': ' + 
                                         IntToStr(LJSON.Get('completados', 0));
        lblServiciosPendientes.Caption := TTranslationService.Translate('planner.pending_services') + ': ' + 
                                        IntToStr(LJSON.Get('pendientes', 0));
        lblServiciosEnProgreso.Caption := TTranslationService.Translate('planner.in_progress_services') + ': ' + 
                                        IntToStr(LJSON.Get('en_progreso', 0));
        
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando estadísticas: ' + E.Message);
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

procedure TPlanificadorFrame.btnPlanificarRutaClick(Sender: TObject);
begin
  PlanificarRuta;
end;

procedure TPlanificadorFrame.btnAsignarServicioClick(Sender: TObject);
begin
  AsignarServicio;
end;

procedure TPlanificadorFrame.btnReprogramarClick(Sender: TObject);
begin
  ReprogramarServicio;
end;

procedure TPlanificadorFrame.btnCancelarServicioClick(Sender: TObject);
begin
  CancelarServicio;
end;

procedure TPlanificadorFrame.btnCompletarServicioClick(Sender: TObject);
begin
  CompletarServicio;
end;

procedure TPlanificadorFrame.btnVerMapaClick(Sender: TObject);
begin
  pcPlanificador.ActivePage := tsMapa;
  InitializeMap;
end;

procedure TPlanificadorFrame.btnFiltrarClick(Sender: TObject);
begin
  FilterData;
end;

procedure TPlanificadorFrame.btnLimpiarFiltrosClick(Sender: TObject);
begin
  ClearFilters;
end;

procedure TPlanificadorFrame.btnCentrarMapaClick(Sender: TObject);
begin
  if Assigned(FMapService) then
    FMapService.CenterMap;
end;

procedure TPlanificadorFrame.btnMostrarRutasClick(Sender: TObject);
begin
  if Assigned(FMapService) then
    FMapService.ToggleRoutes;
end;

procedure TPlanificadorFrame.btnMostrarVehiculosClick(Sender: TObject);
begin
  if Assigned(FMapService) then
    FMapService.ToggleVehicles;
end;

procedure TPlanificadorFrame.btnToggleTrafficClick(Sender: TObject);
begin
  if Assigned(FMapService) then
    FMapService.ToggleTraffic;
end;

procedure TPlanificadorFrame.gridServiciosPendientesCellClick(Sender: TObject; ACol,
  ARow: Integer);
begin
  if Assigned(FServiciosDS) and Assigned(FServiciosDS.DataSet) and (ARow >= 0) then
  begin
    FServiciosDS.DataSet.RecNo := ARow + 1;
    FSelectedServicio := FServiciosDS.DataSet.FieldByName('id').AsInteger;
  end;
end;

procedure TPlanificadorFrame.gridTransportistasCellClick(Sender: TObject; ACol,
  ARow: Integer);
begin
  if Assigned(FTransportistasDS) and Assigned(FTransportistasDS.DataSet) and (ARow >= 0) then
  begin
    FTransportistasDS.DataSet.RecNo := ARow + 1;
    FSelectedTransportista := FTransportistasDS.DataSet.FieldByName('id').AsInteger;
  end;
end;

procedure TPlanificadorFrame.gridVehiculosCellClick(Sender: TObject; ACol,
  ARow: Integer);
begin
  if Assigned(FVehiculosDS) and Assigned(FVehiculosDS.DataSet) and (ARow >= 0) then
  begin
    FVehiculosDS.DataSet.RecNo := ARow + 1;
    FSelectedVehiculo := FVehiculosDS.DataSet.FieldByName('id').AsInteger;
  end;
end;

procedure TPlanificadorFrame.PlanificarRuta;
begin
  ShowPlanificadorModal;
end;

procedure TPlanificadorFrame.AsignarServicio;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
begin
  if (FSelectedServicio = 0) or (FSelectedTransportista = 0) or (FSelectedVehiculo = 0) then
  begin
    TNotificationService.ShowWarning('Seleccione un servicio, transportista y vehículo');
    Exit;
  end;
  
  LJSON := TJSONObject.Create;
  try
    LJSON.Add('servicio_id', FSelectedServicio);
    LJSON.Add('transportista_id', FSelectedTransportista);
    LJSON.Add('vehiculo_id', FSelectedVehiculo);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/asignar';
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Servicio asignado correctamente');
        LoadServiciosPendientes;
        LoadSeguimiento;
        UpdateEstadisticas;
        
        // Limpiar selecciones
        FSelectedServicio := 0;
        FSelectedTransportista := 0;
        FSelectedVehiculo := 0;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error asignando servicio: ' + AError);
      end;
      
      LClient.POST;
    finally
      LClient.Free;
    end;
  finally
    LJSON.Free;
  end;
end;

procedure TPlanificadorFrame.ReprogramarServicio;
var
  LModal: TfrmDialogReprogramar;
begin
  if FSelectedServicio = 0 then
  begin
    TNotificationService.ShowWarning('Seleccione un servicio para reprogramar');
    Exit;
  end;
  
  LModal := TfrmDialogReprogramar.CreateNew(Self);
  try
    LModal.LoadServicio(FSelectedServicio);
    
    LModal.OnSaved := procedure
    begin
      LoadServiciosPendientes;
      LoadSeguimiento;
      UpdateEstadisticas;
    end;
    
    LModal.ShowModal;
  finally
    // El modal se libera automáticamente al cerrar
  end;
end;

procedure TPlanificadorFrame.CancelarServicio;
var
  LClient: TWebHTTPRequest;
begin
  if FSelectedServicio = 0 then
  begin
    TNotificationService.ShowWarning('Seleccione un servicio para cancelar');
    Exit;
  end;
  
  if not TNotificationService.Confirm('¿Está seguro de cancelar este servicio?') then
    Exit;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/' + IntToStr(FSelectedServicio) + '/cancelar';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    begin
      TNotificationService.ShowSuccess('Servicio cancelado correctamente');
      LoadServiciosPendientes;
      LoadSeguimiento;
      UpdateEstadisticas;
      FSelectedServicio := 0;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error cancelando servicio: ' + AError);
    end;
    
    LClient.PUT;
  finally
    LClient.Free;
  end;
end;

procedure TPlanificadorFrame.CompletarServicio;
var
  LClient: TWebHTTPRequest;
begin
  if FSelectedServicio = 0 then
  begin
    TNotificationService.ShowWarning('Seleccione un servicio para completar');
    Exit;
  end;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/' + IntToStr(FSelectedServicio) + '/completar';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    begin
      TNotificationService.ShowSuccess('Servicio completado correctamente');
      LoadServiciosPendientes;
      LoadSeguimiento;
      UpdateEstadisticas;
      FSelectedServicio := 0;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error completando servicio: ' + AError);
    end;
    
    LClient.PUT;
  finally
    LClient.Free;
  end;
end;

procedure TPlanificadorFrame.InitializeMap;
var
  LClient: TWebHTTPRequest;
begin
  if not Assigned(FMapService) then Exit;
  
  // Cargar puntos de servicios en el mapa
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/ubicaciones';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSONArray: TJSONArray;
      LJSONData: TJSONData;
    begin
      try
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          FMapService.LoadServiceLocations(LJSONArray);
          LJSONArray.Free;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando ubicaciones: ' + E.Message);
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

procedure TPlanificadorFrame.ShowServicioDetail;
begin
  // Mostrar detalle del servicio seleccionado
  if FSelectedServicio > 0 then
  begin
    // Aquí se puede abrir un panel lateral con los detalles completos del servicio
    TNotificationService.ShowInfo('Mostrando detalles del servicio ' + IntToStr(FSelectedServicio));
  end;
end;

procedure TPlanificadorFrame.ShowPlanificadorModal;
var
  LModal: TfrmDialogPlanificador;
begin
  LModal := TfrmDialogPlanificador.CreateNew(Self);
  try
    LModal.OnSaved := procedure
    begin
      LoadServiciosPendientes;
      LoadSeguimiento;
      UpdateEstadisticas;
    end;
    
    LModal.ShowModal;
  finally
    // El modal se libera automáticamente al cerrar
  end;
end;

procedure TPlanificadorFrame.FilterData;
begin
  LoadSeguimiento;
end;

procedure TPlanificadorFrame.ClearFilters;
begin
  dtFechaDesde.Date := Now;
  dtFechaHasta.Date := Now + 7;
  cbFiltroEstado.ItemIndex := 0;
  cbFiltroZona.ItemIndex := 0;
  LoadSeguimiento;
end;

procedure TPlanificadorFrame.RefreshData;
begin
  LoadServiciosPendientes;
  LoadTransportistas;
  LoadVehiculos;
  LoadSeguimiento;
  UpdateEstadisticas;
end;

end.