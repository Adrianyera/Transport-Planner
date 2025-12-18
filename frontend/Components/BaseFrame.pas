unit BaseFrame;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, TranslationService;

type
  TBaseFrame = class(TWebFrame)
  private
    { Private declarations }
    FLoading: Boolean;
  protected
    { Protected declarations }
    procedure SetLoading(const Value: Boolean);
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    procedure AfterConstruction; override;
    procedure RefreshData; virtual;
    procedure ShowMessage(const Msg: string; MsgType: TTranslateMessageType = mtInformation);
    procedure ShowLoading;
    procedure HideLoading;
    property Loading: Boolean read FLoading write SetLoading;
  end;

implementation

{$R *.dfm}

constructor TBaseFrame.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLoading := False;
  ElementClassName := 'base-frame';
end;

procedure TBaseFrame.AfterConstruction;
begin
  inherited;
  // Configurar estilos base
  Align := alClient;
  Margins.Top := 10;
  Margins.Left := 10;
  Margins.Right := 10;
  Margins.Bottom := 10;
end;

procedure TBaseFrame.SetLoading(const Value: Boolean);
begin
  if FLoading <> Value then
  begin
    FLoading := Value;
    if FLoading then
      ShowLoading
    else
      HideLoading;
  end;
end;

procedure TBaseFrame.ShowLoading;
var
  LLoadingPanel: TWebPanel;
  LLoadingSpinner: TWebLabel;
begin
  // Crear panel de loading si no existe
  LLoadingPanel := TWebPanel(FindComponent('LoadingPanel'));
  if not Assigned(LLoadingPanel) then
  begin
    LLoadingPanel := TWebPanel.Create(Self);
    LLoadingPanel.Name := 'LoadingPanel';
    LLoadingPanel.Parent := Self;
    LLoadingPanel.Align := alClient;
    LLoadingPanel.ElementClassName := 'loading-overlay';
    LLoadingPanel.ElementZIndex := '9999';
    
    // Spinner
    LLoadingSpinner := TWebLabel.Create(LLoadingPanel);
    LLoadingSpinner.Parent := LLoadingPanel;
    LLoadingSpinner.Align := alClient;
    LLoadingSpinner.Alignment := taCenter;
    LLoadingSpinner.Layout := tlCenter;
    LLoadingSpinner.Caption := '<div class="spinner-border text-primary" role="status"><span class="visually-hidden">Loading...</span></div>';
    LLoadingSpinner.ElementClassName := 'loading-spinner';
    LLoadingSpinner.HTML := True;
    
    // Texto de loading
    var LLoadingText := TWebLabel.Create(LLoadingPanel);
    LLoadingText.Parent := LLoadingPanel;
    LLoadingText.Align := alBottom;
    LLoadingText.Alignment := taCenter;
    LLoadingText.Caption := TTranslationService.Translate('common.loading');
    LLoadingText.ElementClassName := 'loading-text';
    LLoadingText.Margins.Bottom := 50;
  end;
  
  LLoadingPanel.Visible := True;
  Application.ProcessMessages;
end;

procedure TBaseFrame.HideLoading;
var
  LLoadingPanel: TWebPanel;
begin
  LLoadingPanel := TWebPanel(FindComponent('LoadingPanel'));
  if Assigned(LLoadingPanel) then
  begin
    LLoadingPanel.Visible := False;
  end;
end;

procedure TBaseFrame.ShowMessage(const Msg: string; MsgType: TTranslateMessageType);
begin
  case MsgType of
    mtInformation: TTranslationService.ShowInfo(Msg);
    mtWarning: TTranslationService.ShowWarning(Msg);
    mtError: TTranslationService.ShowError(Msg);
    mtConfirmation: TTranslationService.ShowSuccess(Msg);
  end;
end;

procedure TBaseFrame.RefreshData;
begin
  // Método virtual - las clases hijas deben implementar
  // Este método se llama para actualizar los datos del frame
end;

end.