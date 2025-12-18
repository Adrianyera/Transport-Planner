unit ServiciosForm;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  WEBLib.Forms, WEBLib.Graphics, WEBLib.Controls, WEBLib.StdCtrls,
  WEBLib.ExtCtrls, WEBLib.ComCtrls, WEBLib.Dialogs, WEBLib.REST, WEBLib.JSON,
  WEBLib.DBGrid, WEBLib.DBCtrls, WEBLib.DB, WEBLib.MemDataset,
  WEBLib.LeafletMaps,
  
  BaseFrame, AuthService, TranslationService, ThemeService, NotificationService,
  UserModel, ServicioModel, ServiciosGrid, DateUtils;

type
  TServiciosFrame = class(TBaseFrame)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    pnlActions: TWebPanel;
    btnNuevo: TWebButton;
    btnFiltrar: TWebButton;
    btnExportar: TWebButton;
    
    // Filters panel
    pnlFilters: TWebPanel;
    lblEstado: TWebLabel;
    cmbEstado: TWebComboBox;
    lblPrioridad: TWebLabel;
    cmbPrioridad: TWebComboBox;
    lblFecha: TWebLabel;
    edtFecha: TWebEdit;
    btnAplicarFiltros: TWebButton;
    btnLimpiarFiltros: TWebButton;
    
    // Content panel
    pnlContent: TWebPanel;
    pnlGrid: TWebPanel;
    pnlDetails: TWebPanel;
    
    // Services grid
    gridServicios: TWebDBGrid;
    dsServicios: TWebDataSource;
    memServicios: TWebMemDataSet;
    
    // Service details
    pnlServiceDetails: TWebPanel;
    lblServiceTitle: TWebLabel;
    pnlServiceInfo: TWebPanel;
    lblServiceCode: TWebLabel;
    lblServiceClient: TWebLabel;
    lblServiceStatus: TWebLabel;
    lblServicePriority: TWebLabel;
    lblServiceDate: TWebLabel;
    lblServiceDriver: TWebLabel;
    lblServiceOrigin: TWebLabel;
    lblServiceDestination: TWebLabel;
    lblServiceMerchandise: TWebLabel;
    
    // Action buttons
    pnlServiceActions: TWebPanel;
    btnAsignar: TWebButton;
    btnCambiarEstado: TWebButton;
    btnEditar: TWebButton;
    btnEliminar: TWebButton;
    btnVerTracking: TWebButton;
    
    // Map
    pnlMap: TWebPanel;
    mapService: TWebLeafletMap;
    
    // Pagination
    pnlPagination: TWebPanel;
    btnFirst: TWebButton;
    btnPrevious: TWebButton;
    lblPageInfo: TWebLabel;
    btnNext: TWebButton;
    btnLast: TWebButton;
    
    // REST client
    RESTClient: TWebRESTClient;
    
    procedure WebFrameCreate(Sender: TObject);
    procedure btnNuevoClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnAplicarFiltrosClick(Sender: TObject);
    procedure btnLimpiarFiltrosClick(Sender: TObject);
    procedure gridServiciosCellClick(Sender: TObject; const ACol, ARow: Integer;
      const AValue: string);
    procedure btnAsignarClick(Sender: TObject);
    procedure btnCambiarEstadoClick(Sender: TObject);
    procedure btnEditarClick(Sender: TObject);
    procedure btnEliminarClick(Sender: TObject);
    procedure btnVerTrackingClick(Sender: TObject);
    procedure btnFirstClick(Sender: TObject);
    procedure btnPreviousClick(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnLastClick(Sender: TObject);
    
  private
    { Private declarations }
    FCurrentPage: Integer;
    FPageSize: Integer;
    FTotalRecords: Integer;
    FSelectedServiceID: Integer;
    FFilters: TDictionary<string, string>;
    
    procedure InitializeFrame;
    procedure SetupUI;
    procedure LoadServices;
    procedure LoadServiceDetails(ServiceID: Integer);
    procedure SetupFilters;
    procedure ApplyFilters;
    procedure ClearFilters;
    procedure UpdatePagination;
    procedure ShowServiceForm(ServiceID: Integer = 0);
    procedure ShowAssignmentForm(ServiceID: Integer);
    procedure ShowStatusChangeForm(ServiceID: Integer);
    procedure ShowTrackingForm(ServiceID: Integer);
    procedure UpdateServiceStatus(ServiceID: Integer; NewStatus: string);
    procedure DeleteService(ServiceID: Integer);
    procedure RefreshGrid;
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

var
  frmServicios: TServiciosFrame;

implementation

{$R *.dfm}

constructor TServiciosFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  
  FCurrentPage := 1;
  FPageSize := 25;
  FTotalRecords := 0;
  FSelectedServiceID := 0;
  FFilters := TDictionary<string, string>.Create;
end;

destructor TServiciosFrame.Destroy;
begin
  FreeAndNil(FFilters);
  
  inherited Destroy;
end;

procedure TServiciosFrame.DoInitialize;
begin
  inherited;
  
  InitializeFrame;
  SetupUI;
  SetupFilters;
  LoadServices;
end;

procedure TServiciosFrame.DoRefresh;
begin
  inherited;
  
  LoadServices;
end;

procedure TServiciosFrame.InitializeFrame;
begin
  // Frame setup
  Align := alClient;
  Margins.Top := 0;
  Margins.Bottom := 0;
  Margins.Left := 0;
  Margins.Right := 0;
  
  // Set title
  lblTitle.Caption := FTranslationService.Translate('SERVICIOS_TITLE');
  lblTitle.Font.Size := 24;
  lblTitle.Font.Style := [fsBold];
  lblTitle.Font.Color := TAlphaColors.Darkslategray;
  
  // Initialize dataset
  memServicios.FieldDefs.Add('id', ftInteger);
  memServicios.FieldDefs.Add('codigo', ftString, 50);
  memServicios.FieldDefs.Add('cliente_nombre', ftString, 100);
  memServicios.FieldDefs.Add('estado', ftString, 30);
  memServicios.FieldDefs.Add('prioridad', ftString, 20);
  memServicios.FieldDefs.Add('fecha_servicio', ftDate);
  memServicios.FieldDefs.Add('hora_inicio', ftTime);
  memServicios.FieldDefs.Add('chofer_nombre', ftString, 100);
  memServicios.FieldDefs.Add('direccion_origen', ftString, 200);
  memServicios.FieldDefs.Add('direccion_destino', ftString, 200);
  memServicios.FieldDefs.Add('mercancia_tipo', ftString, 100);
  memServicios.FieldDefs.Add('mercancia_peso', ftFloat);
  memServicios.FieldDefs.Add('mercancia_refrigerada', ftBoolean);
  memServicios.FieldDefs.Add('valor_mercancia', ftFloat);
  memServicios.FieldDefs.Add('notas', ftString, 500);
  
  memServicios.CreateDataSet;
  memServicios.Active := True;
end;

procedure TServiciosFrame.SetupUI;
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
  pnlHeader.Margins.Left := 0;
  pnlHeader.Margins.Right := 0;
  
  lblTitle.Align := alLeft;
  lblTitle.Margins.Top := 20;
  lblTitle.Margins.Left := 20;
  
  // Actions panel
  pnlActions.Align := alRight;
  pnlActions.Width := 400;
  pnlActions.Margins.Top := 10;
  pnlActions.Margins.Right := 20;
  
  btnNuevo.Caption := FTranslationService.Translate('BTN_NUEVO');
  btnNuevo.Align := alLeft;
  btnNuevo.Width := 120;
  btnNuevo.Margins.Top := 10;
  btnNuevo.Margins.Bottom := 10;
  btnNuevo.Margins.Left := 0;
  btnNuevo.Margins.Right := 10;
  btnNuevo.Font.Size := 14;
  btnNuevo.ElementClassName := 'btn-primary';
  
  btnFiltrar.Caption := FTranslationService.Translate('BTN_FILTRAR');
  btnFiltrar.Align := alLeft;
  btnFiltrar.Width := 120;
  btnFiltrar.Margins.Top := 10;
  btnFiltrar.Margins.Bottom := 10;
  btnFiltrar.Margins.Left := 0;
  btnFiltrar.Margins.Right := 10;
  btnFiltrar.Font.Size := 14;
  btnFiltrar.ElementClassName := 'btn-secondary';
  
  btnExportar.Caption := FTranslationService.Translate('BTN_EXPORTAR');
  btnExportar.Align := alLeft;
  btnExportar.Width := 120;
  btnExportar.Margins.Top := 10;
  btnExportar.Margins.Bottom := 10;
  btnExportar.Margins.Left := 0;
  btnExportar.Margins.Right := 0;
  btnExportar.Font.Size := 14;
  btnExportar.ElementClassName := 'btn-outline';
  
  // Filters panel
  pnlFilters.Align := alTop;
  pnlFilters.Height := 80;
  pnlFilters.Margins.Top := 0;
  pnlFilters.Margins.Bottom := 20;
  pnlFilters.Margins.Left := 20;
  pnlFilters.Margins.Right := 20;
  pnlFilters.Visible := False;
  pnlFilters.ElementClassName := 'filters-panel';
  
  // Estado filter
  lblEstado.Caption := FTranslationService.Translate('LBL_ESTADO');
  lblEstado.Align := alLeft;
  lblEstado.Margins.Top := 20;
  lblEstado.Margins.Bottom := 20;
  lblEstado.Margins.Left := 0;
  lblEstado.Margins.Right := 10;
  lblEstado.Font.Size := 14;
  lblEstado.Width := 60;
  
  cmbEstado.Align := alLeft;
  cmbEstado.Width := 150;
  cmbEstado.Margins.Top := 15;
  cmbEstado.Margins.Bottom := 15;
  cmbEstado.Margins.Left := 0;
  cmbEstado.Margins.Right := 20;
  cmbEstado.Font.Size := 14;
  
  // Prioridad filter
  lblPrioridad.Caption := FTranslationService.Translate('LBL_PRIORIDAD');
  lblPrioridad.Align := alLeft;
  lblPrioridad.Margins.Top := 20;
  lblPrioridad.Margins.Bottom := 20;
  lblPrioridad.Margins.Left := 0;
  lblPrioridad.Margins.Right := 10;
  lblPrioridad.Font.Size := 14;
  lblPrioridad.Width := 70;
  
  cmbPrioridad.Align := alLeft;
  cmbPrioridad.Width := 150;
  cmbPrioridad.Margins.Top := 15;
  cmbPrioridad.Margins.Bottom := 15;
  cmbPrioridad.Margins.Left := 0;
  cmbPrioridad.Margins.Right := 20;
  cmbPrioridad.Font.Size := 14;
  
  // Fecha filter
  lblFecha.Caption := FTranslationService.Translate('LBL_FECHA');
  lblFecha.Align := alLeft;
  lblFecha.Margins.Top := 20;
  lblFecha.Margins.Bottom := 20;
  lblFecha.Margins.Left := 0;
  lblFecha.Margins.Right := 10;
  lblFecha.Font.Size := 14;
  lblFecha.Width := 50;
  
  edtFecha.Align := alLeft;
  edtFecha.Width := 150;
  edtFecha.Margins.Top := 15;
  edtFecha.Margins.Bottom := 15;
  edtFecha.Margins.Left := 0;
  edtFecha.Margins.Right := 20;
  edtFecha.Font.Size := 14;
  edtFecha.InputType := itDate;
  
  // Filter buttons
  btnAplicarFiltros.Caption := FTranslationService.Translate('BTN_APLICAR');
  btnAplicarFiltros.Align := alLeft;
  btnAplicarFiltros.Width := 120;
  btnAplicarFiltros.Margins.Top := 15;
  btnAplicarFiltros.Margins.Bottom := 15;
  btnAplicarFiltros.Margins.Left := 0;
  btnAplicarFiltros.Margins.Right := 10;
  btnAplicarFiltros.Font.Size := 14;
  btnAplicarFiltros.ElementClassName := 'btn-primary';
  
  btnLimpiarFiltros.Caption := FTranslationService.Translate('BTN_LIMPIAR');
  btnLimpiarFiltros.Align := alLeft;
  btnLimpiarFiltros.Width := 120;
  btnLimpiarFiltros.Margins.Top := 15;
  btnLimpiarFiltros.Margins.Bottom := 15;
  btnLimpiarFiltros.Margins.Left := 0;
  btnLimpiarFiltros.Margins.Right := 0;
  btnLimpiarFiltros.Font.Size := 14;
  btnLimpiarFiltros.ElementClassName := 'btn-outline';
  
  // Content panel
  pnlContent.Align := alClient;
  pnlContent.Margins.Top := 0;
  pnlContent.Margins.Bottom := 60;
  pnlContent.Margins.Left := 20;
  pnlContent.Margins.Right := 20;
  
  // Grid panel
  pnlGrid.Align := alClient;
  pnlGrid.Margins.Top := 0;
  pnlGrid.Margins.Bottom := 0;
  pnlGrid.Margins.Left := 0;
  pnlGrid.Margins.Right := 0;
  
  gridServicios.Align := alClient;
  gridServicios.Margins.Top := 0;
  gridServicios.Margins.Bottom := 0;
  gridServicios.Margins.Left := 0;
  gridServicios.Margins.Right := 0;
  gridServicios.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect];
  gridServicios.DataSource := dsServicios;
  
  // Details panel
  pnlDetails.Align := alRight;
  pnlDetails.Width := 400;
  pnlDetails.Margins.Top := 0;
  pnlDetails.Margins.Bottom := 0;
  pnlDetails.Margins.Left := 20;
  pnlDetails.Margins.Right := 0;
  pnlDetails.Visible := False;
  pnlDetails.ElementClassName := 'details-panel';
  
  // Service details
  pnlServiceDetails.Align := alClient;
  pnlServiceDetails.Margins.Top := 0;
  pnlServiceDetails.Margins.Bottom := 0;
  pnlServiceDetails.Margins.Left := 0;
  pnlServiceDetails.Margins.Right := 0;
  
  lblServiceTitle.Caption := FTranslationService.Translate('SERVICE_DETAILS');
  lblServiceTitle.Align := alTop;
  lblServiceTitle.Margins.Top := 20;
  lblServiceTitle.Margins.Bottom := 20;
  lblServiceTitle.Margins.Left := 20;
  lblServiceTitle.Margins.Right := 20;
  lblServiceTitle.Font.Size := 18;
  lblServiceTitle.Font.Style := [fsBold];
  
  pnlServiceInfo.Align := alClient;
  pnlServiceInfo.Margins.Top := 0;
  pnlServiceInfo.Margins.Bottom := 0;
  pnlServiceInfo.Margins.Left := 20;
  pnlServiceInfo.Margins.Right := 20;
  
  // Service info labels
  lblServiceCode.Align := alTop;
  lblServiceCode.Margins.Top := 0;
  lblServiceCode.Margins.Bottom := 10;
  lblServiceCode.Font.Size := 14;
  lblServiceCode.WordWrap := True;
  
  lblServiceClient.Align := alTop;
  lblServiceClient.Margins.Top := 0;
  lblServiceClient.Margins.Bottom := 10;
  lblServiceClient.Font.Size := 14;
  lblServiceClient.WordWrap := True;
  
  lblServiceStatus.Align := alTop;
  lblServiceStatus.Margins.Top := 0;
  lblServiceStatus.Margins.Bottom := 10;
  lblServiceStatus.Font.Size := 14;
  lblServiceStatus.WordWrap := True;
  
  lblServicePriority.Align := alTop;
  lblServicePriority.Margins.Top := 0;
  lblServicePriority.Margins.Bottom := 10;
  lblServicePriority.Font.Size := 14;
  lblServicePriority.WordWrap := True;
  
  lblServiceDate.Align := alTop;
  lblServiceDate.Margins.Top := 0;
  lblServiceDate.Margins.Bottom := 10;
  lblServiceDate.Font.Size := 14;
  lblServiceDate.WordWrap := True;
  
  lblServiceDriver.Align := alTop;
  lblServiceDriver.Margins.Top := 0;
  lblServiceDriver.Margins.Bottom := 10;
  lblServiceDriver.Font.Size := 14;
  lblServiceDriver.WordWrap := True;
  
  lblServiceOrigin.Align := alTop;
  lblServiceOrigin.Margins.Top := 0;
  lblServiceOrigin.Margins.Bottom := 10;
  lblServiceOrigin.Font.Size := 14;
  lblServiceOrigin.WordWrap := True;
  
  lblServiceDestination.Align := alTop;
  lblServiceDestination.Margins.Top := 0;
  lblServiceDestination.Margins.Bottom := 10;
  lblServiceDestination.Font.Size := 14;
  lblServiceDestination.WordWrap := True;
  
  lblServiceMerchandise.Align := alTop;
  lblServiceMerchandise.Margins.Top := 0;
  lblServiceMerchandise.Margins.Bottom := 10;
  lblServiceMerchandise.Font.Size := 14;
  lblServiceMerchandise.WordWrap := True;
  
  // Action buttons
  pnlServiceActions.Align := alBottom;
  pnlServiceActions.Height := 200;
  pnlServiceActions.Margins.Top := 20;
  pnlServiceActions.Margins.Bottom := 20;
  pnlServiceActions.Margins.Left := 20;
  pnlServiceActions.Margins.Right := 20;
  
  btnAsignar.Caption := FTranslationService.Translate('BTN_ASIGNAR');
  btnAsignar.Align := alTop;
  btnAsignar.Height := 40;
  btnAsignar.Margins.Top := 0;
  btnAsignar.Margins.Bottom := 10;
  btnAsignar.Margins.Left := 0;
  btnAsignar.Margins.Right := 0;
  btnAsignar.Font.Size := 12;
  btnAsignar.ElementClassName := 'btn-primary';
  btnAsignar.OnClick := btnAsignarClick;
  
  btnCambiarEstado.Caption := FTranslationService.Translate('BTN_CAMBIAR_ESTADO');
  btnCambiarEstado.Align := alTop;
  btnCambiarEstado.Height := 40;
  btnCambiarEstado.Margins.Top := 0;
  btnCambiarEstado.Margins.Bottom := 10;
  btnCambiarEstado.Margins.Left := 0;
  btnCambiarEstado.Margins.Right := 0;
  btnCambiarEstado.Font.Size := 12;
  btnCambiarEstado.ElementClassName := 'btn-secondary';
  btnCambiarEstado.OnClick := btnCambiarEstadoClick;
  
  btnEditar.Caption := FTranslationService.Translate('BTN_EDITAR');
  btnEditar.Align := alTop;
  btnEditar.Height := 40;
  btnEditar.Margins.Top := 0;
  btnEditar.Margins.Bottom := 10;
  btnEditar.Margins.Left := 0;
  btnEditar.Margins.Right := 0;
  btnEditar.Font.Size := 12;
  btnEditar.ElementClassName := 'btn-outline';
  btnEditar.OnClick := btnEditarClick;
  
  btnEliminar.Caption := FTranslationService.Translate('BTN_ELIMINAR');
  btnEliminar.Align := alTop;
  btnEliminar.Height := 40;
  btnEliminar.Margins.Top := 0;
  btnEliminar.Margins.Bottom := 10;
  btnEliminar.Margins.Left := 0;
  btnEliminar.Margins.Right := 0;
  btnEliminar.Font.Size := 12;
  btnEliminar.ElementClassName := 'btn-danger';
  btnEliminar.OnClick := btnEliminarClick;
  
  btnVerTracking.Caption := FTranslationService.Translate('BTN_VER_TRACKING');
  btnVerTracking.Align := alTop;
  btnVerTracking.Height := 40;
  btnVerTracking.Margins.Top := 0;
  btnVerTracking.Margins.Bottom := 0;
  btnVerTracking.Margins.Left := 0;
  btnVerTracking.Margins.Right := 0;
  btnVerTracking.Font.Size := 12;
  btnVerTracking.ElementClassName := 'btn-info';
  btnVerTracking.OnClick := btnVerTrackingClick;
  
  // Map panel
  pnlMap.Align := alBottom;
  pnlMap.Height := 200;
  pnlMap.Margins.Top := 20;
  pnlMap.Margins.Bottom := 0;
  pnlMap.Margins.Left := 0;
  pnlMap.Margins.Right := 0;
  pnlMap.Visible := False;
  
  mapService.Align := alClient;
  mapService.Margins.Top := 0;
  mapService.Margins.Bottom := 0;
  mapService.Margins.Left := 0;
  mapService.Margins.Right := 0;
  mapService.Zoom := 10;
  
  // Pagination
  pnlPagination.Align := alBottom;
  pnlPagination.Height := 50;
  pnlPagination.Margins.Top := 20;
  pnlPagination.Margins.Bottom := 0;
  pnlPagination.Margins.Left := 20;
  pnlPagination.Margins.Right := 20;
  pnlPagination.ElementClassName := 'pagination-panel';
  
  btnFirst.Caption := '«';
  btnFirst.Align := alLeft;
  btnFirst.Width := 40;
  btnFirst.Margins.Top := 5;
  btnFirst.Margins.Bottom := 5;
  btnFirst.Margins.Left := 0;
  btnFirst.Margins.Right := 5;
  btnFirst.Font.Size := 14;
  btnFirst.OnClick := btnFirstClick;
  
  btnPrevious.Caption := '‹';
  btnPrevious.Align := alLeft;
  btnPrevious.Width := 40;
  btnPrevious.Margins.Top := 5;
  btnPrevious.Margins.Bottom := 5;
  btnPrevious.Margins.Left := 0;
  btnPrevious.Margins.Right := 5;
  btnPrevious.Font.Size := 14;
  btnPrevious.OnClick := btnPreviousClick;
  
  lblPageInfo.Align := alClient;
  lblPageInfo.Margins.Top := 10;
  lblPageInfo.Margins.Bottom := 10;
  lblPageInfo.Margins.Left := 10;
  lblPageInfo.Margins.Right := 10;
  lblPageInfo.Font.Size := 14;
  lblPageInfo.TextSettings.HorzAlign := taCenter;
  
  btnNext.Caption := '›';
  btnNext.Align := alRight;
  btnNext.Width := 40;
  btnNext.Margins.Top := 5;
  btnNext.Margins.Bottom := 5;
  btnNext.Margins.Left := 5;
  btnNext.Margins.Right := 0;
  btnNext.Font.Size := 14;
  btnNext.OnClick := btnNextClick;
  
  btnLast.Caption := '»';
  btnLast.Align := alRight;
  btnLast.Width := 40;
  btnLast.Margins.Top := 5;
  btnLast.Margins.Bottom := 5;
  btnLast.Margins.Left := 5;
  btnLast.Margins.Right := 0;
  btnLast.Font.Size := 14;
  btnLast.OnClick := btnLastClick;
