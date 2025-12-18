unit DashboardForm;

interface

uses
  System.SysUtils, System.Classes, FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics,
  FMX.Dialogs, WEBLib.Forms, WEBLib.Graphics, WEBLib.Controls, WEBLib.StdCtrls,
  WEBLib.ExtCtrls, WEBLib.ComCtrls, WEBLib.Dialogs, WEBLib.REST, WEBLib.JSON,
  WEBLib.Charts, WEBLib.Gauge, WEBLib.Cards, WEBLib.LeafletMaps,
  
  BaseFrame, AuthService, TranslationService, ThemeService, NotificationService,
  UserModel, ServicioModel, DashboardCards, DateUtils;

type
  TDashboardFrame = class(TBaseFrame)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    lblDateTime: TWebLabel;
    
    // Dashboard content
    pnlContent: TWebPanel;
    pnlTopRow: TWebPanel;
    pnlMiddleRow: TWebPanel;
    pnlBottomRow: TWebPanel;
    
    // Statistics cards
    cardTotalServicios: TDashboardCard;
    cardPendientes: TDashboardCard;
    cardEnCurso: TDashboardCard;
    cardCompletados: TDashboardCard;
    cardUrgentes: TDashboardCard;
    cardHoy: TDashboardCard;
    
    // Charts and visualizations
    pnlChartContainer: TWebPanel;
    chartServiciosEstado: TWebChart;
    pnlMapContainer: TWebPanel;
    mapServicios: TWebLeafletMap;
    
    // Recent services grid
    pnlRecentServices: TWebPanel;
    lblRecentServices: TWebLabel;
    gridRecentServices: TWebStringGrid;
    
    // Quick actions
    pnlQuickActions: TWebPanel;
    lblQuickActions: TWebLabel;
    btnNuevoServicio: TWebButton;
    btnPlanificar: TWebButton;
    btnVerMapa: TWebButton;
    
    // Timer for real-time updates
    tmrUpdate: TWebTimer;
    
    procedure WebFrameCreate(Sender: TObject);
    procedure tmrUpdateTimer(Sender: TObject);
    procedure btnNuevoServicioClick(Sender: TObject);
    procedure btnPlanificarClick(Sender: TObject);
    procedure btnVerMapaClick(Sender: TObject);
    procedure gridRecentServicesCellClick(Sender: TObject; const ACol, ARow: Integer;
      const AValue: string);
      
  private
    { Private declarations }
    FDashboardData: TJSONObject;
    FRecentServices: TJSONArray;
    
    procedure InitializeFrame;
    procedure SetupUI;
    procedure LoadDashboardData;
    procedure UpdateStatisticsCards;
    procedure UpdateChartEstados;
    procedure UpdateMapaServicios;
    procedure UpdateRecentServices;
    procedure SetupGridColumns;
    procedure HandleServiceClick(ServiceID: Integer);
    procedure ShowLoading(const Show: Boolean);
    procedure ShowError(const Msg: string);
    procedure ShowSuccess(const Msg: string);
    
  protected
    procedure DoInitialize; override;
    procedure DoRefresh; override;
    
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

{$R *.dfm}

constructor TDashboardFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  // Initialize components
  FDashboardData := nil;
  FRecentServices := nil;
end;

destructor TDashboardFrame.Destroy;
begin
  FreeAndNil(FDashboardData);
  FreeAndNil(FRecentServices);
  
  inherited Destroy;
end;

procedure TDashboardFrame.DoInitialize;
begin
  inherited;
  
  // Initialize frame
  InitializeFrame;
  SetupUI;
  LoadDashboardData;
  
  // Start timer for updates
  tmrUpdate.Enabled := True;
end;

procedure TDashboardFrame.DoRefresh;
begin
  inherited;
  
  // Refresh dashboard data
  LoadDashboardData;
end;

