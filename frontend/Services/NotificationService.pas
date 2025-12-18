unit NotificationService;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.ExtCtrls, WEBLib.Timer;

type
  TNotificationType = (ntInfo, ntSuccess, ntWarning, ntError);
  
  TNotificationService = class
  private
    class var FInstance: TNotificationService;
    FContainer: TWebPanel;
    FNotifications: TList;
    FTimer: TWebTimer;
    procedure InitializeContainer;
    procedure CreateNotification(const Message: string; NotificationType: TNotificationType; Duration: Integer);
    procedure RemoveNotification(Notification: TControl);
    procedure OnTimerTick(Sender: TObject);
  public
    constructor Create;
    destructor Destroy; override;
    class function GetInstance: TNotificationService;
    class procedure ReleaseInstance;
    
    procedure ShowInfo(const Message: string; Duration: Integer = 3000);
    procedure ShowSuccess(const Message: string; Duration: Integer = 3000);
    procedure ShowWarning(const Message: string; Duration: Integer = 3000);
    procedure ShowError(const Message: string; Duration: Integer = 3000);
    function Confirm(const Message: string): Boolean;
    procedure ShowToast(const Message: string; NotificationType: TNotificationType = ntInfo; Duration: Integer = 3000);
    procedure ClearAll;
  end;

implementation

constructor TNotificationService.Create;
begin
  inherited Create;
  FNotifications := TList.Create;
  FTimer := TWebTimer.Create(nil);
  FTimer.Interval := 100;
  FTimer.OnTimer := OnTimerTick;
  InitializeContainer;
end;

destructor TNotificationService.Destroy;
begin
  ClearAll;
  FNotifications.Free;
  FTimer.Free;
  FContainer.Free;
  inherited Destroy;
end;

class function TNotificationService.GetInstance: TNotificationService;
begin
  if not Assigned(FInstance) then
    FInstance := TNotificationService.Create;
  Result := FInstance;
end;

class procedure TNotificationService.ReleaseInstance;
begin
  if Assigned(FInstance) then
  begin
    FInstance.Free;
    FInstance := nil;
  end;
end;

procedure TNotificationService.InitializeContainer;
begin
  // Crear contenedor para notificaciones en la esquina superior derecha
  FContainer := TWebPanel.Create(nil);
  FContainer.Parent := Application.MainForm;
  FContainer.Align := alNone;
  FContainer.Position.X := 20;
  FContainer.Position.Y := 20;
  FContainer.Width := 400;
  FContainer.Height := Application.MainForm.Height - 40;
  FContainer.Anchors := [akTop, akRight, akBottom];
  FContainer.ElementClassName := 'notification-container';
  FContainer.ElementPosition := epAbsolute;
  FContainer.ElementZIndex := '9999';
end;

procedure TNotificationService.CreateNotification(const Message: string; NotificationType: TNotificationType; Duration: Integer);
var
  LNotification: TWebPanel;
  LIcon: TWebLabel;
  LMessage: TWebLabel;
  LCloseBtn: TWebButton;
  LTimer: TWebTimer;
  LCSSClass: string;
begin
  LNotification := TWebPanel.Create(FContainer);
  LNotification.Parent := FContainer;
  LNotification.Align := alTop;
  LNotification.Margins.Top := 10;
  LNotification.Height := 80;
  LNotification.ElementClassName := 'notification';
  
  // Determinar el estilo según el tipo de notificación
  case NotificationType of
    ntInfo: LCSSClass := 'notification-info';
    ntSuccess: LCSSClass := 'notification-success';
    ntWarning: LCSSClass := 'notification-warning';
    ntError: LCSSClass := 'notification-error';
  end;
  
  LNotification.ElementClassName := LNotification.ElementClassName + ' ' + LCSSClass;
  
  // Icono
  LIcon := TWebLabel.Create(LNotification);
  LIcon.Parent := LNotification;
  LIcon.Align := alLeft;
  LIcon.Width := 50;
  LIcon.ElementClassName := 'notification-icon';
  
  case NotificationType of
    ntInfo: LIcon.Caption := 'ℹ️';
    ntSuccess: LIcon.Caption := '✅';
    ntWarning: LIcon.Caption := '⚠️';
    ntError: LIcon.Caption := '❌';
  end;
  
  // Mensaje
  LMessage := TWebLabel.Create(LNotification);
  LMessage.Parent := LNotification;
  LMessage.Align := alClient;
  LMessage.Caption := Message;
  LMessage.WordWrap := True;
  LMessage.ElementClassName := 'notification-message';
  
  // Botón cerrar
  LCloseBtn := TWebButton.Create(LNotification);
  LCloseBtn.Parent := LNotification;
  LCloseBtn.Align := alRight;
  LCloseBtn.Width := 30;
  LCloseBtn.Caption := '×';
  LCloseBtn.ElementClassName := 'notification-close';
  LCloseBtn.OnClick := procedure(Sender: TObject)
  begin
    RemoveNotification(LNotification);
  end;
  
  // Timer para auto-cerrar
  LTimer := TWebTimer.Create(LNotification);
  LTimer.Interval := Duration;
  LTimer.OnTimer := procedure(Sender: TObject)
  begin
    RemoveNotification(LNotification);
    LTimer.Free;
  end;
  LTimer.Enabled := True;
  
  // Animación de entrada
  asm
    @LNotification.ElementHandle.style.opacity := '0';
    @LNotification.ElementHandle.style.transform := 'translateX(100%)';
    
    setTimeout(function() {
      @LNotification.ElementHandle.style.transition := 'all 0.3s ease';
      @LNotification.ElementHandle.style.opacity := '1';
      @LNotification.ElementHandle.style.transform := 'translateX(0)';
    }, 10);
  end;
  
  FNotifications.Add(LNotification);
