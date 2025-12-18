unit DialogUsuario;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.JSON, WebLib.REST, TranslationService, AuthService, NotificationService;

type
  TfrmDialogUsuario = class(TWebForm)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    pnlBody: TWebPanel;
    pcUsuario: TWebPageControl;
    tsGeneral: TWebTabSheet;
    tsPermisos: TWebTabSheet;
    pnlFooter: TWebPanel;
    btnGuardar: TWebButton;
    btnCancelar: TWebButton;
    pnlGeneral: TWebPanel;
    lblCodigo: TWebLabel;
    edtCodigo: TWebEdit;
    lblNombre: TWebLabel;
    edtNombre: TWebEdit;
    lblApellidos: TWebLabel;
    edtApellidos: TWebEdit;
    lblEmail: TWebLabel;
    edtEmail: TWebEdit;
    lblTelefono: TWebLabel;
    edtTelefono: TWebEdit;
    lblRol: TWebLabel;
    cbRol: TWebComboBox;
    lblEstado: TWebLabel;
    cbEstado: TWebComboBox;
    lblZona: TWebLabel;
    cbZona: TWebComboBox;
    pnlPermisos: TWebPanel;
    chkServicios: TWebCheckBox;
    chkClientes: TWebCheckBox;
    chkZonas: TWebCheckBox;
    chkReportes: TWebCheckBox;
    chkConfiguracion: TWebCheckBox;
    chkAdministracion: TWebCheckBox;
    lblContrasena: TWebLabel;
    edtContrasena: TWebEdit;
    lblConfirmarContrasena: TWebLabel;
    edtConfirmarContrasena: TWebEdit;
    chkCambiarContrasena: TWebCheckBox;
    procedure WebFormCreate(Sender: TObject);
    procedure btnGuardarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure cbRolChange(Sender: TObject);
  private
    { Private declarations }
    FUsuarioId: Integer;
    FIsEdit: Boolean;
    procedure InitializeComponents;
    procedure LoadUsuario(Id: Integer);
    procedure LoadZonas;
    procedure LoadRoles;
    procedure SaveUsuario;
    procedure ValidateForm;
    procedure InitializeNew;
  public
    { Public declarations }
    OnSaved: TNotifyEvent;
  end;

implementation

{$R *.dfm}

procedure TfrmDialogUsuario.WebFormCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  LoadRoles;
  LoadZonas;
  FUsuarioId := 0;
  FIsEdit := False;
end;

procedure TfrmDialogUsuario.InitializeComponents;
begin
  // Configurar formulario
  Width := 800;
  Height := 600;
  Position := poScreenCenter;
  ElementClassName := 'modal-form';
  
  // Configurar pestañas
  pcUsuario.Pages[0].Caption := TTranslationService.Translate('users.general');
  pcUsuario.Pages[1].Caption := TTranslationService.Translate('users.permissions');
  
  // Etiquetas
  lblTitle.Caption := TTranslationService.Translate('users.new_user');
  lblCodigo.Caption := TTranslationService.Translate('users.code') + ':*';
  lblNombre.Caption := TTranslationService.Translate('users.name') + ':*';
  lblApellidos.Caption := TTranslationService.Translate('users.lastname') + ':*';
  lblEmail.Caption := TTranslationService.Translate('users.email') + ':*';
  lblTelefono.Caption := TTranslationService.Translate('common.phone');
  lblRol.Caption := TTranslationService.Translate('users.role') + ':*';
  lblEstado.Caption := TTranslationService.Translate('users.status') + ':*';
  lblZona.Caption := TTranslationService.Translate('users.zone');
  lblContrasena.Caption := TTranslationService.Translate('users.password') + ':*';
  lblConfirmarContrasena.Caption := TTranslationService.Translate('users.confirm_password') + ':*';
  
  // Botones
  btnGuardar.Caption := TTranslationService.Translate('common.save');
  btnCancelar.Caption := TTranslationService.Translate('common.cancel');
  
  // Checkboxes de permisos
  chkServicios.Caption := TTranslationService.Translate('permissions.services');
  chkClientes.Caption := TTranslationService.Translate('permissions.clients');
  chkZonas.Caption := TTranslationService.Translate('permissions.zones');
  chkReportes.Caption := TTranslationService.Translate('permissions.reports');
  chkConfiguracion.Caption := TTranslationService.Translate('permissions.settings');
  chkAdministracion.Caption := TTranslationService.Translate('permissions.admin');
  chkCambiarContrasena.Caption := TTranslationService.Translate('users.force_password_change');
  
  // Configurar combo de estados
  cbEstado.Items.Clear;
  cbEstado.Items.Add('Activo');
  cbEstado.Items.Add('Inactivo');
  cbEstado.Items.Add('Bloqueado');
  cbEstado.ItemIndex := 0;
  
  // Configurar campos de contraseña
  edtContrasena.EditType := wePassword;
  edtConfirmarContrasena.EditType := wePassword;