end;

procedure TServiciosFrame.SetupFilters;
begin
  // Estado options
  cmbEstado.Items.Clear;
  cmbEstado.Items.Add(FTranslationService.Translate('FILTER_ALL'));
  cmbEstado.Items.Add(FTranslationService.Translate('ESTADO_PENDIENTE'));
  cmbEstado.Items.Add(FTranslationService.Translate('ESTADO_ASIGNADO'));
  cmbEstado.Items.Add(FTranslationService.Translate('ESTADO_EN_CURSO'));
  cmbEstado.Items.Add(FTranslationService.Translate('ESTADO_COMPLETADO'));
  cmbEstado.Items.Add(FTranslationService.Translate('ESTADO_ANULADO'));
  cmbEstado.ItemIndex := 0;
  
  // Prioridad options
  cmbPrioridad.Items.Clear;
  cmbPrioridad.Items.Add(FTranslationService.Translate('FILTER_ALL'));
  cmbPrioridad.Items.Add(FTranslationService.Translate('PRIORIDAD_BAJA'));
  cmbPrioridad.Items.Add(FTranslationService.Translate('PRIORIDAD_MEDIA'));
  cmbPrioridad.Items.Add(FTranslationService.Translate('PRIORIDAD_ALTA'));
  cmbPrioridad.Items.Add(FTranslationService.Translate('PRIORIDAD_URGENTE'));
  cmbPrioridad.ItemIndex := 0;
