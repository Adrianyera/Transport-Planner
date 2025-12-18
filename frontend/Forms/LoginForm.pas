unit LoginForm;

interface

uses
  System.SysUtils, System.Classes, FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics,
  FMX.Dialogs, WEBLib.Forms, WEBLib.Graphics, WEBLib.Controls, WEBLib.StdCtrls,
  WEBLib.ExtCtrls, WEBLib.Dialogs, WEBLib.REST, WEBLib.JSON,
  
  AuthService, TranslationService, ThemeService, UserModel;

type
  TfrmLogin = class(TWebForm)
    pnlMain: TWebPanel;
    pnlLoginBox: TWebPanel;
    pnlHeader: TWebPanel;
    pnlLogo: TWebPanel;
    imgLogo: TWebImageControl;
    lblTitle: TWebLabel;
    lblSubtitle: TWebLabel;
    
    // Login form components
    pnlForm: TWebPanel;
    lblEmail: TWebLabel;
    edtEmail: TWebEdit;
    lblPassword: TWebLabel;
    edtPassword: TWebEdit;
    chkRememberMe: TWebCheckBox;
    btnLogin: TWebButton;
    btnForgotPassword: TWebButton;
    
    // Status panel
    pnlStatus: TWebPanel;
    lblStatus: TWebLabel;
    aniLoading: TWebAnimate;
    
    // Language selector
    pnlLanguage: TWebPanel;
    cmbLanguage: TWebComboBox;
    lblLanguage: TWebLabel;
    
    // REST client
    RESTClient: TWebRESTClient;
    
    procedure WebFormCreate(Sender: TObject);
    procedure WebFormShow(Sender: TObject);
    procedure btnLoginClick(Sender: TObject);
    procedure btnForgotPasswordClick(Sender: TObject);
    procedure cmbLanguageChange(Sender: TObject);
    procedure edtPasswordKeyPress(Sender: TObject; var Key: Char);
    
  private
    { Private declarations }
    FAuthService: TAuthService;
    FTranslationService: TTranslationService;
    FThemeService: TThemeService;
    FIsLoading: Boolean;
    
    procedure InitializeForm;
    procedure SetupUI;
    procedure SetupLanguageSelector;
    procedure ValidateForm;
    procedure ShowLoading(const Show: Boolean);
    procedure ShowError(const Msg: string);
    procedure ShowSuccess(const Msg: string);
    procedure ClearErrors;
    procedure HandleLoginSuccess(Response: TJSONObject);
    procedure HandleLoginError(Error: string);
    procedure HandleForgotPassword;
    
  public
    { Public declarations }
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
    destructor Destroy; override;
  end;

var
  frmLogin: TfrmLogin;

implementation

{$R *.dfm}

constructor TfrmLogin.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
  inherited CreateNew(AOwner, Dummy);
  
  // Initialize services
  FAuthService := TAuthService.Create;
  FTranslationService := TTranslationService.Create;
  FThemeService := TThemeService.Create;
  
  FIsLoading := False;
end;

destructor TfrmLogin.Destroy;
begin
  FreeAndNil(FAuthService);
  FreeAndNil(FTranslationService);
  FreeAndNil(FThemeService);
  
  inherited Destroy;
end;

procedure TfrmLogin.WebFormCreate(Sender: TObject);
begin
  // Initialize form
  InitializeForm;
  SetupUI;
  SetupLanguageSelector;
  
  // Apply theme
  FThemeService.ApplyTheme(Self);
  
  // Setup translations
  FTranslationService.SetLanguage('es'); // Default
  
  // Check if user is already authenticated
  if FAuthService.IsAuthenticated then
  begin
    ModalResult := mrOK;
  end;
end;

procedure TfrmLogin.WebFormShow(Sender: TObject);
begin
  // Focus on email field
  edtEmail.SetFocus;
  
  // Load remembered email if exists
  if FAuthService.HasRememberedEmail then
  begin
    edtEmail.Text := FAuthService.GetRememberedEmail;
    chkRememberMe.Checked := True;
    edtPassword.SetFocus;
  end;
end;