end;

procedure TfrmDialogUsuario.LoadRoles;
begin
  cbRol.Items.Clear;
  cbRol.Items.Add('Administrador');
  cbRol.Items.Add('Planificador');
  cbRol.Items.Add('Transportista');
  cbRol.Items.Add('Supervisor');
  cbRol.ItemIndex := -1;
end;

procedure TfrmDialogUsuario.LoadZonas;
var
  LClient: TWebHTTPRequest;
begin
  cbZona.Items.Clear;
  cbZona.Items.Add('');
  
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
        LJSONData := GetJSON(AResponse);
        if LJSONData is TJSONArray then
        begin
          LJSONArray := TJSONArray(LJSONData);
          
          for I := 0 to LJSONArray.Count - 1 do
          begin
            cbZona.Items.Add(TJSONObject(LJSONArray.Items[I]).Get('nombre', ''));
          end;
          
          LJSONArray.Free;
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

procedure TfrmDialogUsuario.LoadUsuario(Id: Integer);
var
  LClient: TWebHTTPRequest;
begin
  FUsuarioId := Id;
  FIsEdit := True;
  lblTitle.Caption := TTranslationService.Translate('users.edit_user');
  
  // Ocultar campos de contraseña en edición
  lblContrasena.Visible := False;
  edtContrasena.Visible := False;
  lblConfirmarContrasena.Visible := False;
  edtConfirmarContrasena.Visible := False;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/usuarios/' + IntToStr(Id);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        
        edtCodigo.Text := LJSON.Get('codigo', '');
        edtNombre.Text := LJSON.Get('nombre', '');
        edtApellidos.Text := LJSON.Get('apellidos', '');
        edtEmail.Text := LJSON.Get('email', '');
        edtTelefono.Text := LJSON.Get('telefono', '');
        
        // Rol
        case LJSON.Get('rol', '') of
          'administrador': cbRol.ItemIndex := 0;
          'planificador': cbRol.ItemIndex := 1;
          'transportista': cbRol.ItemIndex := 2;
          'supervisor': cbRol.ItemIndex := 3;
        else
          cbRol.ItemIndex := -1;
        end;
        
        // Estado
        case LJSON.Get('estado', '') of
          'activo': cbEstado.ItemIndex := 0;
          'inactivo': cbEstado.ItemIndex := 1;
          'bloqueado': cbEstado.ItemIndex := 2;
        else
          cbEstado.ItemIndex := 0;
        end;
        
        // Zona
        cbZona.Text := LJSON.Get('zona_nombre', '');
        
        // Permisos
        chkServicios.Checked := LJSON.Get('permiso_servicios', False);
        chkClientes.Checked := LJSON.Get('permiso_clientes', False);
        chkZonas.Checked := LJSON.Get('permiso_zonas', False);
        chkReportes.Checked := LJSON.Get('permiso_reportes', False);
        chkConfiguracion.Checked := LJSON.Get('permiso_configuracion', False);
        chkAdministracion.Checked := LJSON.Get('permiso_administracion', False);
        
        chkCambiarContrasena.Checked := LJSON.Get('forzar_cambio_contrasena', False);
        
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando usuario: ' + E.Message);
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

procedure TfrmDialogUsuario.SaveUsuario;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
  LURL: string;
  LMethod: string;
begin
  LJSON := TJSONObject.Create;
  try
    // Datos básicos
    LJSON.Add('codigo', edtCodigo.Text);
    LJSON.Add('nombre', edtNombre.Text);
    LJSON.Add('apellidos', edtApellidos.Text);
    LJSON.Add('email', edtEmail.Text);
    LJSON.Add('telefono', edtTelefono.Text);
    
    // Rol
    case cbRol.ItemIndex of
      0: LJSON.Add('rol', 'administrador');
      1: LJSON.Add('rol', 'planificador');
      2: LJSON.Add('rol', 'transportista');
      3: LJSON.Add('rol', 'supervisor');
    end;
    
    // Estado
    case cbEstado.ItemIndex of
      0: LJSON.Add('estado', 'activo');
      1: LJSON.Add('estado', 'inactivo');
      2: LJSON.Add('estado', 'bloqueado');
    end;
    
    // Zona
    if cbZona.ItemIndex > 0 then
      LJSON.Add('zona_nombre', cbZona.Text);
    
    // Contraseña (solo en nuevo o si se especifica)
    if not FIsEdit or (edtContrasena.Text <> '') then
    begin
      if edtContrasena.Text = edtConfirmarContrasena.Text then
        LJSON.Add('contrasena', edtContrasena.Text)
      else
      begin
        TNotificationService.ShowError('Las contraseñas no coinciden');
        Exit;
      end;
    end;
    
    // Permisos
    LJSON.Add('permiso_servicios', chkServicios.Checked);
    LJSON.Add('permiso_clientes', chkClientes.Checked);
    LJSON.Add('permiso_zonas', chkZonas.Checked);
    LJSON.Add('permiso_reportes', chkReportes.Checked);
    LJSON.Add('permiso_configuracion', chkConfiguracion.Checked);
    LJSON.Add('permiso_administracion', chkAdministracion.Checked);
    
    LJSON.Add('forzar_cambio_contrasena', chkCambiarContrasena.Checked);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      if FIsEdit then
      begin
        LURL := TAuthService.GetInstance.APIBaseURL + '/api/admin/usuarios/' + IntToStr(FUsuarioId);
        LMethod := 'PUT';
      end
      else
      begin
        LURL := TAuthService.GetInstance.APIBaseURL + '/api/admin/usuarios';
        LMethod := 'POST';
      end;
      
      LClient.URL := LURL;
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Usuario guardado correctamente');
        if Assigned(OnSaved) then
          OnSaved(Self);
        Close;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error guardando usuario: ' + AError);
      end;
      
      if LMethod = 'PUT' then
        LClient.PUT
      else
        LClient.POST;
        
    finally
      LClient.Free;
    end;
  finally
    LJSON.Free;
  end;