end;

procedure TServiciosFrame.LoadServices;
var
  LEstado, LPrioridad, LFecha: string;
begin
  ShowLoading(True);
  
  // Get filter values
  LEstado := '';
  if cmbEstado.ItemIndex > 0 then
    LEstado := cmbEstado.Items[cmbEstado.ItemIndex];
    
  LPrioridad := '';
  if cmbPrioridad.ItemIndex > 0 then
    LPrioridad := cmbPrioridad.Items[cmbPrioridad.ItemIndex];
    
  LFecha := edtFecha.Text;
  
  // Load services from API
  FApiService.GetServicios(
    FCurrentPage,
    FPageSize,
    LEstado,
    LPrioridad,
    LFecha,
    FCurrentUser.Rol,
    FCurrentUser.ZonaID,
    procedure(Services: TJSONArray; Total: Integer)
    begin
      try
        FTotalRecords := Total;
        
        // Update dataset
        memServicios.EmptyDataSet;
        
        for var i := 0 to Services.Count - 1 do
        begin
          memServicios.Append;
          
          with TJSONObject(Services.Items[i]) do
          begin
            memServicios.FieldByName('id').AsInteger := GetValue<Integer>('id', 0);
            memServicios.FieldByName('codigo').AsString := GetValue<string>('codigo', '');
            memServicios.FieldByName('cliente_nombre').AsString := GetValue<string>('cliente_nombre', '');
            memServicios.FieldByName('estado').AsString := GetValue<string>('estado', '');
            memServicios.FieldByName('prioridad').AsString := GetValue<string>('prioridad', '');
            memServicios.FieldByName('fecha_servicio').AsDateTime := 
              ISO8601ToDate(GetValue<string>('fecha_servicio', ''));
            memServicios.FieldByName('hora_inicio').AsDateTime := 
              StrToTime(GetValue<string>('hora_inicio', '00:00'));
            memServicios.FieldByName('chofer_nombre').AsString := 
              GetValue<string>('chofer_nombre', '') + ' ' + 
              GetValue<string>('chofer_apellidos', '');
            memServicios.FieldByName('direccion_origen').AsString := GetValue<string>('direccion_origen', '');
            memServicios.FieldByName('direccion_destino').AsString := GetValue<string>('direccion_destino', '');
            memServicios.FieldByName('mercancia_tipo').AsString := GetValue<string>('mercancia_tipo', '');
            memServicios.FieldByName('mercancia_peso').AsFloat := GetValue<Double>('mercancia_peso', 0);
            memServicios.FieldByName('mercancia_refrigerada').AsBoolean := GetValue<Boolean>('mercancia_refrigerada', False);
            memServicios.FieldByName('valor_mercancia').AsFloat := GetValue<Double>('valor_mercancia', 0);
            memServicios.FieldByName('notas').AsString := GetValue<string>('notas', '');
          end;
          
          memServicios.Post;
        end;
        
        UpdatePagination;
        ShowLoading(False);
        
      except
        on E: Exception do
        begin
          ShowLoading(False);
          ShowError('Error loading services: ' + E.Message);
        end;
      end;
    end,
    procedure(Error: string)
    begin
      ShowLoading(False);
      ShowError('Error loading services: ' + Error);
    end
  );