procedure TfrmLogin.InitializeForm;
begin
  // Form setup
  Caption := 'Transport Planner - Login';
  Width := 400;
  Height := 600;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  
  // Main panel
  pnlMain.Align := alClient;
  pnlMain.Margins.Top := 0;
  pnlMain.Margins.Bottom := 0;
  pnlMain.Margins.Left := 0;
  pnlMain.Margins.Right := 0;
  
  // Login box
  pnlLoginBox.Align := alClient;
  pnlLoginBox.Margins.Top := 50;
  pnlLoginBox.Margins.Bottom := 50;
  pnlLoginBox.Margins.Left := 20;
  pnlLoginBox.Margins.Right := 20;
  pnlLoginBox.ElementClassName := 'login-box';
  
  // Header panel
  pnlHeader.Align := alTop;
  pnlHeader.Height := 120;
  pnlHeader.Margins.Top := 0;
  pnlHeader.Margins.Left := 0;
  pnlHeader.Margins.Right := 0;
  
  // Logo panel
  pnlLogo.Align := alTop;
  pnlLogo.Height := 80;
  pnlLogo.Margins.Top := 0;
  pnlLogo.Margins.Bottom := 20;
  pnlLogo.Margins.Left := 0;
  pnlLogo.Margins.Right := 0;
  
  // Logo
  imgLogo.Align := alClient;
  imgLogo.Stretch := True;
  imgLogo.Margins.Top := 10;
  imgLogo.Margins.Bottom := 10;
  imgLogo.Margins.Left := 60;
  imgLogo.Margins.Right := 60;
  imgLogo.URL := 'assets/logo.png';
  
  // Title
  lblTitle.Caption := 'Transport Planner';
  lblTitle.Align := alTop;
  lblTitle.Margins.Top := 20;
  lblTitle.Margins.Bottom := 10;
  lblTitle.Margins.Left := 20;
  lblTitle.Margins.Right := 20;
  lblTitle.Font.Size := 24;
  lblTitle.Font.Style := [fsBold];
  lblTitle.TextSettings.HorzAlign := taCenter;
  lblTitle.ElementClassName := 'login-title';
  
  // Subtitle
  lblSubtitle.Caption := 'Sistema de Planificación de Transporte';
  lblSubtitle.Align := alTop;
  lblSubtitle.Margins.Bottom := 30;
  lblSubtitle.Margins.Left := 20;
  lblSubtitle.Margins.Right := 20;
  lblSubtitle.Font.Size := 14;
  lblSubtitle.Font.Color := clGray;
  lblSubtitle.TextSettings.HorzAlign := taCenter;
  lblSubtitle.ElementClassName := 'login-subtitle';
  
  // Form panel
  pnlForm.Align := alClient;
  pnlForm.Margins.Top := 30;
  pnlForm.Margins.Bottom := 20;
  pnlForm.Margins.Left := 30;
  pnlForm.Margins.Right := 30;
  
  // Email label
  lblEmail.Caption := FTranslationService.Translate('LBL_EMAIL');
  lblEmail.Align := alTop;
  lblEmail.Margins.Top := 0;
  lblEmail.Margins.Bottom := 5;
  lblEmail.Font.Size := 14;
  lblEmail.ElementClassName := 'form-label';
  
  // Email input
  edtEmail.Align := alTop;
  edtEmail.Height := 40;
  edtEmail.Margins.Bottom := 20;
  edtEmail.Font.Size := 14;
  edtEmail.ElementClassName := 'form-input';
  edtEmail.InputType := itEmail;
  edtEmail.Placeholder := FTranslationService.Translate('PH_EMAIL');
  
  // Password label
  lblPassword.Caption := FTranslationService.Translate('LBL_PASSWORD');
  lblPassword.Align := alTop;
  lblPassword.Margins.Bottom := 5;
  lblPassword.Font.Size := 14;
  lblPassword.ElementClassName := 'form-label';
  
  // Password input
  edtPassword.Align := alTop;
  edtPassword.Height := 40;
  edtPassword.Margins.Bottom := 20;
  edtPassword.Font.Size := 14;
  edtPassword.ElementClassName := 'form-input';
  edtPassword.InputType := itPassword;
  edtPassword.Placeholder := FTranslationService.Translate('PH_PASSWORD');
  
  // Remember me checkbox
  chkRememberMe.Caption := FTranslationService.Translate('LBL_REMEMBER_ME');
  chkRememberMe.Align := alTop;
  chkRememberMe.Margins.Bottom := 30;
  chkRememberMe.Font.Size := 12;
  chkRememberMe.ElementClassName := 'checkbox';
  
  // Login button
  btnLogin.Caption := FTranslationService.Translate('BTN_LOGIN');
  btnLogin.Align := alTop;
  btnLogin.Height := 50;
  btnLogin.Margins.Bottom := 20;
  btnLogin.Font.Size := 16;
  btnLogin.Font.Style := [fsBold];
  btnLogin.ElementClassName := 'btn-primary';
  
  // Forgot password button
  btnForgotPassword.Caption := FTranslationService.Translate('BTN_FORGOT_PASSWORD');
  btnForgotPassword.Align := alTop;
  btnForgotPassword.Margins.Bottom := 30;
  btnForgotPassword.Font.Size := 12;
  btnForgotPassword.Font.Color := TAlphaColors.Blue;
  btnForgotPassword.ElementClassName := 'link-button';
  
  // Status panel
  pnlStatus.Align := alBottom;
  pnlStatus.Height := 40;
  pnlStatus.Margins.Bottom := 20;
  pnlStatus.Margins.Left := 30;
  pnlStatus.Margins.Right := 30;
  pnlStatus.Visible := False;
  pnlStatus.ElementClassName := 'status-panel';
  
  lblStatus.Align := alClient;
  lblStatus.Margins.Left := 10;
  lblStatus.Margins.Right := 10;
  lblStatus.Font.Size := 12;
  lblStatus.TextSettings.HorzAlign := taCenter;
  lblStatus.WordWrap := True;
  
  // Loading animation
  aniLoading.Align := alRight;
  aniLoading.Width := 30;
  aniLoading.Height := 30;
  aniLoading.Margins.Top := 5;
  aniLoading.Margins.Right := 10;
  aniLoading.Margins.Bottom := 5;
  aniLoading.Visible := False;
  aniLoading.AnimationType := atSpin;
  
  // Language panel
  pnlLanguage.Align := alBottom;
  pnlLanguage.Height := 60;
  pnlLanguage.Margins.Top := 20;
  pnlLanguage.Margins.Bottom := 20;
  pnlLanguage.Margins.Left := 30;
  pnlLanguage.Margins.Right := 30;
  
  lblLanguage.Caption := FTranslationService.Translate('LBL_LANGUAGE');
  lblLanguage.Align := alTop;
  lblLanguage.Margins.Bottom := 5;
  lblLanguage.Font.Size := 12;
  lblLanguage.ElementClassName := 'form-label';
  
  cmbLanguage.Align := alClient;
  cmbLanguage.Height := 35;
  cmbLanguage.Font.Size := 14;
  cmbLanguage.ElementClassName := 'form-select';