procedure TDashboardFrame.InitializeFrame;
begin
  // Frame setup
  Align := alClient;
  Margins.Top := 0;
  Margins.Bottom := 0;
  Margins.Left := 0;
  Margins.Right := 0;
  
  // Set title
  lblTitle.Caption := FTranslationService.Translate('DASHBOARD_TITLE');
  lblTitle.Font.Size := 24;
  lblTitle.Font.Style := [fsBold];
  lblTitle.Font.Color := TAlphaColors.Darkslategray;
  
  // Set date/time
  lblDateTime.Caption := FormatDateTime('dddd, dd "de" mmmm "de" yyyy', Now);
  lblDateTime.Font.Size := 14;
  lblDateTime.Font.Color := TAlphaColors.Gray;
end;

procedure TDashboardFrame.SetupUI;
const
  CardSpacing = 20;
  CardWidth = 200;
  CardHeight = 120;
begin
  // Main panel
  pnlMain.Align := alClient;
  pnlMain.Margins.Top := 0;
  pnlMain.Margins.Bottom := 0;
  pnlMain.Margins.Left := 0;
  pnlMain.Margins.Right := 0;
  
  // Header
  pnlHeader.Align := alTop;
  pnlHeader.Height := 80;
  pnlHeader.Margins.Top := 0;
  pnlHeader.Margins.Left := 20;
  pnlHeader.Margins.Right := 20;
  
  lblTitle.Align := alLeft;
  lblTitle.Margins.Top := 20;
  lblTitle.Margins.Left := 0;
  
  lblDateTime.Align := alRight;
  lblDateTime.Margins.Top := 20;
  lblDateTime.Margins.Right := 0;
  lblDateTime.TextSettings.HorzAlign := taRightJustify;
  
  // Content
  pnlContent.Align := alClient;
  pnlContent.Margins.Top := 20;
  pnlContent.Margins.Bottom := 20;
  pnlContent.Margins.Left := 20;
  pnlContent.Margins.Right := 20;
  
  // Top row - Statistics cards
  pnlTopRow.Align := alTop;
  pnlTopRow.Height := CardHeight + 20;
  pnlTopRow.Margins.Top := 0;
  pnlTopRow.Margins.Bottom := CardSpacing;
  pnlTopRow.Margins.Left := 0;
  pnlTopRow.Margins.Right := 0;
  
  // Setup cards
  cardTotalServicios.Parent := pnlTopRow;
  cardTotalServicios.Setup(
    FTranslationService.Translate('CARD_TOTAL_SERVICIOS'),
    '0',
    TAlphaColors.Steelblue,
    'fas fa-tasks',
    CardWidth,
    CardHeight
  );
  cardTotalServicios.Left := 0;
  cardTotalServicios.Top := 10;
  
  cardPendientes.Parent := pnlTopRow;
  cardPendientes.Setup(
    FTranslationService.Translate('CARD_PENDIENTES'),
    '0',
    TAlphaColors.Orange,
    'fas fa-clock',
    CardWidth,
    CardHeight
  );
  cardPendientes.Left := CardWidth + CardSpacing;
  cardPendientes.Top := 10;
  
  cardEnCurso.Parent := pnlTopRow;
  cardEnCurso.Setup(
    FTranslationService.Translate('CARD_EN_CURSO'),
    '0',
    TAlphaColors.Green,
    'fas fa-truck',
    CardWidth,
    CardHeight
  );
  cardEnCurso.Left := 2 * (CardWidth + CardSpacing);
  cardEnCurso.Top := 10;
  
  cardCompletados.Parent := pnlTopRow;
  cardCompletados.Setup(
    FTranslationService.Translate('CARD_COMPLETADOS'),
    '0',
    TAlphaColors.Seagreen,
    'fas fa-check-circle',
    CardWidth,
    CardHeight
  );
  cardCompletados.Left := 3 * (CardWidth + CardSpacing);
  cardCompletados.Top := 10;
  
  cardUrgentes.Parent := pnlTopRow;
  cardUrgentes.Setup(
    FTranslationService.Translate('CARD_URGENTES'),
    '0',
    TAlphaColors.Red,
    'fas fa-exclamation-triangle',
    CardWidth,
    CardHeight
  );
  cardUrgentes.Left := 4 * (CardWidth + CardSpacing);
  cardUrgentes.Top := 10;
  
  cardHoy.Parent := pnlTopRow;
  cardHoy.Setup(
    FTranslationService.Translate('CARD_HOY'),
    '0',
    TAlphaColors.Darkblue,
    'fas fa-calendar-day',
    CardWidth,
    CardHeight
  );
  cardHoy.Left := 5 * (CardWidth + CardSpacing);
  cardHoy.Top := 10;
  
  // Middle row - Charts and map
  pnlMiddleRow.Align := alClient;
  pnlMiddleRow.Margins.Top := CardSpacing;
  pnlMiddleRow.Margins.Bottom := CardSpacing;
  pnlMiddleRow.Margins.Left := 0;
  pnlMiddleRow.Margins.Right := 0;
  
  // Chart container
  pnlChartContainer.Align := alLeft;
  pnlChartContainer.Width := pnlMiddleRow.Width div 2 - 10;
  pnlChartContainer.Margins.Top := 0;
  pnlChartContainer.Margins.Bottom := 0;
  pnlChartContainer.Margins.Left := 0;
  pnlChartContainer.Margins.Right := 10;
  pnlChartContainer.ElementClassName := 'card';
  
  chartServiciosEstado.Align := alClient;
  chartServiciosEstado.Margins.Top := 20;
  chartServiciosEstado.Margins.Bottom := 20;
  chartServiciosEstado.Margins.Left := 20;
  chartServiciosEstado.Margins.Right := 20;
  
  // Map container
  pnlMapContainer.Align := alClient;
  pnlMapContainer.Margins.Top := 0;
  pnlMapContainer.Margins.Bottom := 0;
  pnlMapContainer.Margins.Left := 10;
  pnlMapContainer.Margins.Right := 0;
  pnlMapContainer.ElementClassName := 'card';
  
  mapServicios.Align := alClient;
  mapServicios.Margins.Top := 20;
  mapServicios.Margins.Bottom := 20;
  mapServicios.Margins.Left := 20;
  mapServicios.Margins.Right := 20;
  mapServicios.Zoom := 8;
  mapServicios.CenterLat := 40.4168; // Madrid
  mapServicios.CenterLng := -3.7038;
  
  // Bottom row - Recent services and quick actions
  pnlBottomRow.Align := alBottom;
  pnlBottomRow.Height := 300;
  pnlBottomRow.Margins.Top := CardSpacing;
  pnlBottomRow.Margins.Bottom := 0;
  pnlBottomRow.Margins.Left := 0;
  pnlBottomRow.Margins.Right := 0;
  
  // Recent services panel
  pnlRecentServices.Align := alLeft;
  pnlRecentServices.Width := pnlBottomRow.Width div 2 - 10;
  pnlRecentServices.Margins.Top := 0;
  pnlRecentServices.Margins.Bottom := 0;
  pnlRecentServices.Margins.Left := 0;
  pnlRecentServices.Margins.Right := 10;
  pnlRecentServices.ElementClassName := 'card';
  
  lblRecentServices.Caption := FTranslationService.Translate('LBL_RECENT_SERVICES');
  lblRecentServices.Align := alTop;
  lblRecentServices.Margins.Top := 20;
  lblRecentServices.Margins.Bottom := 20;
  lblRecentServices.Margins.Left := 20;
  lblRecentServices.Margins.Right := 20;
  lblRecentServices.Font.Size := 16;
  lblRecentServices.Font.Style := [fsBold];
  
  gridRecentServices.Align := alClient;
  gridRecentServices.Margins.Top := 0;
  gridRecentServices.Margins.Bottom := 20;
  gridRecentServices.Margins.Left := 20;
  gridRecentServices.Margins.Right := 20;
  gridRecentServices.Options := [goRowSelect, goColSizing, goRowSelect];
  gridRecentServices.OnCellClick := gridRecentServicesCellClick;
  
  SetupGridColumns;
  
  // Quick actions panel
  pnlQuickActions.Align := alClient;
  pnlQuickActions.Margins.Top := 0;
  pnlQuickActions.Margins.Bottom := 0;
  pnlQuickActions.Margins.Left := 10;
  pnlQuickActions.Margins.Right := 0;
  pnlQuickActions.ElementClassName := 'card';
  
  lblQuickActions.Caption := FTranslationService.Translate('LBL_QUICK_ACTIONS');
  lblQuickActions.Align := alTop;
  lblQuickActions.Margins.Top := 20;
  lblQuickActions.Margins.Bottom := 30;
  lblQuickActions.Margins.Left := 20;
  lblQuickActions.Margins.Right := 20;
  lblQuickActions.Font.Size := 16;
  lblQuickActions.Font.Style := [fsBold];
  
  btnNuevoServicio.Caption := FTranslationService.Translate('BTN_NEW_SERVICE');
  btnNuevoServicio.Align := alTop;
  btnNuevoServicio.Height := 50;
  btnNuevoServicio.Margins.Top := 0;
  btnNuevoServicio.Margins.Bottom := 15;
  btnNuevoServicio.Margins.Left := 20;
  btnNuevoServicio.Margins.Right := 20;
  btnNuevoServicio.Font.Size := 14;
  btnNuevoServicio.ElementClassName := 'btn-primary';
  btnNuevoServicio.OnClick := btnNuevoServicioClick;
  
  btnPlanificar.Caption := FTranslationService.Translate('BTN_PLANIFICAR');
  btnPlanificar.Align := alTop;
  btnPlanificar.Height := 50;
  btnPlanificar.Margins.Top := 0;
  btnPlanificar.Margins.Bottom := 15;
  btnPlanificar.Margins.Left := 20;
  btnPlanificar.Margins.Right := 20;
  btnPlanificar.Font.Size := 14;
  btnPlanificar.ElementClassName := 'btn-secondary';
  btnPlanificar.OnClick := btnPlanificarClick;
  
  btnVerMapa.Caption := FTranslationService.Translate('BTN_VIEW_MAP');
  btnVerMapa.Align := alTop;
  btnVerMapa.Height := 50;
  btnVerMapa.Margins.Top := 0;
  btnVerMapa.Margins.Bottom := 20;
  btnVerMapa.Margins.Left := 20;
  btnVerMapa.Margins.Right := 20;
  btnVerMapa.Font.Size := 14;
  btnVerMapa.ElementClassName := 'btn-outline';
  btnVerMapa.OnClick := btnVerMapaClick;
  
  // Timer
  tmrUpdate.Interval := 30000; // 30 seconds
  tmrUpdate.OnTimer := tmrUpdateTimer;
