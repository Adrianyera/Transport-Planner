unit AdminForm;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.DBGrids, WEBLib.DBCtrls, Data.DB, WEBLib.JSON, WebLib.REST,
  BaseFrame, TranslationService, AuthService, NotificationService;

type
  TAdminFrame = class(TBaseFrame)
    pcAdmin: TWebPageControl;
    tsUsuarios: TWebTabSheet;
    tsZonas: TWebTabSheet;
    tsClientes: TWebTabSheet;
    tsConfiguracion: TWebTabSheet;
    tsAuditoria: TWebTabSheet;
    pnlUsuarios: TWebPanel;
    pnlZonas: TWebPanel;
    pnlClientes: TWebPanel;
    pnlConfig: TWebPanel;
    pnlAuditoria: TWebPanel;
    gridUsuarios: TWebDBGrid;
    gridZonas: TWebDBGrid;
    gridClientes: TWebDBGrid;
    gridAuditoria: TWebDBGrid;
    pnlUsuariosTop: TWebPanel;
    pnlZonasTop: TWebPanel;
    pnlClientesTop: TWebPanel;
    pnlAuditoriaTop: TWebPanel;
    btnNuevoUsuario: TWebButton;
    btnEditarUsuario: TWebButton;
    btnEliminarUsuario: TWebButton;
    btnNuevaZona: TWebButton;
    btnEditarZona: TWebButton;
    btnEliminarZona: TWebButton;
    btnNuevoCliente: TWebButton;
    btnEditarCliente: TWebButton;
    btnEliminarCliente: TWebButton;
    btnExportarAuditoria: TWebButton;
    edtBuscarUsuario: TWebEdit;
    edtBuscarZona: TWebEdit;
    edtBuscarCliente: TWebEdit;
    edtBuscarAuditoria: TWebEdit;
    cbFiltroRol: TWebComboBox;
    cbFiltroEstado: TWebComboBox;
    cbFiltroZona: TWebComboBox;
    cbFiltroCliente: TWebComboBox;
    cbFiltroTabla: TWebComboBox;
    pnlConfigLeft: TWebPanel;
    pnlConfigRight: TWebPanel;
    gbConfigGeneral: TWebGroupBox;
    gbConfigEmail: TWebGroupBox;
    gbConfigSeguridad: TWebGroupBox;
    gbConfigBackup: TWebGroupBox;
    lblNombreEmpresa: TWebLabel;
    edtNombreEmpresa: TWebEdit;
    lblLogo: TWebLabel;
    imgLogo: TWebImageControl;
    btnCambiarLogo: TWebButton;
    lblIdioma: TWebLabel;
    cbIdioma: TWebComboBox;
    lblTema: TWebLabel;
    cbTema: TWebComboBox;
    lblServidorSMTP: TWebLabel;
    edtServidorSMTP: TWebEdit;
    lblPuertoSMTP: TWebLabel;
    edtPuertoSMTP: TWebEdit;
    lblUsuarioSMTP: TWebLabel;
    edtUsuarioSMTP: TWebEdit;
    lblPasswordSMTP: TWebLabel;
    edtPasswordSMTP: TWebEdit;
    lblSSL: TWebLabel;
    cbSSL: TWebCheckBox;
    lblIntentosLogin: TWebLabel;
    edtIntentosLogin: TWebEdit;
    lblTiempoBloqueo: TWebLabel;
    edtTiempoBloqueo: TWebEdit;
    lblLongitudMinima: TWebLabel;
    edtLongitudMinima: TWebEdit;
    lblComplejidad: TWebLabel;
    cbComplejidad: TWebCheckBox;
    lblFrecuenciaBackup: TWebLabel;
    cbFrecuenciaBackup: TWebComboBox;
    lblRutaBackup: TWebLabel;
    edtRutaBackup: TWebEdit;
    btnSeleccionarRuta: TWebButton;
    btnGuardarConfig: TWebButton;
    btnRealizarBackup: TWebButton;
    procedure WebFrameCreate(Sender: TObject);
    procedure btnNuevoUsuarioClick(Sender: TObject);
    procedure btnEditarUsuarioClick(Sender: TObject);
    procedure btnEliminarUsuarioClick(Sender: TObject);
    procedure btnNuevaZonaClick(Sender: TObject);
    procedure btnEditarZonaClick(Sender: TObject);
    procedure btnEliminarZonaClick(Sender: TObject);
    procedure btnNuevoClienteClick(Sender: TObject);
    procedure btnEditarClienteClick(Sender: TObject);
    procedure btnEliminarClienteClick(Sender: TObject);
    procedure btnGuardarConfigClick(Sender: TObject);
    procedure btnExportarAuditoriaClick(Sender: TObject);
    procedure edtBuscarUsuarioChange(Sender: TObject);
    procedure cbFiltroRolChange(Sender: TObject);
    procedure pcAdminChange(Sender: TObject);
  private
    { Private declarations }
    FUsuarioDS: TDataSource;
    FZonaDS: TDataSource;
    FClienteDS: TDataSource;
    FAuditoriaDS: TDataSource;
    procedure InitializeComponents;
    procedure LoadUsuarios;
    procedure LoadZonas;
    procedure LoadClientes;
    procedure LoadAuditoria;
    procedure LoadConfiguracion;
    procedure ShowUsuarioModal(IsEdit: Boolean = False);
    procedure ShowZonaModal(IsEdit: Boolean = False);
    procedure ShowClienteModal(IsEdit: Boolean = False);
    procedure ApplyFilters;
    procedure ExportarAuditoria;
    procedure GuardarConfiguracion;
  public
    { Public declarations }
    procedure AfterConstruction; override;
    procedure RefreshData;
  end;