end;

procedure TServiciosFrame.LoadServiceDetails(ServiceID: Integer);
begin
  if ServiceID <= 0 then Exit;
  
  // Load service details from API
  FApiService.GetServicioByID(
    ServiceID,
    procedure(Service: TJSONObject)
    begin
      try
        FSelectedServiceID := ServiceID;
        
        // Update UI
        with Service do
        begin
          lblServiceCode.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_CODIGO'),
            GetValue<string>('codigo', '')
          ]);
          
          lblServiceClient.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_CLIENTE'),
            GetValue<string>('cliente_nombre', '')
          ]);
          
          lblServiceStatus.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_ESTADO'),
            FTranslationService.Translate('ESTADO_' + GetValue<string>('estado', ''))
          ]);
          
          lblServicePriority.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_PRIORIDAD'),
            FTranslationService.Translate('PRIORIDAD_' + GetValue<string>('prioridad', ''))
          ]);
          
          lblServiceDate.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_FECHA'),
            FormatDateTime('dd/mm/yyyy', ISO8601ToDate(GetValue<string>('fecha_servicio', '')))
          ]);
          
          lblServiceDriver.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_CHOFER'),
            GetValue<string>('chofer_nombre', '') + ' ' + 
            GetValue<string>('chofer_apellidos', '')
          ]);
          
          lblServiceOrigin.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_ORIGEN'),
            GetValue<string>('direccion_origen', '')
          ]);
          
          lblServiceDestination.Caption := Format('%s: %s', [
            FTranslationService.Translate('LBL_DESTINO'),
            GetValue<string>('direccion_destino', '')
          ]);
          
          lblServiceMerchandise.Caption := Format('%s: %s (%.2f kg)', [
            FTranslationService.Translate('LBL_MERCANCIA'),
            GetValue<string>('mercancia_tipo', ''),
            GetValue<Double>('mercancia_peso', 0)
          ]);
        end;
        
        // Show details panel
        pnlDetails.Visible := True;
        
        // Update map if coordinates available
        if Service.GetValue<Double>('origen_lat', 0) <> 0 then
        begin
          pnlMap.Visible := True;
          mapService.ClearMarkers;
          mapService.AddMarker(
            Service.GetValue<Double>('origen_lat', 0),
            Service.GetValue<Double>('origen_lng', 0),
            FTranslationService.Translate('LBL_ORIGEN'),
            'assets/origin-icon.png'
          );
          mapService.AddMarker(
            Service.GetValue<Double>('destino_lat', 0),
            Service.GetValue<Double>('destino_lng', 0),
            FTranslationService.Translate('LBL_DESTINO'),
            'assets/destination-icon.png'
          );
          mapService.ZoomToMarkers;
        end
        else
        begin
          pnlMap.Visible := False;
        end;
        
        // Update button states based on user role and service status
        UpdateActionButtons(Service);
        
      except
        on E: Exception do
        begin
          ShowError('Error loading service details: ' + E.Message);
        end;
      end;
    end,
    procedure(Error: string)
    begin
      ShowError('Error loading service details: ' + Error);
    end
  );