end;

procedure TfrmLogin.SetupUI;
var
  LCSS: string;
begin
  // Custom CSS for styling
  LCSS := 
    '<style>' +
    '.login-box {' +
    '  background-color: white;' +
    '  border-radius: 10px;' +
    '  box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);' +
    '}' +
    
    '.login-title {' +
    '  color: #2c3e50;' +
    '}' +
    
    '.login-subtitle {' +
    '  color: #7f8c8d;' +
    '}' +
    
    '.form-label {' +
    '  color: #2c3e50;' +
    '  font-weight: 500;' +
    '}' +
    
    '.form-input {' +
    '  border: 2px solid #e0e0e0;' +
    '  border-radius: 5px;' +
    '  padding: 10px;' +
    '  transition: border-color 0.3s;' +
    '}' +
    
    '.form-input:focus {' +
    '  border-color: #5B9BD5;' +
    '  outline: none;' +
    '}' +
    
    '.form-select {' +
    '  border: 2px solid #e0e0e0;' +
    '  border-radius: 5px;' +
    '  padding: 8px;' +
    '}' +
    
    '.btn-primary {' +
    '  background-color: #5B9BD5;' +
    '  color: white;' +
    '  border: none;' +
    '  border-radius: 5px;' +
    '  cursor: pointer;' +
    '  transition: background-color 0.3s;' +
    '}' +
    
    '.btn-primary:hover {' +
    '  background-color: #4a8bc2;' +
    '}' +
    
    '.btn-primary:disabled {' +
    '  background-color: #bdc3c7;' +
    '  cursor: not-allowed;' +
    '}' +
    
    '.link-button {' +
    '  background: none;' +
    '  border: none;' +
    '  cursor: pointer;' +
    '  text-decoration: underline;' +
    '  transition: color 0.3s;' +
    '}' +
    
    '.link-button:hover {' +
    '  color: #2980b9;' +
    '}' +
    
    '.checkbox {' +
    '  margin-top: 5px;' +
    '}' +
    
    '.status-panel {' +
    '  border-radius: 5px;' +
    '  padding: 10px;' +
    '}' +
    
    '.status-error {' +
    '  background-color: #fee;' +
    '  border: 1px solid #fcc;' +
    '  color: #c33;' +
    '}' +
    
    '.status-success {' +
    '  background-color: #efe;' +
    '  border: 1px solid #cfc;' +
    '  color: #3c3;' +
    '}' +
    
    '.status-info {' +
    '  background-color: #eef;' +
    '  border: 1px solid #ccf;' +
    '  color: #33c;' +
    '}' +
    '</style>';
    
  WebForm.HTML.Add(LCSS);