implementation

{$R *.dfm}

uses MainForm, DialogUsuario, DialogZona, DialogCliente;

procedure TAdminFrame.AfterConstruction;
begin
  inherited;
  Name := 'AdminFrame';
end;

procedure TAdminFrame.WebFrameCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  LoadConfiguracion;
  pcAdmin.ActivePage := tsUsuarios;
  LoadUsuarios;
end;

procedure TAdminFrame.InitializeComponents;
begin
  // Configurar grids
  gridUsuarios.Options := [goRowSelect, goMultiSelect];
  gridZonas.Options := [goRowSelect, goMultiSelect];
  gridClientes.Options := [goRowSelect, goMultiSelect];
  gridAuditoria.Options := [goRowSelect];
  
  // Configurar comboboxes
  cbFiltroRol.Items.Add('Todos');
  cbFiltroRol.Items.Add('Administrador');
  cbFiltroRol.Items.Add('Planificador');
  cbFiltroRol.Items.Add('Transportista');
  cbFiltroRol.ItemIndex := 0;
  
  cbFiltroEstado.Items.Add('Todos');
  cbFiltroEstado.Items.Add('Activo');
  cbFiltroEstado.Items.Add('Inactivo');
  cbFiltroEstado.Items.Add('Bloqueado');
  cbFiltroEstado.ItemIndex := 0;
  
  cbFiltroTabla.Items.Add('Todas');
  cbFiltroTabla.Items.Add('Usuarios');
  cbFiltroTabla.Items.Add('Servicios');
  cbFiltroTabla.Items.Add('Zonas');
  cbFiltroTabla.Items.Add('Clientes');
  cbFiltroTabla.ItemIndex := 0;
  
  // Configuración
  cbIdioma.Items.Add('Español');
  cbIdioma.Items.Add('Català');
  cbIdioma.Items.Add('English');
  cbIdioma.ItemIndex := 0;
  
  cbTema.Items.Add('Claro');
  cbTema.Items.Add('Oscuro');
  cbTema.ItemIndex := 0;
  
  cbFrecuenciaBackup.Items.Add('Diaria');
  cbFrecuenciaBackup.Items.Add('Semanal');
  cbFrecuenciaBackup.Items.Add('Mensual');
  cbFrecuenciaBackup.ItemIndex := 0;
  
  // Aplicar traducciones
  pcAdmin.Pages[0].Caption := TTranslationService.Translate('admin.users');
  pcAdmin.Pages[1].Caption := TTranslationService.Translate('admin.zones');
  pcAdmin.Pages[2].Caption := TTranslationService.Translate('admin.clients');
  pcAdmin.Pages[3].Caption := TTranslationService.Translate('admin.config');
  pcAdmin.Pages[4].Caption := TTranslationService.Translate('admin.audit');
  
  btnNuevoUsuario.Caption := TTranslationService.Translate('common.new');
  btnEditarUsuario.Caption := TTranslationService.Translate('common.edit');
  btnEliminarUsuario.Caption := TTranslationService.Translate('common.delete');
  
  btnNuevaZona.Caption := TTranslationService.Translate('common.new');
  btnEditarZona.Caption := TTranslationService.Translate('common.edit');
  btnEliminarZona.Caption := TTranslationService.Translate('common.delete');
  
  btnNuevoCliente.Caption := TTranslationService.Translate('common.new');
  btnEditarCliente.Caption := TTranslationService.Translate('common.edit');
  btnEliminarCliente.Caption := TTranslationService.Translate('common.delete');
  
  btnExportarAuditoria.Caption := TTranslationService.Translate('common.export');
  btnGuardarConfig.Caption := TTranslationService.Translate('common.save');
  btnRealizarBackup.Caption := TTranslationService.Translate('admin.backup.now');
