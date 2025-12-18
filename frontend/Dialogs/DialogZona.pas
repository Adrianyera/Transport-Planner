unit DialogZona;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.JSON, WebLib.REST, TranslationService, AuthService, NotificationService;

type
  TfrmDialogZona = class(TWebForm)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    pnlBody: TWebPanel;
    lblCodigo: TWebLabel;
    edtCodigo: TWebEdit;
    lblNombre: TWebLabel;
    edtNombre: TWebEdit;
    lblDescripcion: TWebLabel;
    edtDescripcion: TWebEdit;
    lblColor: TWebLabel;
    pnlColor: TWebPanel;
    cpColor: TWebColorPicker;
    lblActivo: TWebLabel;
    cbActivo: TWebCheckBox;
    pnlFooter: TWebPanel;
    btnGuardar: TWebButton;
    btnCancelar: TWebButton;
    lblPostalCodes: TWebLabel;
    memPostalCodes: TWebMemo;
    procedure WebFormCreate(Sender: TObject);
    procedure btnGuardarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure cpColorChange(Sender: TObject);
  private
    { Private declarations }
    FZonaId: Integer;
    FIsEdit: Boolean;
    procedure InitializeComponents;
    procedure LoadZona(Id: Integer);
    procedure SaveZona;
    procedure ValidateForm;
    procedure InitializeNew;
  public
    { Public declarations }
    OnSaved: TNotifyEvent;
  end;

implementation

{$R *.dfm}

procedure TfrmDialogZona.WebFormCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  FZonaId := 0;
  FIsEdit := False;
end;

procedure TfrmDialogZona.InitializeComponents;
begin
  // Configurar formulario
  Width := 600;
  Height := 500;
  Position := poScreenCenter;
  ElementClassName := 'modal-form';
  
  // Etiquetas
  lblTitle.Caption := TTranslationService.Translate('zones.new_zone');
  lblCodigo.Caption := TTranslationService.Translate('zones.code') + ':*';
  lblNombre.Caption := TTranslationService.Translate('zones.name') + ':*';
  lblDescripcion.Caption := TTranslationService.Translate('common.description');
  lblColor.Caption := TTranslationService.Translate('zones.color');
  lblActivo.Caption := TTranslationService.Translate('common.active');
  lblPostalCodes.Caption := TTranslationService.Translate('zones.postal_codes');
  
  // Botones
  btnGuardar.Caption := TTranslationService.Translate('common.save');
  btnCancelar.Caption := TTranslationService.Translate('common.cancel');
  
  // Configurar controles
  cbActivo.Checked := True;
  cpColor.Color := clBlue;
  pnlColor.Color := clBlue;
  
  // Placeholder para códigos postales
  memPostalCodes.Text := 'Ejemplo: 28001,28002,28003';
  memPostalCodes.ElementClassName := 'form-control';
end;

procedure TfrmDialogZona.LoadZona(Id: Integer);
var
  LClient: TWebHTTPRequest;
begin
  FZonaId := Id;
  FIsEdit := True;
  lblTitle.Caption := TTranslationService.Translate('zones.edit_zone');
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/admin/zonas/' + IntToStr(Id);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        
        edtCodigo.Text := LJSON.Get('codigo', '');
        edtNombre.Text := LJSON.Get('nombre', '');
        edtDescripcion.Text := LJSON.Get('descripcion', '');
        cpColor.Color := StringToColor(LJSON.Get('color', 'clBlue'));
        pnlColor.Color := cpColor.Color;
        cbActivo.Checked := LJSON.Get('activo', True);
        memPostalCodes.Text := LJSON.Get('codigos_postales', '');
        
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando zona: ' + E.Message);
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

procedure TfrmDialogZona.SaveZona;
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
    LJSON.Add('descripcion', edtDescripcion.Text);
    LJSON.Add('color', ColorToString(cpColor.Color));
    LJSON.Add('activo', cbActivo.Checked);
    LJSON.Add('codigos_postales', memPostalCodes.Text);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      if FIsEdit then
      begin
        LURL := TAuthService.GetInstance.APIBaseURL + '/api/admin/zonas/' + IntToStr(FZonaId);
        LMethod := 'PUT';
      end
      else
      begin
        LURL := TAuthService.GetInstance.APIBaseURL + '/api/admin/zonas';
        LMethod := 'POST';
      end;
      
      LClient.URL := LURL;
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Zona guardada correctamente');
        if Assigned(OnSaved) then
          OnSaved(Self);
        Close;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error guardando zona: ' + AError);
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

procedure TfrmDialogZona.ValidateForm;
var
  LErrors: TStringList;
begin
  LErrors := TStringList.Create;
  try
    if Trim(edtCodigo.Text) = '' then
      LErrors.Add('El código es obligatorio');
      
    if Trim(edtNombre.Text) = '' then
      LErrors.Add('El nombre es obligatorio');
      
    if LErrors.Count > 0 then
      raise Exception.Create(LErrors.Text);
      
  finally
    LErrors.Free;
  end;
end;

procedure TfrmDialogZona.InitializeNew;
begin
  FZonaId := 0;
  FIsEdit := False;
  lblTitle.Caption := TTranslationService.Translate('zones.new_zone');
  
  // Limpiar formulario
  edtCodigo.Text := '';
  edtNombre.Text := '';
  edtDescripcion.Text := '';
  cpColor.Color := clBlue;
  pnlColor.Color := clBlue;
  cbActivo.Checked := True;
  memPostalCodes.Text := '';
end;

procedure TfrmDialogZona.btnGuardarClick(Sender: TObject);
begin
  try
    ValidateForm;
    SaveZona;
  except
    on E: Exception do
      TNotificationService.ShowError(E.Message);
  end;
end;

procedure TfrmDialogZona.btnCancelarClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmDialogZona.cpColorChange(Sender: TObject);
begin
  pnlColor.Color := cpColor.Color;
end;

end.