end;

procedure TDashboardFrame.SetupGridColumns;
begin
  // Setup grid columns
  gridRecentServices.ColCount := 5;
  gridRecentServices.RowCount := 1;
  
  // Headers
  gridRecentServices.Cells[0, 0] := FTranslationService.Translate('COL_CODIGO');
  gridRecentServices.Cells[1, 0] := FTranslationService.Translate('COL_CLIENTE');
  gridRecentServices.Cells[2, 0] := FTranslationService.Translate('COL_ESTADO');
  gridRecentServices.Cells[3, 0] := FTranslationService.Translate('COL_FECHA');
  gridRecentServices.Cells[4, 0] := FTranslationService.Translate('COL_PRIORIDAD');
  
  // Column widths
  gridRecentServices.ColWidths[0] := 100;
  gridRecentServices.ColWidths[1] := 150;
  gridRecentServices.ColWidths[2] := 100;
  gridRecentServices.ColWidths[3] := 100;
  gridRecentServices.ColWidths[4] := 100;
  
  // Header style
  gridRecentServices.FixedRows := 1;
  gridRecentServices.Font.Size := 12;
  gridRecentServices.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect];
end;

procedure TDashboardFrame.LoadDashboardData;
begin
  ShowLoading(True);
  
  // Load dashboard statistics
  FApiService.GetDashboard(
    FCurrentUser.ID,
    FCurrentUser.Rol,
    FCurrentUser.ZonaID,
    procedure(Response: TJSONObject)
    begin
      try
        FreeAndNil(FDashboardData);
        FDashboardData := Response.Clone as TJSONObject;
        
        // Update UI components
        UpdateStatisticsCards;
        UpdateChartEstados;
        UpdateMapaServicios;
        UpdateRecentServices;
        
        ShowLoading(False);
      except
        on E: Exception do
        begin
          ShowLoading(False);
          ShowError('Error updating dashboard: ' + E.Message);
        end;
      end;
    end,
    procedure(Error: string)
    begin
      ShowLoading(False);
      ShowError('Error loading dashboard: ' + Error);
    end
  );