end;

procedure TNotificationService.RemoveNotification(Notification: TControl);
var
  Index: Integer;
begin
  Index := FNotifications.IndexOf(Notification);
  if Index >= 0 then
  begin
    FNotifications.Delete(Index);
    
    // Animación de salida
    asm
      @Notification.ElementHandle.style.transition := 'all 0.3s ease';
      @Notification.ElementHandle.style.opacity := '0';
      @Notification.ElementHandle.style.transform := 'translateX(100%)';
      
      setTimeout(function() {
        Notification.Free;
      }, 300);
    end;
  end;
end;

procedure TNotificationService.OnTimerTick(Sender: TObject);
begin
  // Limpiar notificaciones expiradas
  while FNotifications.Count > 10 do
  begin
    RemoveNotification(TControl(FNotifications[0]));
  end;
end;

procedure TNotificationService.ShowInfo(const Message: string; Duration: Integer);
begin
  CreateNotification(Message, ntInfo, Duration);
end;

procedure TNotificationService.ShowSuccess(const Message: string; Duration: Integer);
begin
  CreateNotification(Message, ntSuccess, Duration);
end;

procedure TNotificationService.ShowWarning(const Message: string; Duration: Integer);
begin
  CreateNotification(Message, ntWarning, Duration);
end;

procedure TNotificationService.ShowError(const Message: string; Duration: Integer);
begin
  CreateNotification(Message, ntError, Duration);
end;

function TNotificationService.Confirm(const Message: string): Boolean;
var
  LModal: TWebPanel;
  LMessage: TWebLabel;
  LBtnYes, LBtnNo: TWebButton;
  LResult: Boolean;
  LModalResult: Integer;
begin
  LResult := False;
  
  // Crear modal overlay
  LModal := TWebPanel.Create(nil);
  try
    LModal.Parent := Application.MainForm;
    LModal.Align := alClient;
    LModal.ElementClassName := 'modal-overlay';
    LModal.ElementZIndex := '10000';
    
    // Panel del mensaje
    var LMessagePanel := TWebPanel.Create(LModal);
    LMessagePanel.Parent := LModal;
    LMessagePanel.Align := alNone;
    LMessagePanel.Position.X := (Application.MainForm.Width - 400) div 2;
    LMessagePanel.Position.Y := (Application.MainForm.Height - 200) div 2;
    LMessagePanel.Width := 400;
    LMessagePanel.Height := 200;
    LMessagePanel.ElementClassName := 'modal-panel';
    
    // Mensaje
    LMessage := TWebLabel.Create(LMessagePanel);
    LMessage.Parent := LMessagePanel;
    LMessage.Align := alTop;
    LMessage.Margins.Top := 20;
    LMessage.Margins.Left := 20;
    LMessage.Margins.Right := 20;
    LMessage.Caption := Message;
    LMessage.WordWrap := True;
    LMessage.ElementClassName := 'modal-message';
    
    // Panel de botones
    var LButtonPanel := TWebPanel.Create(LMessagePanel);
    LButtonPanel.Parent := LMessagePanel;
    LButtonPanel.Align := alBottom;
    LButtonPanel.Height := 50;
    LButtonPanel.Margins.Left := 20;
    LButtonPanel.Margins.Right := 20;
    LButtonPanel.Margins.Bottom := 20;
    
    // Botón Sí
    LBtnYes := TWebButton.Create(LButtonPanel);
    LBtnYes.Parent := LButtonPanel;
    LBtnYes.Align := alLeft;
    LBtnYes.Width := 100;
    LBtnYes.Caption := 'Sí';
    LBtnYes.ElementClassName := 'btn btn-primary';
    LBtnYes.OnClick := procedure(Sender: TObject)
    begin
      LResult := True;
      LModal.Free;
    end;
    
    // Botón No
    LBtnNo := TWebButton.Create(LButtonPanel);
    LBtnNo.Parent := LButtonPanel;
    LBtnNo.Align := alRight;
    LBtnNo.Width := 100;
    LBtnNo.Caption := 'No';
    LBtnNo.ElementClassName := 'btn btn-secondary';
    LBtnNo.OnClick := procedure(Sender: TObject)
    begin
      LResult := False;
      LModal.Free;
    end;
    
    // Mostrar modal y esperar
    while Assigned(LModal) do
      Application.ProcessMessages;
      
  except
    on E: Exception do
    begin
      LModal.Free;
      raise;
    end;
  end;
  
  Result := LResult;
end;

procedure TNotificationService.ShowToast(const Message: string; NotificationType: TNotificationType; Duration: Integer);
begin
  case NotificationType of
    ntInfo: ShowInfo(Message, Duration);
    ntSuccess: ShowSuccess(Message, Duration);
    ntWarning: ShowWarning(Message, Duration);
    ntError: ShowError(Message, Duration);
  end;
end;

procedure TNotificationService.ClearAll;
var
  I: Integer;
begin
  for I := FNotifications.Count - 1 downto 0 do
  begin
    RemoveNotification(TControl(FNotifications[I]));
  end;
end;

end.