end;

procedure TAdminFrame.pcAdminChange(Sender: TObject);
begin
  case pcAdmin.ActivePageIndex of
    0: LoadUsuarios;
    1: LoadZonas;
    2: LoadClientes;
    3: ; // Configuración ya cargada
    4: LoadAuditoria;
  end;
end;

procedure TAdminFrame.LoadUsuarios;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/usuarios';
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
          
          if not Assigned(FUsuarioDS) then
            FUsuarioDS := TDataSource.Create(nil);
          
          FUsuarioDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridUsuarios.DataSource := FUsuarioDS;
          
          // Configurar columnas
          gridUsuarios.Columns.Clear;
          
          with gridUsuarios.Columns.Add do
          begin
            FieldName := 'codigo';
            Title.Caption := TTranslationService.Translate('users.code');
            Width := 80;
          end;
          
          with gridUsuarios.Columns.Add do
          begin
            FieldName := 'nombre';
            Title.Caption := TTranslationService.Translate('users.name');
            Width := 150;
          end;
          
          with gridUsuarios.Columns.Add do
          begin
            FieldName := 'email';
            Title.Caption := TTranslationService.Translate('users.email');
            Width := 180;
          end;
          
          with gridUsuarios.Columns.Add do
          begin
            FieldName := 'rol_nombre';
            Title.Caption := TTranslationService.Translate('users.role');
            Width := 100;
          end;
          
          with gridUsuarios.Columns.Add do
          begin
            FieldName := 'estado';
            Title.Caption := TTranslationService.Translate('users.status');
            Width := 80;
          end;
          
          with gridUsuarios.Columns.Add do
          begin
            FieldName := 'fecha_creacion';
            Title.Caption := TTranslationService.Translate('common.created');
            Width := 120;
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando usuarios: ' + E.Message);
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

procedure TAdminFrame.LoadZonas;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/zonas';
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
          
          if not Assigned(FZonaDS) then
            FZonaDS := TDataSource.Create(nil);
          
          FZonaDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridZonas.DataSource := FZonaDS;
          
          // Configurar columnas
          gridZonas.Columns.Clear;
          
          with gridZonas.Columns.Add do
          begin
            FieldName := 'codigo';
            Title.Caption := TTranslationService.Translate('zones.code');
            Width := 80;
          end;
          
          with gridZonas.Columns.Add do
          begin
            FieldName := 'nombre';
            Title.Caption := TTranslationService.Translate('zones.name');
            Width := 150;
          end;
          
          with gridZonas.Columns.Add do
          begin
            FieldName := 'descripcion';
            Title.Caption := TTranslationService.Translate('common.description');
            Width := 200;
          end;
          
          with gridZonas.Columns.Add do
          begin
            FieldName := 'color';
            Title.Caption := TTranslationService.Translate('zones.color');
            Width := 80;
          end;
          
          with gridZonas.Columns.Add do
          begin
            FieldName := 'activo';
            Title.Caption := TTranslationService.Translate('common.active');
            Width := 60;
          end;
        end;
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

