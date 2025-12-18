unit DialogCliente;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.JSON, WebLib.REST, TranslationService, AuthService, NotificationService;

type
  TfrmDialogCliente = class(TWebForm)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    pnlBody: TWebPanel;
    pcCliente: TWebPageControl;
    tsGeneral: TWebTabSheet;
    tsContacto: TWebTabSheet;
    tsFacturacion: TWebTabSheet;
    pnlFooter: TWebPanel;
    btnGuardar: TWebButton;
    btnCancelar: TWebButton;
    lblCodigo: TWebLabel;
    edtCodigo: TWebEdit;
    lblNombre: TWebLabel;
    edtNombre: TWebEdit;
    lblNIF: TWebLabel;
    edtNIF: TWebEdit;
    lblTelefono: TWebLabel;
    edtTelefono: TWebEdit;
    lblEmail: TWebLabel;
    edtEmail: TWebEdit;
    lblDireccion: TWebLabel;
    edtDireccion: TWebEdit;
    lblCiudad: TWebLabel;
    edtCiudad: TWebEdit;
    lblCodigoPostal: TWebLabel;
    edtCodigoPostal: TWebEdit;
    lblPais: TWebLabel;
    edtPais: TWebEdit;
    lblContacto: TWebLabel;
    edtContacto: TWebEdit;
    lblActivo: TWebLabel;
    cbActivo: TWebCheckBox;
    lblDireccionFacturacion: TWebLabel;
    edtDireccionFacturacion: TWebEdit;
    lblFormaPago: TWebLabel;
    cbFormaPago: TWebComboBox;
    lblDiasPago: TWebLabel;
    edtDiasPago: TWebEdit;
    lblDescuento: TWebLabel;
    edtDescuento: TWebEdit;
    lblObservaciones: TWebLabel;
    memObservaciones: TWebMemo;
    procedure WebFormCreate(Sender: TObject);
    procedure btnGuardarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    { Private declarations }
    FClienteId: Integer;
    FIsEdit: Boolean;
    procedure InitializeComponents;
    procedure LoadCliente(Id: Integer);
    procedure SaveCliente;
    procedure ValidateForm;
    procedure InitializeNew;
    procedure LoadFormasPago;
  public
    { Public declarations }
    OnSaved: TNotifyEvent;
  end;

implementation

{$R *.dfm}

procedure TfrmDialogCliente.WebFormCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  LoadFormasPago;
  FClienteId := 0;
  FIsEdit := False;
end;

procedure TfrmDialogCliente.InitializeComponents;
begin
  // Configurar formulario
  Width := 800;
  Height := 700;
  Position := poScreenCenter;
  ElementClassName := 'modal-form';
  
  // Configurar pestañas
  pcCliente.Pages[0].Caption := TTranslationService.Translate('clients.general');
  pcCliente.Pages[1].Caption := TTranslationService.Translate('common.contact');
  pcCliente.Pages[2].Caption := TTranslationService.Translate('clients.billing');
  
  // Etiquetas
  lblTitle.Caption := TTranslationService.Translate('clients.new_client');
  lblCodigo.Caption := TTranslationService.Translate('clients.code') + ':*';
  lblNombre.Caption := TTranslationService.Translate('clients.name') + ':*';
  lblNIF.Caption := TTranslationService.Translate('clients.nif') + ':*';
  lblTelefono.Caption := TTranslationService.Translate('common.phone');
  lblEmail.Caption := TTranslationService.Translate('common.email');
  lblDireccion.Caption := TTranslationService.Translate('common.address');
  lblCiudad.Caption := TTranslationService.Translate('common.city');
  lblCodigoPostal.Caption := TTranslationService.Translate('common.postal_code');
  lblPais.Caption := TTranslationService.Translate('common.country');
  lblContacto.Caption := TTranslationService.Translate('common.contact');
  lblActivo.Caption := TTranslationService.Translate('common.active');
  lblDireccionFacturacion.Caption := TTranslationService.Translate('clients.billing_address');
  lblFormaPago.Caption := TTranslationService.Translate('clients.payment_method');
  lblDiasPago.Caption := TTranslationService.Translate('clients.payment_days');
  lblDescuento.Caption := TTranslationService.Translate('clients.discount');
  lblObservaciones.Caption := TTranslationService.Translate('common.notes');
  
  // Botones
  btnGuardar.Caption := TTranslationService.Translate('common.save');
  btnCancelar.Caption := TTranslationService.Translate('common.cancel');
  
  // Configurar controles
  cbActivo.Checked := True;
  edtPais.Text := 'España';
  
  // Configurar memo
  memObservaciones.ElementClassName := 'form-control';
  memObservaciones.Height := 100;
end;

procedure TfrmDialogCliente.LoadFormasPago;
begin
  cbFormaPago.Items.Clear;
  cbFormaPago.Items.Add('Contado');
  cbFormaPago.Items.Add('Transferencia bancaria');
  cbFormaPago.Items.Add('Tarjeta de crédito');
  cbFormaPago.Items.Add('Domiciliación bancaria');
  cbFormaPago.Items.Add('Cheque');
  cbFormaPago.Items.Add('Otro');
  cbFormaPago.ItemIndex := 0;
end;

procedure TfrmDialogCliente.LoadCliente(Id: Integer);
var
  LClient: TWebHTTPRequest;
