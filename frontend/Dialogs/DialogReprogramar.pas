unit DialogReprogramar;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.ComCtrls,
  WEBLib.JSON, WebLib.REST, TranslationService, AuthService, NotificationService;

type
  TfrmDialogReprogramar = class(TWebForm)
    pnlMain: TWebPanel;
    pnlHeader: TWebPanel;
    lblTitle: TWebLabel;
    pnlBody: TWebPanel;
    lblServicio: TWebLabel;
    edtServicio: TWebEdit;
    lblFechaActual: TWebLabel;
    edtFechaActual: TWebEdit;
    lblNuevaFecha: TWebLabel;
    dtNuevaFecha: TWebDateTimePicker;
    lblMotivo: TWebLabel;
    cbMotivo: TWebComboBox;
    lblComentarios: TWebLabel;
    memComentarios: TWebMemo;
    pnlFooter: TWebPanel;
    btnReprogramar: TWebButton;
    btnCancelar: TWebButton;
    procedure WebFormCreate(Sender: TObject);
    procedure btnReprogramarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
  private
    { Private declarations }
    FServicioId: Integer;
    procedure InitializeComponents;
    procedure LoadServicio(Id: Integer);
    procedure ReprogramarServicio;
    procedure ValidateForm;
    procedure LoadMotivos;
  public
    { Public declarations }
    OnSaved: TNotifyEvent;
  end;

implementation

{$R *.dfm}

procedure TfrmDialogReprogramar.WebFormCreate(Sender: TObject);
begin
  inherited;
  InitializeComponents;
  LoadMotivos;
  FServicioId := 0;
end;

procedure TfrmDialogReprogramar.InitializeComponents;
begin
  // Configurar formulario
  Width := 600;
  Height := 500;
  Position := poScreenCenter;
  ElementClassName := 'modal-form';
  
  // Etiquetas
  lblTitle.Caption := TTranslationService.Translate('planner.reschedule_service');
  lblServicio.Caption := TTranslationService.Translate('services.service');
  lblFechaActual.Caption := TTranslationService.Translate('services.current_date');
  lblNuevaFecha.Caption := TTranslationService.Translate('services.new_date') + ':*';
  lblMotivo.Caption := TTranslationService.Translate('common.reason') + ':*';
  lblComentarios.Caption := TTranslationService.Translate('common.comments');
  
  // Botones
  btnReprogramar.Caption := TTranslationService.Translate('planner.reschedule');
  btnCancelar.Caption := TTranslationService.Translate('common.cancel');
  
  // Configurar controles
  edtServicio.ReadOnly := True;
  edtFechaActual.ReadOnly := True;
  dtNuevaFecha.DateTime := Now;
  
  // Configurar memo
  memComentarios.ElementClassName := 'form-control';
  memComentarios.Height := 100;
end;

procedure TfrmDialogReprogramar.LoadMotivos;
begin
  cbMotivo.Items.Clear;
  cbMotivo.Items.Add('Cambio de horario solicitado por cliente');
  cbMotivo.Items.Add('Indisponibilidad del transportista');
  cbMotivo.Items.Add('Problema con el vehículo');
  cbMotivo.Items.Add('Condiciones climáticas adversas');
  cbMotivo.Items.Add('Incidente en ruta');
  cbMotivo.Items.Add('Otro');
  cbMotivo.ItemIndex := 0;
end;

procedure TfrmDialogReprogramar.LoadServicio(Id: Integer);
var
  LClient: TWebHTTPRequest;
begin
  FServicioId := Id;
  
  LClient := TWebHTTPRequest.Create(nil);
  try
    LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/' + IntToStr(Id);
    LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token;
    
    LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
    var
      LJSON: TJSONObject;
    begin
      try
        LJSON := TJSONObject(GetJSON(AResponse));
        
        edtServicio.Text := LJSON.Get('codigo', '') + ' - ' + LJSON.Get('cliente_nombre', '');
        edtFechaActual.Text := FormatDateTime('dd/mm/yyyy hh:nn', 
          StrToDateTime(LJSON.Get('fecha_hora', FormatDateTime('yyyy-mm-dd hh:nn:ss', Now))));
        
        // Configurar nueva fecha (mínimo 1 hora después de la actual)
        dtNuevaFecha.DateTime := Now + (1/24);
        
        LJSON.Free;
      except
        on E: Exception do
          TNotificationService.ShowError('Error cargando servicio: ' + E.Message);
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

procedure TfrmDialogReprogramar.ReprogramarServicio;
var
  LClient: TWebHTTPRequest;
  LJSON: TJSONObject;
begin
  LJSON := TJSONObject.Create;
  try
    LJSON.Add('servicio_id', FServicioId);
    LJSON.Add('nueva_fecha_hora', FormatDateTime('yyyy-mm-dd hh:nn:ss', dtNuevaFecha.DateTime));
    LJSON.Add('motivo', cbMotivo.Text);
    LJSON.Add('comentarios', memComentarios.Text);
    
    LClient := TWebHTTPRequest.Create(nil);
    try
      LClient.URL := TAuthService.GetInstance.APIBaseURL + '/api/servicios/reprogramar';
      LClient.Headers := 'Authorization: Bearer ' + TAuthService.GetInstance.Token + '; Content-Type: application/json';
      LClient.PostData := LJSON.AsJSON;
      
      LClient.OnResponse := procedure(AResponse: string; ARequest: TWebHTTPRequest)
      begin
        TNotificationService.ShowSuccess('Servicio reprogramado correctamente');
        if Assigned(OnSaved) then
          OnSaved(Self);
        Close;
      end;
      
      LClient.OnError := procedure(ARequest: TWebHTTPRequest; AError: string)
      begin
        TNotificationService.ShowError('Error reprogramando servicio: ' + AError);
      end;
      
      LClient.POST;
    finally
      LClient.Free;
    end;
  finally
    LJSON.Free;
  end;
end;

procedure TfrmDialogReprogramar.ValidateForm;
var
  LErrors: TStringList;
begin
  LErrors := TStringList.Create;
  try
    if dtNuevaFecha.DateTime <= Now then
      LErrors.Add('La nueva fecha debe ser futura');
      
    if cbMotivo.ItemIndex < 0 then
      LErrors.Add('Debe seleccionar un motivo');
      
    if Trim(memComentarios.Text) = '' then
      LErrors.Add('Debe agregar comentarios');
      
    if LErrors.Count > 0 then
      raise Exception.Create(LErrors.Text);
      
  finally
    LErrors.Free;
  end;
end;

procedure TfrmDialogReprogramar.btnReprogramarClick(Sender: TObject);
begin
  try
    ValidateForm;
    ReprogramarServicio;
  except
    on E: Exception do
      TNotificationService.ShowError(E.Message);
  end;
end;

procedure TfrmDialogReprogramar.btnCancelarClick(Sender: TObject);
begin
  Close;
end;

end.