end;

procedure TDashboardFrame.UpdateStatisticsCards;
var
  LServiciosPorEstado: TJSONArray;
  i: Integer;
  LEstado: string;
  LTotal: Integer;
  LTotalServicios: Integer;
  LTotalHoy: Integer;
begin
  if not Assigned(FDashboardData) then Exit;
  
  try
    // Reset all cards
    cardTotalServicios.Value := '0';
    cardPendientes.Value := '0';
    cardEnCurso.Value := '0';
    cardCompletados.Value := '0';
    cardUrgentes.Value := '0';
    cardHoy.Value := '0';
    
    // Get servicios por estado
    LServiciosPorEstado := FDashboardData.GetValue<TJSONArray>('servicios_por_estado', nil);
    if Assigned(LServiciosPorEstado) then
    begin
      LTotalServicios := 0;
      
      for i := 0 to LServiciosPorEstado.Count - 1 do
      begin
        LEstado := LServiciosPorEstado.Items[i].GetValue<string>('estado', '');
        LTotal := LServiciosPorEstado.Items[i].GetValue<Integer>('total', 0);
        
        case LEstado of
          'PENDIENTE': cardPendientes.Value := LTotal.ToString;
          'ASIGNADO': cardPendientes.Value := (StrToIntDef(cardPendientes.Value, 0) + LTotal).ToString;
          'EN_CURSO': cardEnCurso.Value := LTotal.ToString;
          'COMPLETADO': cardCompletados.Value := LTotal.ToString;
          'URGENTE': cardUrgentes.Value := LTotal.ToString;
        end;
        
        LTotalServicios := LTotalServicios + LTotal;
      end;
      
      cardTotalServicios.Value := LTotalServicios.ToString;
    end;
    
    // Get urgentes hoy
    LTotalHoy := FDashboardData.GetValue<Integer>('urgentes_hoy', 0);
    cardUrgentes.Value := LTotalHoy.ToString;
    
    // Get total for today
    if Assigned(FDashboardData.GetValue<TJSONArray>('servicios_por_chofer', nil)) then
    begin
      LTotalHoy := 0;
      for i := 0 to FDashboardData.GetValue<TJSONArray>('servicios_por_chofer').Count - 1 do
      begin
        LTotalHoy := LTotalHoy + 
          FDashboardData.GetValue<TJSONArray>('servicios_por_chofer').Items[i].GetValue<Integer>('total_servicios', 0);
      end;
      cardHoy.Value := LTotalHoy.ToString;
    end;
    
    // Animate cards
    cardTotalServicios.AnimateValue;
    cardPendientes.AnimateValue;
    cardEnCurso.AnimateValue;
    cardCompletados.AnimateValue;
    cardUrgentes.AnimateValue;
    cardHoy.AnimateValue;
    
  except
    on E: Exception do
    begin
      ShowError('Error updating statistics: ' + E.Message);
    end;
  end;