end;

procedure TServiciosFrame.UpdateActionButtons(Service: TJSONObject);
var
  LEstado: string;
  LRol: string;
begin
  LEstado := Service.GetValue<string>('estado', '');
  LRol := FCurrentUser.Rol;
  
  // Asignar button
  btnAsignar.Visible := (LRol in ['ADMIN', 'RESPONSABLE_ZONA']) and 
                         (LEstado = 'PENDIENTE');
  
  // Cambiar Estado button
  btnCambiarEstado.Visible := (LRol in ['ADMIN', 'RESPONSABLE_ZONA', 'CHOFER']);
  
  // Editar button
  btnEditar.Visible := (LRol in ['ADMIN', 'RESPONSABLE_ZONA']);
  
  // Eliminar button
  btnEliminar.Visible := (LRol = 'ADMIN');
  
  // Ver Tracking button
  btnVerTracking.Visible := (LEstado in ['ASIGNADO', 'EN_CURSO', 'COMPLETADO']);
end;

procedure TServiciosFrame.btnNuevoClick(Sender: TObject);
begin
  ShowServiceForm(0);
end;

procedure TServiciosFrame.btnFiltrarClick(Sender: TObject);
begin
  pnlFilters.Visible := not pnlFilters.Visible;
end;

procedure TServiciosFrame.btnAplicarFiltrosClick(Sender: TObject);
begin
  ApplyFilters;
  FCurrentPage := 1;
  LoadServices;