end;

procedure TfrmDialogUsuario.ValidateForm;
var
  LErrors: TStringList;
begin
  LErrors := TStringList.Create;
  try
    if Trim(edtCodigo.Text) = '' then
      LErrors.Add('El código es obligatorio');
      
    if Trim(edtNombre.Text) = '' then
      LErrors.Add('El nombre es obligatorio');
      
    if Trim(edtApellidos.Text) = '' then
      LErrors.Add('Los apellidos son obligatorios');
      
    if Trim(edtEmail.Text) = '' then
      LErrors.Add('El email es obligatorio');
      
    if cbRol.ItemIndex = -1 then
      LErrors.Add('Debe seleccionar un rol');
      
    if not FIsEdit or (edtContrasena.Text <> '') then
    begin
      if Trim(edtContrasena.Text) = '' then
        LErrors.Add('La contraseña es obligatoria');
        
      if edtContrasena.Text <> edtConfirmarContrasena.Text then
        LErrors.Add('Las contraseñas no coinciden');
    end;
    
    if LErrors.Count > 0 then
      raise Exception.Create(LErrors.Text);
      
  finally
    LErrors.Free;
  end;
end;

procedure TfrmDialogUsuario.InitializeNew;
begin
  FUsuarioId := 0;
  FIsEdit := False;
  lblTitle.Caption := TTranslationService.Translate('users.new_user');
  
  // Mostrar campos de contraseña
  lblContrasena.Visible := True;
  edtContrasena.Visible := True;
  lblConfirmarContrasena.Visible := True;
  edtConfirmarContrasena.Visible := True;
  
  // Limpiar formulario
  edtCodigo.Text := '';
  edtNombre.Text := '';
  edtApellidos.Text := '';
  edtEmail.Text := '';
  edtTelefono.Text := '';
  cbRol.ItemIndex := -1;
  cbEstado.ItemIndex := 0;
  cbZona.ItemIndex := 0;
  edtContrasena.Text := '';
  edtConfirmarContrasena.Text := '';
  
  // Permisos por defecto
  chkServicios.Checked := False;
  chkClientes.Checked := False;
  chkZonas.Checked := False;
  chkReportes.Checked := False;
  chkConfiguracion.Checked := False;
  chkAdministracion.Checked := False;
  chkCambiarContrasena.Checked := False;
end;

procedure TfrmDialogUsuario.btnGuardarClick(Sender: TObject);
begin
  try
    ValidateForm;
    SaveUsuario;
  except
    on E: Exception do
      TNotificationService.ShowError(E.Message);
  end;
end;

procedure TfrmDialogUsuario.btnCancelarClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmDialogUsuario.cbRolChange(Sender: TObject);
begin
  // Ajustar permisos según el rol seleccionado
  case cbRol.ItemIndex of
    0: // Administrador
      begin
        chkServicios.Checked := True;
        chkClientes.Checked := True;
        chkZonas.Checked := True;
        chkReportes.Checked := True;
        chkConfiguracion.Checked := True;
        chkAdministracion.Checked := True;
      end;
    1: // Planificador
      begin
        chkServicios.Checked := True;
        chkClientes.Checked := True;
        chkZonas.Checked := True;
        chkReportes.Checked := True;
        chkConfiguracion.Checked := False;
        chkAdministracion.Checked := False;
      end;
    2: // Transportista
      begin
        chkServicios.Checked := True;
        chkClientes.Checked := False;
        chkZonas.Checked := False;
        chkReportes.Checked := False;
        chkConfiguracion.Checked := False;
        chkAdministracion.Checked := False;
      end;
    3: // Supervisor
      begin
        chkServicios.Checked := True;
        chkClientes.Checked := True;
        chkZonas.Checked := False;
        chkReportes.Checked := True;
        chkConfiguracion.Checked := False;
        chkAdministracion.Checked := False;
      end;
  end;
end;

end.