end;

procedure TfrmLogin.SetupLanguageSelector;
begin
  cmbLanguage.Items.Clear;
  cmbLanguage.Items.Add('Español');
  cmbLanguage.Items.Add('Català');
  cmbLanguage.Items.Add('English');
  
  // Set current language
  case FTranslationService.CurrentLanguage of
    'es': cmbLanguage.ItemIndex := 0;
    'ca': cmbLanguage.ItemIndex := 1;
    'en': cmbLanguage.ItemIndex := 2;
  end;
end;

procedure TfrmLogin.btnLoginClick(Sender: TObject);
begin
  ValidateForm;
end;

procedure TfrmLogin.btnForgotPasswordClick(Sender: TObject);
begin
  HandleForgotPassword;
end;

procedure TfrmLogin.cmbLanguageChange(Sender: TObject);
begin
  case cmbLanguage.ItemIndex of
    0: FTranslationService.SetLanguage('es');
    1: FTranslationService.SetLanguage('ca');
    2: FTranslationService.SetLanguage('en');
  end;
  
  // Update UI translations
  lblEmail.Caption := FTranslationService.Translate('LBL_EMAIL');
  lblPassword.Caption := FTranslationService.Translate('LBL_PASSWORD');
  chkRememberMe.Caption := FTranslationService.Translate('LBL_REMEMBER_ME');
  btnLogin.Caption := FTranslationService.Translate('BTN_LOGIN');
  btnForgotPassword.Caption := FTranslationService.Translate('BTN_FORGOT_PASSWORD');
  lblLanguage.Caption := FTranslationService.Translate('LBL_LANGUAGE');
  edtEmail.Placeholder := FTranslationService.Translate('PH_EMAIL');
  edtPassword.Placeholder := FTranslationService.Translate('PH_PASSWORD');
end;

procedure TfrmLogin.edtPasswordKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then // Enter key
  begin
    ValidateForm;
  end;
end;

procedure TfrmLogin.ValidateForm;
var
  LEmail, LPassword: string;