procedure TAdminFrame.LoadClientes;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/clientes';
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
          
          if not Assigned(FClienteDS) then
            FClienteDS := TDataSource.Create(nil);
          
          FClienteDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridClientes.DataSource := FClienteDS;
          
          // Configurar columnas
          gridClientes.Columns.Clear;
          
          with gridClientes.Columns.Add do
          begin
            FieldName := 'codigo';
            Title.Caption := TTranslationService.Translate('clients.code');
            Width := 80;
          end;
          
          with gridClientes.Columns.Add do
          begin
            FieldName := 'nombre';
            Title.Caption := TTranslationService.Translate('clients.name');
            Width := 150;
          end;
          
          with gridClientes.Columns.Add do
          begin
            FieldName := 'nif';
            Title.Caption := TTranslationService.Translate('clients.nif');
            Width := 100;
          end;
          
          with gridClientes.Columns.Add do
          begin
            FieldName := 'telefono';
            Title.Caption := TTranslationService.Translate('common.phone');
            Width := 100;
          end;
          
          with gridClientes.Columns.Add do
          begin
            FieldName := 'email';
            Title.Caption := TTranslationService.Translate('common.email');
            Width := 150;
          end;
          
          with gridClientes.Columns.Add do
          begin
            FieldName := 'activo';
            Title.Caption := TTranslationService.Translate('common.active');
            Width := 60;
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando clientes: ' + E.Message);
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

procedure TAdminFrame.LoadAuditoria;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/auditoria';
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
          
          if not Assigned(FAuditoriaDS) then
            FAuditoriaDS := TDataSource.Create(nil);
          
          FAuditoriaDS.DataSet := TJSONDataset.CreateFromJSON(LJSONArray);
          gridAuditoria.DataSource := FAuditoriaDS;
          
          // Configurar columnas
          gridAuditoria.Columns.Clear;
          
          with gridAuditoria.Columns.Add do
          begin
            FieldName := 'fecha';
            Title.Caption := TTranslationService.Translate('common.date');
            Width := 120;
          end;
          
          with gridAuditoria.Columns.Add do
          begin
            FieldName := 'usuario';
            Title.Caption := TTranslationService.Translate('common.user');
            Width := 120;
          end;
          
          with gridAuditoria.Columns.Add do
          begin
            FieldName := 'accion';
            Title.Caption := TTranslationService.Translate('audit.action');
            Width := 100;
          end;
          
          with gridAuditoria.Columns.Add do
          begin
            FieldName := 'tabla';
            Title.Caption := TTranslationService.Translate('audit.table');
            Width := 100;
          end;
          
          with gridAuditoria.Columns.Add do
          begin
            FieldName := 'registro_id';
            Title.Caption := TTranslationService.Translate('audit.record');
            Width := 80;
          end;
          
          with gridAuditoria.Columns.Add do
          begin
            FieldName := 'detalles';
            Title.Caption := TTranslationService.Translate('audit.details');
            Width := 300;
          end;
        end;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando auditoría: ' + E.Message);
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

procedure TAdminFrame.LoadConfiguracion;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/configuracion';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        
        // Cargar configuración en los controles
        edtNombreEmpresa.Text := LJSON.Get('nombre_empresa', '');
        cbIdioma.ItemIndex := LJSON.Get('idioma', 0);
        cbTema.ItemIndex := LJSON.Get('tema', 0);
        
        edtServidorSMTP.Text := LJSON.Get('smtp_server', '');
        edtPuertoSMTP.Text := LJSON.Get('smtp_port', '587');
        edtUsuarioSMTP.Text := LJSON.Get('smtp_user', '');
        edtPasswordSMTP.Text := LJSON.Get('smtp_password', '');
        cbSSL.Checked := LJSON.Get('smtp_ssl', False);
        
        edtIntentosLogin.Text := IntToStr(LJSON.Get('max_login_attempts', 3));
        edtTiempoBloqueo.Text := IntToStr(LJSON.Get('lockout_time', 30));
        edtLongitudMinima.Text := IntToStr(LJSON.Get('min_password_length', 8));
        cbComplejidad.Checked := LJSON.Get('password_complexity', True);
        
        cbFrecuenciaBackup.ItemIndex := LJSON.Get('backup_frequency', 0);
        edtRutaBackup.Text := LJSON.Get('backup_path', '');
        
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando configuración: ' + E.Message);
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