end;

procedure TServiciosFrame.btnLimpiarFiltrosClick(Sender: TObject);
begin
  ClearFilters;
  FCurrentPage := 1;
  LoadServices;
end;

procedure TServiciosFrame.gridServiciosCellClick(Sender: TObject; const ACol, ARow: Integer; const AValue: string);
var
  LServiceID: Integer;
begin
  if ARow >= 0 then
  begin
    LServiceID := memServicios.FieldByName('id').AsInteger;
    if LServiceID > 0 then
    begin
      LoadServiceDetails(LServiceID);
    end;
  end;
end;

procedure TServiciosFrame.btnAsignarClick(Sender: TObject);
begin
  if FSelectedServiceID > 0 then
  begin
    ShowAssignmentForm(FSelectedServiceID);
  end;
end;

procedure TServiciosFrame.btnCambiarEstadoClick(Sender: TObject);
begin
  if FSelectedServiceID > 0 then
  begin
    ShowStatusChangeForm(FSelectedServiceID);
  end;
end;

procedure TServiciosFrame.btnEditarClick(Sender: TObject);
begin
  if FSelectedServiceID > 0 then
  begin
    ShowServiceForm(FSelectedServiceID);
  end;
end;

procedure TServiciosFrame.btnEliminarClick(Sender: TObject);
begin
  if FSelectedServiceID > 0 then
  begin
    DeleteService(FSelectedServiceID);
  end;