begin
  ClearErrors;
  
  LEmail := Trim(edtEmail.Text);
  LPassword := Trim(edtPassword.Text);
  
  // Validate email
  if LEmail.IsEmpty then
  begin
    ShowError(FTranslationService.Translate('ERROR_EMAIL_REQUIRED'));
    edtEmail.SetFocus;
    Exit;
  end;
  
  if not (Pos('@', LEmail) > 0) and (Pos('.', LEmail) > 0) then
  begin
    ShowError(FTranslationService.Translate('ERROR_INVALID_EMAIL'));
    edtEmail.SetFocus;
    Exit;
  end;
  
  // Validate password
  if LPassword.IsEmpty then
  begin
    ShowError(FTranslationService.Translate('ERROR_PASSWORD_REQUIRED'));
    edtPassword.SetFocus;
    Exit;
  end;
  
  if Length(LPassword) < 6 then
  begin
    ShowError(FTranslationService.Translate('ERROR_PASSWORD_TOO_SHORT'));
    edtPassword.SetFocus;
    Exit;
  end;
  
  // Perform login
  ShowLoading(True);
  
  FAuthService.Login(
    LEmail,
    LPassword,
    chkRememberMe.Checked,
    procedure(Response: TJSONObject)
    begin
      ShowLoading(False);
      HandleLoginSuccess(Response);
    end,
    procedure(Error: string)
    begin
      ShowLoading(False);
      HandleLoginError(Error);
    end
  );
end;

procedure TfrmLogin.ShowLoading(const Show: Boolean);
begin
  FIsLoading := Show;
  
  btnLogin.Enabled := not Show;
  edtEmail.Enabled := not Show;
  edtPassword.Enabled := not Show;
  chkRememberMe.Enabled := not Show;
  btnForgotPassword.Enabled := not Show;
  cmbLanguage.Enabled := not Show;
  
  aniLoading.Visible := Show;
  
  if Show then
  begin
    ShowInfo(FTranslationService.Translate('LOGIN_IN_PROGRESS'));
  end
  else
  begin
    pnlStatus.Visible := False;
  end;
end;

procedure TfrmLogin.ShowError(const Msg: string);
begin
  pnlStatus.ElementClassName := 'status-panel status-error';
  lblStatus.Font.Color := clRed;
  lblStatus.Caption := Msg;
  pnlStatus.Visible := True;
end;

procedure TfrmLogin.ShowSuccess(const Msg: string);
begin
  pnlStatus.ElementClassName := 'status-panel status-success';
  lblStatus.Font.Color := clGreen;
  lblStatus.Caption := Msg;
  pnlStatus.Visible := True;
end;

procedure TfrmLogin.ShowInfo(const Msg: string);
begin
  pnlStatus.ElementClassName := 'status-panel status-info';
  lblStatus.Font.Color := clBlue;
  lblStatus.Caption := Msg;
  pnlStatus.Visible := True;
end;

procedure TfrmLogin.ClearErrors;
begin
  pnlStatus.Visible := False;
  
  // Reset field styles
  edtEmail.ElementClassName := 'form-input';
  edtPassword.ElementClassName := 'form-input';
end;

procedure TfrmLogin.HandleLoginSuccess(Response: TJSONObject);
begin
  try
    ShowSuccess(FTranslationService.Translate('LOGIN_SUCCESS'));
    
    // Store authentication token
    FAuthService.SetAuthToken(Response.GetValue<string>('access_token', ''));
    FAuthService.SetRefreshToken(Response.GetValue<string>('refresh_token', ''));
    
    // Store user info
    FAuthService.SetCurrentUser(Response.GetValue<TJSONObject>('user', nil));
    
    // Close form with success
    ModalResult := mrOK;
    
  except
    on E: Exception do
    begin
      HandleLoginError(E.Message);
    end;
  end;
end;

procedure TfrmLogin.HandleLoginError(Error: string);
begin
  ShowError(Error);
  
  // Clear password field
  edtPassword.Text := '';
  edtPassword.SetFocus;
end;

procedure TfrmLogin.HandleForgotPassword;
var
  LEmail: string;
begin
  LEmail := Trim(edtEmail.Text);
  
  if LEmail.IsEmpty then
  begin
    ShowError(FTranslationService.Translate('ERROR_EMAIL_REQUIRED_FOR_RESET'));
    edtEmail.SetFocus;
    Exit;
  end;
  
  ShowLoading(True);
  
  FAuthService.ForgotPassword(
    LEmail,
    procedure(Success: Boolean; Msg: string)
    begin
      ShowLoading(False);
      
      if Success then
      begin
        ShowSuccess(Msg);
      end
      else
      begin
        ShowError(Msg);
      end;
    end
  );
end;

end.