procedure TAdminFrame.btnNuevoUsuarioClick(Sender: TObject);
begin
  ShowUsuarioModal(False);
end;

procedure TAdminFrame.btnEditarUsuarioClick(Sender: TObject);
begin
  if gridUsuarios.RowCount > 0 then
    ShowUsuarioModal(True)
  else
    TNotificationService.ShowWarning('Seleccione un usuario para editar');
end;

procedure TAdminFrame.btnEliminarUsuarioClick(Sender: TObject);
var
  LClient: TWebHTTPRequest;
  LUserId: Integer;
begin
  if gridUsuarios.RowCount = 0 then
  begin
    TNotificationService.ShowWarning('Seleccione un usuario para eliminar');
    Exit;
  end;
  
  if not TNotificationService.Confirm('¿Está seguro de eliminar este usuario?') then
    Exit;
  
  LUserId := gridUsuarios.DataSource.DataSet.FieldByName('id').AsInteger;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/usuarios/' + IntToStr(LUserId);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    begin
      TNotificationService.ShowSuccess('Usuario eliminado correctamente');
      LoadUsuarios;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error eliminando usuario: ' + AError);
    end;
    
    LClient.DELETE;
  finally
    LClient.Free;
  end;
end;

procedure TAdminFrame.btnNuevaZonaClick(Sender: TObject);
begin
  ShowZonaModal(False);
end;

procedure TAdminFrame.btnEditarZonaClick(Sender: TObject);
begin
  if gridZonas.RowCount > 0 then
    ShowZonaModal(True)
  else
    TNotificationService.ShowWarning('Seleccione una zona para editar');
end;

procedure TAdminFrame.btnEliminarZonaClick(Sender: TObject);
var
  LClient: TWebHTTPRequest;
  LZonaId: Integer;
begin
  if gridZonas.RowCount = 0 then
  begin
    TNotificationService.ShowWarning('Seleccione una zona para eliminar');
    Exit;
  end;
  
  if not TNotificationService.Confirm('¿Está seguro de eliminar esta zona?') then
    Exit;
  
  LZonaId := gridZonas.DataSource.DataSet.FieldByName('id').AsInteger;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/zonas/' + IntToStr(LZonaId);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    begin
      TNotificationService.ShowSuccess('Zona eliminada correctamente');
      LoadZonas;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error eliminando zona: ' + AError);
    end;
    
    LClient.DELETE;
  finally
    LClient.Free;
  end;
end;

procedure TAdminFrame.btnNuevoClienteClick(Sender: TObject);
begin
  ShowClienteModal(False);
end;

procedure TAdminFrame.btnEditarClienteClick(Sender: TObject);
begin
  if gridClientes.RowCount > 0 then
    ShowClienteModal(True)
  else
    TNotificationService.ShowWarning('Seleccione un cliente para editar');
end;

procedure TAdminFrame.btnEliminarClienteClick(Sender: TObject);
var
  LClient: TWebHTTPRequest;
  LClienteId: Integer;
begin
  if gridClientes.RowCount = 0 then
  begin
    TNotificationService.ShowWarning('Seleccione un cliente para eliminar');
    Exit;
  end;
  
  if not TNotificationService.Confirm('¿Está seguro de eliminar este cliente?') then
    Exit;
  
  LClienteId := gridClientes.DataSource.DataSet.FieldByName('id').AsInteger;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/clientes/' + IntToStr(LClienteId);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    begin
      TNotificationService.ShowSuccess('Cliente eliminado correctamente');
      LoadClientes;
    end;
    
    LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
    begin
      TNotificationService.ShowError('Error eliminando cliente: ' + AError);
    end;
    
    LClient.DELETE;
  finally
    LClient.Free;
  end;
end;

procedure TAdminFrame.btnGuardarConfigClick(Sender: TObject);
begin
  GuardarConfiguracion;
end;

procedure TAdminFrame.btnExportarAuditoriaClick(Sender: TObject);
begin
  ExportarAuditoria;
end;

procedure TAdminFrame.edtBuscarUsuarioChange(Sender: TObject);
begin
  ApplyFilters;
end;