end;

procedure TServiciosFrame.btnVerTrackingClick(Sender: TObject);
begin
  if FSelectedServiceID > 0 then
  begin
    ShowTrackingForm(FSelectedServiceID);
  end;
end;

procedure TServiciosFrame.btnFirstClick(Sender: TObject);
begin
  if FCurrentPage > 1 then
  begin
    FCurrentPage := 1;
    LoadServices;
  end;
end;

procedure TServiciosFrame.btnPreviousClick(Sender: TObject);
begin
  if FCurrentPage > 1 then
  begin
    FCurrentPage := FCurrentPage - 1;
    LoadServices;
  end;
end;

procedure TServiciosFrame.btnNextClick(Sender: TObject);
begin
  if FCurrentPage < Ceil(FTotalRecords / FPageSize) then
  begin
    FCurrentPage := FCurrentPage + 1;
    LoadServices;
  end;
end;

procedure TServiciosFrame.btnLastClick(Sender: TObject);
var
  LTotalPages: Integer;
begin
  LTotalPages := Ceil(FTotalRecords / FPageSize);
  if FCurrentPage < LTotalPages then
  begin
    FCurrentPage := LTotalPages;
    LoadServices;
  end;
end;

procedure TServiciosFrame.ApplyFilters;
begin
  FFilters.Clear;
  
  if cmbEstado.ItemIndex > 0 then
    FFilters.Add('estado', cmbEstado.Items[cmbEstado.ItemIndex]);
    
  if cmbPrioridad.ItemIndex > 0 then
    FFilters.Add('prioridad', cmbPrioridad.Items[cmbPrioridad.ItemIndex]);
    
  if not edtFecha.Text.IsEmpty then
    FFilters.Add('fecha', edtFecha.Text);