begin
  FClienteId := Id;
  FIsEdit := True;
  lblTitle.Caption := TTranslationService.Translate('clients.edit_client');
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/clientes/' + IntToStr(Id);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        
        edtCodigo.Text := LJSON.Get('codigo', '');
        edtNombre.Text := LJSON.Get('nombre', '');
        edtNIF.Text := LJSON.Get('nif', '');
        edtTelefono.Text := LJSON.Get('telefono', '');
        edtEmail.Text := LJSON.Get('email', '');
        edtDireccion.Text := LJSON.Get('direccion', '');
        edtCiudad.Text := LJSON.Get('ciudad', '');
        edtCodigoPostal.Text := LJSON.Get('codigo_postal', '');
        edtPais.Text := LJSON.Get('pais', 'España');
        edtContacto.Text := LJSON.Get('contacto', '');
        cbActivo.Checked := LJSON.Get('activo', True);
        
        // Pestaña de facturación
        edtDireccionFacturacion.Text := LJSON.Get('direccion_facturacion', '');
        cbFormaPago.Text := LJSON.Get('forma_pago', 'Contado');
        edtDiasPago.Text := IntToStr(LJSON.Get('dias_pago', 30));
        edtDescuento.Text := FloatToStr(LJSON.Get('descuento', 0));
        memObservaciones.Text := LJSON.Get('observaciones', '');
        
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando cliente: ' + E.Message);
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

procedure TfrmDialogCliente.SaveCliente;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
  LURL: string;
  LMethod: string;
begin
  LJSON := TJSONObject.Create;
  try
    // Datos generales
    LJSON.Add('codigo', edtCodigo.Text);
    LJSON.Add('nombre', edtNombre.Text);
    LJSON.Add('nif', edtNIF.Text);
    LJSON.Add('telefono', edtTelefono.Text);
    LJSON.Add('email', edtEmail.Text);
    LJSON.Add('direccion', edtDireccion.Text);
    LJSON.Add('ciudad', edtCiudad.Text);
    LJSON.Add('codigo_postal', edtCodigoPostal.Text);
    LJSON.Add('pais', edtPais.Text);
    LJSON.Add('contacto', edtContacto.Text);
    LJSON.Add('activo', cbActivo.Checked);
    
    // Datos de facturación
    LJSON.Add('direccion_facturacion', edtDireccionFacturacion.Text);
    LJSON.Add('forma_pago', cbFormaPago.Text);
    LJSON.Add('dias_pago', StrToIntDef(edtDiasPago.Text, 30));
    LJSON.Add('descuento', StrToFloatDef(edtDescuento.Text, 0));
    LJSON.Add('observaciones', memObservaciones.Text);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      if FIsEdit then
      begin
        LURL := TAuthService.GetInstance.APIBaseURL + '/api/admin/clientes/' + IntToStr(FClienteId);
        LMethod := 'PUT';
      end
      else
      begin
        LURL := TAuthService.GetInstance.APIBaseURL + '/api/admin/clientes';
        LMethod := 'POST';
      end;
      
      LClient.URL := LURL;
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Cliente guardado correctamente');
        if Assigned(OnSaved) then
          OnSaved(Self);
        Close;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error guardando cliente: ' + AError);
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

procedure TfrmDialogCliente.ValidateForm;
var
  LErrors: TStringList;
begin
  LErrors := TStringList.Create;
  try
    if Trim(edtCodigo.Text) = '' then
      LErrors.Add('El código es obligatorio');
      
    if Trim(edtNombre.Text) = '' then
      LErrors.Add('El nombre es obligatorio');
      
    if Trim(edtNIF.Text) = '' then
      LErrors.Add('El NIF es obligatorio');
      
    if Trim(edtEmail.Text) <> '' then
    begin
      if not TransportPlanner.validateEmail(edtEmail.Text) then
        LErrors.Add('El email no es válido');
    end;
    
    if Trim(edtTelefono.Text) <> '' then
    begin
      if not TransportPlanner.validatePhone(edtTelefono.Text) then
        LErrors.Add('El teléfono no es válido');
    end;
    
    if LErrors.Count > 0 then
      raise Exception.Create(LErrors.Text);
      
  finally
    LErrors.Free;
  end;
end;

procedure TfrmDialogCliente.InitializeNew;
begin
  FClienteId := 0;
  FIsEdit := False;
  lblTitle.Caption := TTranslationService.Translate('clients.new_client');
  
  // Limpiar formulario
  edtCodigo.Text := '';
  edtNombre.Text := '';
  edtNIF.Text := '';
  edtTelefono.Text := '';
  edtEmail.Text := '';
  edtDireccion.Text := '';
  edtCiudad.Text := '';
  edtCodigoPostal.Text := '';
  edtPais.Text := 'España';
  edtContacto.Text := '';
  cbActivo.Checked := True;
  
  // Facturación
  edtDireccionFacturacion.Text := '';
  cbFormaPago.ItemIndex := 0;
  edtDiasPago.Text := '30';
  edtDescuento.Text := '0';
  memObservaciones.Text := '';
end;

procedure TfrmDialogCliente.btnGuardarClick(Sender: TObject);
begin
  try
    ValidateForm;
    SaveCliente;
  except
    on E: Exception do
      TNotificationService.ShowError(E.Message);
  end;
end;

procedure TfrmDialogCliente.btnCancelarClick(Sender: TObject);
begin
  Close;
end;

end.