procedure TAdminFrame.cbFiltroRolChange(Sender: TObject);
begin
  ApplyFilters;
end;

procedure TAdminFrame.ShowUsuarioModal(IsEdit: Boolean);
var
  LModal: TfrmDialogUsuario;
begin
  LModal := TfrmDialogUsuario.CreateNew(Self);
  try
    if IsEdit and (gridUsuarios.RowCount > 0) then
      LModal.LoadUsuario(gridUsuarios.DataSource.DataSet.FieldByName('id').AsInteger)
    else
      LModal.InitializeNew;
    
    LModal.OnSaved := procedure
    begin
      LoadUsuarios;
    end;
    
    LModal.ShowModal;
  finally
    // El modal se libera automáticamente al cerrar
  end;
end;

procedure TAdminFrame.ShowZonaModal(IsEdit: Boolean);
var
  LModal: TfrmDialogZona;
begin
  LModal := TfrmDialogZona.CreateNew(Self);
  try
    if IsEdit and (gridZonas.RowCount > 0) then
      LModal.LoadZona(gridZonas.DataSource.DataSet.FieldByName('id').AsInteger)
    else
      LModal.InitializeNew;
    
    LModal.OnSaved := procedure
    begin
      LoadZonas;
    end;
    
    LModal.ShowModal;
  finally
    // El modal se libera automáticamente al cerrar
  end;
end;

procedure TAdminFrame.ShowClienteModal(IsEdit: Boolean);
var
  LModal: TfrmDialogCliente;
begin
  LModal := TfrmDialogCliente.CreateNew(Self);
  try
    if IsEdit and (gridClientes.RowCount > 0) then
      LModal.LoadCliente(gridClientes.DataSource.DataSet.FieldByName('id').AsInteger)
    else
      LModal.InitializeNew;
    
    LModal.OnSaved := procedure
    begin
      LoadClientes;
    end;
    
    LModal.ShowModal;
  finally
    // El modal se libera automáticamente al cerrar
  end;
end;

procedure TAdminFrame.ApplyFilters;
var
  LFilter: string;
begin
  // Aplicar filtros según la pestaña activa
  if pcAdmin.ActivePage = tsUsuarios then
  begin
    LFilter := '';
    
    if edtBuscarUsuario.Text <> '' then
      LFilter := '(nombre LIKE "%' + edtBuscarUsuario.Text + '%" OR email LIKE "%' + edtBuscarUsuario.Text + '%")';
    
    if cbFiltroRol.ItemIndex > 0 then
    begin
      if LFilter <> '' then
        LFilter := LFilter + ' AND ';
      LFilter := LFilter + 'rol = "' + cbFiltroRol.Items[cbFiltroRol.ItemIndex] + '"';
    end;
    
    if cbFiltroEstado.ItemIndex > 0 then
    begin
      if LFilter <> '' then
        LFilter := LFilter + ' AND ';
      LFilter := LFilter + 'estado = "' + cbFiltroEstado.Items[cbFiltroEstado.ItemIndex] + '"';
    end;
    
    if Assigned(FUsuarioDS) and Assigned(FUsuarioDS.DataSet) then
    begin
      if LFilter = '' then
        FUsuarioDS.DataSet.Filtered := False
      else
      begin
        FUsuarioDS.DataSet.Filter := LFilter;
        FUsuarioDS.DataSet.Filtered := True;
      end;
    end;
  end
  else if pcAdmin.ActivePage = tsZonas then
  begin
    if Assigned(FZonaDS) and Assigned(FZonaDS.DataSet) then
    begin
      if edtBuscarZona.Text = '' then
        FZonaDS.DataSet.Filtered := False
      else
      begin
        FZonaDS.DataSet.Filter := 'nombre LIKE "%' + edtBuscarZona.Text + '%" OR descripcion LIKE "%' + edtBuscarZona.Text + '%"';
        FZonaDS.DataSet.Filtered := True;
      end;
    end;
  end
  else if pcAdmin.ActivePage = tsClientes then
  begin
    if Assigned(FClienteDS) and Assigned(FClienteDS.DataSet) then
    begin
      if edtBuscarCliente.Text = '' then
        FClienteDS.DataSet.Filtered := False
      else
      begin
        FClienteDS.DataSet.Filter := 'nombre LIKE "%' + edtBuscarCliente.Text + '%" OR nif LIKE "%' + edtBuscarCliente.Text + '%"';
        FClienteDS.DataSet.Filtered := True;
      end;
    end;
  end
  else if pcAdmin.ActivePage = tsAuditoria then
  begin
    if Assigned(FAuditoriaDS) and Assigned(FAuditoriaDS.DataSet) then
    begin
      LFilter := '';
      
      if edtBuscarAuditoria.Text <> '' then
        LFilter := '(usuario LIKE "%' + edtBuscarAuditoria.Text + '%" OR detalles LIKE "%' + edtBuscarAuditoria.Text + '%")';
      
      if cbFiltroTabla.ItemIndex > 0 then
      begin
        if LFilter <> '' then
          LFilter := LFilter + ' AND ';
        LFilter := LFilter + 'tabla = "' + cbFiltroTabla.Items[cbFiltroTabla.ItemIndex] + '"';
      end;
      
      if LFilter = '' then
        FAuditoriaDS.DataSet.Filtered := False
      else
      begin
        FAuditoriaDS.DataSet.Filter := LFilter;
        FAuditoriaDS.DataSet.Filtered := True;
      end;
    end;
  end;