end;

procedure TServiciosFrame.ClearFilters;
begin
  cmbEstado.ItemIndex := 0;
  cmbPrioridad.ItemIndex := 0;
  edtFecha.Text := '';
  FFilters.Clear;
end;

procedure TServiciosFrame.UpdatePagination;
begin
  var LTotalPages := Ceil(FTotalRecords / FPageSize);
  
  lblPageInfo.Caption := Format('%d %s %d', [
    FCurrentPage,
    FTranslationService.Translate('LBL_OF'),
    LTotalPages
  ]);
  
  btnFirst.Enabled := FCurrentPage > 1;
  btnPrevious.Enabled := FCurrentPage > 1;
  btnNext.Enabled := FCurrentPage < LTotalPages;
  btnLast.Enabled := FCurrentPage < LTotalPages;
end;

procedure TServiciosFrame.ShowServiceForm(ServiceID: Integer);
begin
  // TODO: Implement service form
  ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
end;

procedure TServiciosFrame.ShowAssignmentForm(ServiceID: Integer);
begin
  // TODO: Implement assignment form
  ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
end;

procedure TServiciosFrame.ShowStatusChangeForm(ServiceID: Integer);
begin
  // TODO: Implement status change form
  ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
end;

procedure TServiciosFrame.ShowTrackingForm(ServiceID: Integer);
begin
  // TODO: Implement tracking form
  ShowMessage(FTranslationService.Translate('FEATURE_COMING_SOON'));
end;

procedure TServiciosFrame.UpdateServiceStatus(ServiceID: Integer; NewStatus: string);
begin
  ShowLoading(True);
  
  FApiService.UpdateServiceStatus(
    ServiceID,
    NewStatus,
    FCurrentUser.ID,
    procedure(Success: Boolean)
    begin
      ShowLoading(False);
      
      if Success then
      begin
        ShowSuccess(FTranslationService.Translate('STATUS_UPDATED_SUCCESS'));
        RefreshGrid;
        
        if FSelectedServiceID = ServiceID then
        begin
          LoadServiceDetails(ServiceID);
        end;
      end
      else
      begin
        ShowError(FTranslationService.Translate('STATUS_UPDATE_ERROR'));
      end;
    end,
    procedure(Error: string)
    begin
      ShowLoading(False);
      ShowError('Error updating status: ' + Error);
    end
  );
end;

procedure TServiciosFrame.DeleteService(ServiceID: Integer);
begin
  if MessageDlg(
    FTranslationService.Translate('CONFIRM_DELETE_SERVICE'),
    TMsgDlgType.mtConfirmation,
    [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
    procedure(const AResult: TModalResult)
    begin
      if AResult = mrYes then
      begin
        ShowLoading(True);
        
        FApiService.DeleteService(
          ServiceID,
          FCurrentUser.ID,
          procedure(Success: Boolean)
          begin
            ShowLoading(False);
            
            if Success then
            begin
              ShowSuccess(FTranslationService.Translate('SERVICE_DELETED_SUCCESS'));
              RefreshGrid;
              
              if FSelectedServiceID = ServiceID then
              begin
                pnlDetails.Visible := False;
                FSelectedServiceID := 0;
              end;
            end
            else
            begin
              ShowError(FTranslationService.Translate('SERVICE_DELETE_ERROR'));
            end;
          end,
          procedure(Error: string)
          begin
            ShowLoading(False);
            ShowError('Error deleting service: ' + Error);
          end
        );
      end;
    end
  ) then;
end;

procedure TServiciosFrame.RefreshGrid;
begin
  LoadServices;
end;

procedure TServiciosFrame.ShowLoading(const Show: Boolean);
begin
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

procedure TServiciosFrame.ShowError(const Msg: string);
begin
  WebApplication.ShowMessage(Msg, mtError, [mbOK]);
end;

procedure TServiciosFrame.ShowSuccess(const Msg: string);
begin
  WebApplication.ShowMessage(Msg, mtInformation, [mbOK]);
end;

end.