end;

procedure TDashboardFrame.UpdateChartEstados;
var
  LServiciosPorEstado: TJSONArray;
  i: Integer;
  LChartData: TJSONObject;
  LLabels: TJSONArray;
  LValues: TJSONArray;
  LColors: TJSONArray;
begin
  if not Assigned(FDashboardData) then Exit;
  
  try
    LServiciosPorEstado := FDashboardData.GetValue<TJSONArray>('servicios_por_estado', nil);
    if not Assigned(LServiciosPorEstado) then Exit;
    
    // Prepare chart data
    LLabels := TJSONArray.Create;
    LValues := TJSONArray.Create;
    LColors := TJSONArray.Create;
    
    try
      for i := 0 to LServiciosPorEstado.Count - 1 do
      begin
        LLabels.AddElement(
          TJSONString.Create(
            FTranslationService.Translate('ESTADO_' + 
              LServiciosPorEstado.Items[i].GetValue<string>('estado', ''))
          )
        );
        LValues.AddElement(
          TJSONNumber.Create(
            LServiciosPorEstado.Items[i].GetValue<Integer>('total', 0)
          )
        );
        
        // Colors based on estado
        case LServiciosPorEstado.Items[i].GetValue<string>('estado', '') of
          'PENDIENTE': LColors.AddElement(TJSONString.Create('#FFA500'));
          'ASIGNADO': LColors.AddElement(TJSONString.Create('#87CEEB'));
          'EN_CURSO': LColors.AddElement(TJSONString.Create('#32CD32'));
          'COMPLETADO': LColors.AddElement(TJSONString.Create('#228B22'));
          'URGENTE': LColors.AddElement(TJSONString.Create('#FF0000'));
        else
          LColors.AddElement(TJSONString.Create('#808080'));
        end;
      end;
      
      // Update chart
      chartServiciosEstado.Title.Text := FTranslationService.Translate('CHART_SERVICIOS_ESTADO');
      chartServiciosEstado.Title.Font.Size := 16;
      chartServiciosEstado.Title.Font.Style := [fsBold];
      
      chartServiciosEstado.Legend.Visible := True;
      chartServiciosEstado.Legend.Position := lpRight;
      
      // Clear existing series
      while chartServiciosEstado.Series.Count > 0 do
        chartServiciosEstado.Series.Delete(0);
      
      // Add pie series
      chartServiciosEstado.AddPieSeries(
        LLabels.ToJSON,
        LValues.ToJSON,
        LColors.ToJSON,
        FTranslationService.Translate('CHART_SERVICIOS_ESTADO')
      );
      
    finally
      LLabels.Free;
      LValues.Free;
      LColors.Free;
    end;
    
  except
    on E: Exception do
    begin
      ShowError('Error updating chart: ' + E.Message);
    end;
  end;