end;

procedure TAdminFrame.ExportarAuditoria;
var
  LClient: TWebHTTPRequest;
begin
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/auditoria/exportar';
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
      LFileName: string;
      LLink: TJSHTMLAnchorElement;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        LFileName := LJSON.Get('filename', '');
        
        // Crear enlace de descarga
        LLink := TJSHTMLAnchorElement(Document.CreateElement('a'));
        LLink.href := TAuthService.GetInstance.APIBaseURL + '/api/admin/auditoria/descargar/' + LFileName;
        LLink.download := LFileName;
        Document.Body.AppendChild(LLink);
        LLink.click();
        Document.Body.RemoveChild(LLink);
        
        TNotificationService.ShowSuccess('Archivo exportado correctamente');
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error exportando auditoría: ' + E.Message);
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

procedure TAdminFrame.GuardarConfiguracion;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
begin
  LJSON := TJSONObject.Create;
  try
    // Configuración general
    LJSON.Add('nombre_empresa', edtNombreEmpresa.Text);
    LJSON.Add('idioma', cbIdioma.ItemIndex);
    LJSON.Add('tema', cbTema.ItemIndex);
    
    // Configuración SMTP
    LJSON.Add('smtp_server', edtServidorSMTP.Text);
    LJSON.Add('smtp_port', StrToIntDef(edtPuertoSMTP.Text, 587));
    LJSON.Add('smtp_user', edtUsuarioSMTP.Text);
    LJSON.Add('smtp_password', edtPasswordSMTP.Text);
    LJSON.Add('smtp_ssl', cbSSL.Checked);
    
    // Configuración de seguridad
    LJSON.Add('max_login_attempts', StrToIntDef(edtIntentosLogin.Text, 3));
    LJSON.Add('lockout_time', StrToIntDef(edtTiempoBloqueo.Text, 30));
    LJSON.Add('min_password_length', StrToIntDef(edtLongitudMinima.Text, 8));
    LJSON.Add('password_complexity', cbComplejidad.Checked);
    
    // Configuración de backup
    LJSON.Add('backup_frequency', cbFrecuenciaBackup.ItemIndex);
    LJSON.Add('backup_path', edtRutaBackup.Text);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/configuracion';
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Configuración guardada correctamente');
        // Aplicar cambios de tema e idioma
        TMainForm(Owner).ApplyTheme(cbTema.ItemIndex);
        TTranslationService.ReloadTranslations(cbIdioma.ItemIndex);
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error guardando configuración: ' + AError);
      end;
      
      LClient.POST;
    finally
      LClient.Free;
    end;
  finally
    LJSON.Free;
  end;
end;

procedure TAdminFrame.RefreshData;
begin
  case pcAdmin.ActivePageIndex of
    0: LoadUsuarios;
    1: LoadZonas;
    2: LoadClientes;
    3: LoadConfiguracion;
    4: LoadAuditoria;
  end;
end;

end.