end;

procedure TDashboardFrame.UpdateMapaServicios;
var
  LServiciosPorChofer: TJSONArray;
  i: Integer;
  LChofer: TJSONObject;
  LNombre: string;
  LTotal: Integer;
  LLat, LLng: Double;
begin
  if not Assigned(FDashboardData) then Exit;
  
  try
    // Clear existing markers
    mapServicios.ClearMarkers;
    
    LServiciosPorChofer := FDashboardData.GetValue<TJSONArray>('servicios_por_chofer', nil);
    if not Assigned(LServiciosPorChofer) then Exit;
    
    // Add markers for each chofer (mock data for demo)
    for i := 0 to LServiciosPorChofer.Count - 1 do
    begin
      LChofer := TJSONObject(LServiciosPorChofer.Items[i]);
      LNombre := LChofer.GetValue<string>('nombre', '') + ' ' + 
                 LChofer.GetValue<string>('apellidos', '');
      LTotal := LChofer.GetValue<Integer>('total_servicios', 0);
      
      // Mock coordinates for demo (Madrid area)
      LLat := 40.4168 + (Random(100) - 50) / 1000;
      LLng := -3.7038 + (Random(100) - 50) / 1000;
      
      // Add marker
      mapServicios.AddMarker(
        LLat,
        LLng,
        LNombre + ' (' + LTotal.ToString + ' servicios)',
        'assets/truck-icon.png',
        procedure(Sender: TObject)
        begin
          // Handle marker click
          ShowMessage(LNombre + ' tiene ' + LTotal.ToString + ' servicios asignados');
        end
      );
    end;
    
  except
    on E: Exception do
    begin
      ShowError('Error updating map: ' + E.Message);
    end;
  end;
end;

procedure TDashboardFrame.UpdateRecentServices;
var
  i: Integer;
  LRow: Integer;
begin
  try
    // Clear grid
    gridRecentServices.RowCount := 1; // Only header
    
    // Load recent services (mock data for demo)
    FApiService.GetRecentServices(
      10, // Limit
      procedure(Services: TJSONArray)
      begin
        try
          FreeAndNil(FRecentServices);
          FRecentServices := Services.Clone as TJSONArray;
          
          // Update grid
          gridRecentServices.RowCount := FRecentServices.Count + 1;
          
          for i := 0 to FRecentServices.Count - 1 do
          begin
            LRow := i + 1;
            
            with TJSONObject(FRecentServices.Items[i]) do
            begin
              gridRecentServices.Cells[0, LRow] := GetValue<string>('codigo', '');
              gridRecentServices.Cells[1, LRow] := GetValue<string>('cliente_nombre', '');
              gridRecentServices.Cells[2, LRow] := 
                FTranslationService.Translate('ESTADO_' + GetValue<string>('estado', ''));
              gridRecentServices.Cells[3, LRow] := 
                FormatDateTime('dd/mm/yyyy', ISO8601ToDate(GetValue<string>('fecha_servicio', '')));
              gridRecentServices.Cells[4, LRow] := 
                FTranslationService.Translate('PRIORIDAD_' + GetValue<string>('prioridad', ''));
              
              // Store service ID in row data
              gridRecentServices.RowData[LRow] := TObject(GetValue<Integer>('id', 0));
            end;
          end;
          
        except
          on E: Exception do
          begin
            ShowError('Error loading recent services: ' + E.Message);
          end;
        end;
      end,
      procedure(Error: string)
      begin
        ShowError('Error loading recent services: ' + Error);
      end
    );
    
  except
    on E: Exception do
    begin
      ShowError('Error updating recent services: ' + E.Message);
    end;
  end;
end;

procedure TDashboardFrame.btnNuevoServicioClick(Sender: TObject);
begin
  // Navigate to new service form
  if Assigned(ParentForm) and (ParentForm is TCustomForm) then
  begin
    // TODO: Navigate to new service form
    ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
  end;
end;

procedure TDashboardFrame.btnPlanificarClick(Sender: TObject);
begin
  // Navigate to planificador
  if Assigned(ParentForm) and (ParentForm is TCustomForm) then
  begin
    // TODO: Navigate to planificador
    ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
  end;
end;

procedure TDashboardFrame.btnVerMapaClick(Sender: TObject);
begin
  // Show full map view
  // TODO: Implement full map view
  ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
end;

procedure TDashboardFrame.gridRecentServicesCellClick(Sender: TObject; const ACol, ARow: Integer; const AValue: string);
var
  LServiceID: Integer;
begin
  if ARow > 0 then // Not header
  begin
    LServiceID := Integer(gridRecentServices.RowData[ARow]);
    if LServiceID > 0 then
    begin
      HandleServiceClick(LServiceID);
    end;
  end;
end;

procedure TDashboardFrame.HandleServiceClick(ServiceID: Integer);
begin
  // Show service details
  // TODO: Implement service detail view
  ShowMessage(Format(FTranslationService.Translate('SERVICE_DETAILS'), [ServiceID]));
end;

procedure TDashboardFrame.tmrUpdateTimer(Sender: TObject);
begin
  // Refresh dashboard data every 30 seconds
  LoadDashboardData;
end;

procedure TDashboardFrame.ShowLoading(const Show: Boolean);
begin
  // Show/hide loading state
  if Show then
  begin
    pnlContent.Enabled := False;
    pnlContent.Opacity := 0.5;
  end
  else
  begin
    pnlContent.Enabled := True;
    pnlContent.Opacity := 1.0;
  end;
end;

procedure TDashboardFrame.ShowError(const Msg: string);
begin
  // Show error message
  WebApplication.ShowMessage(Msg, mtError, [mbOK]);
end;

procedure TDashboardFrame.ShowSuccess(const Msg: string);
begin
  // Show success message
  WebApplication.ShowMessage(Msg, mtInformation, [mbOK]);
end;

end.