unit MainForm;

interface

uses
  System.SysUtils, System.Classes, FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics,
  FMX.Dialogs, WEBLib.Forms, WEBLib.Graphics, WEBLib.Controls, WEBLib.StdCtrls,
  WEBLib.ExtCtrls, WEBLib.ComCtrls, WEBLib.Dialogs, WEBLib.REST, WEBLib.JSON,
  
  AuthService, TranslationService, ThemeService, NotificationService,
  UserModel, BaseFrame;

type
  TfrmMain = class(TWebForm)
    pnlMain: TWebPanel;
    pnlSidebar: TWebPanel;
    pnlHeader: TWebPanel;
    pnlContent: TWebPanel;
    pnlFooter: TWebPanel;
    
    // Header components
    lblTitle: TWebLabel;
    btnToggleSidebar: TWebSpeedButton;
    btnUserProfile: TWebSpeedButton;
    btnNotifications: TWebSpeedButton;
    btnThemeToggle: TWebSpeedButton;
    btnLanguage: TWebSpeedButton;
    pnlNotifications: TWebPanel;
    lblNotificationsCount: TWebLabel;
    
    // Sidebar components
    imgLogo: TWebImageControl;
    lblCompanyName: TWebLabel;
    tvMenu: TWebTreeView;
    pnlUserInfo: TWebPanel;
    imgUserAvatar: TWebImageControl;
    lblUserName: TWebLabel;
    lblUserRole: TWebLabel;
    
    // Footer components
    lblVersion: TWebLabel;
    lblCopyright: TWebLabel;
    
    // Timer for notifications
    tmrNotifications: TWebTimer;
    
    procedure WebFormCreate(Sender: TObject);
    procedure WebFormShow(Sender: TObject);
    procedure btnToggleSidebarClick(Sender: TObject);
    procedure btnUserProfileClick(Sender: TObject);
    procedure btnNotificationsClick(Sender: TObject);
    procedure btnThemeToggleClick(Sender: TObject);
    procedure btnLanguageClick(Sender: TObject);
    procedure tvMenuClick(Sender: TObject);
    procedure tmrNotificationsTimer(Sender: TObject);
    
  private
    { Private declarations }
    FAuthService: TAuthService;
    FTranslationService: TTranslationService;
    FThemeService: TThemeService;
    FNotificationService: TNotificationService;
    FCurrentUser: TUser;
    FSidebarCollapsed: Boolean;
    FCurrentFrame: TBaseFrame;
    
    procedure InitializeServices;
    procedure InitializeUI;
    procedure LoadUserProfile;
    procedure SetupMenu;
    procedure SetupTheme;
    procedure SetupLanguage;
    procedure SetupNotifications;
    procedure ToggleSidebar;
    procedure ShowFrame(FrameClass: TBaseFrameClass);
    procedure HideCurrentFrame;
    procedure UpdateNotificationsCount;
    procedure HandleSessionExpired;
    procedure HandleUnauthorized;
    
    // Menu handlers
    procedure ShowDashboard;
    procedure ShowServicios;
    procedure ShowPlanificador;
    procedure ShowAdminPanel;
    procedure ShowReports;
    procedure ShowSettings;
    procedure Logout;
    
  public
    { Public declarations }
    property CurrentUser: TUser read FCurrentUser;
    property AuthService: TAuthService read FAuthService;
    property TranslationService: TTranslationService read FTranslationService;
    property ThemeService: TThemeService read FThemeService;
  end;

var
  frmMain: TfrmMain;

implementation

uses
  LoginForm, DashboardForm, ServiciosForm, PlanificadorForm, AdminForm;

{$R *.dfm}

procedure TfrmMain.WebFormCreate(Sender: TObject);
begin
  // Initialize form
  Caption := 'Transport Planner';
  Width := 1366;
  Height := 768;
  Position := poScreenCenter;
  
  // Initialize services
  InitializeServices;
  
  // Setup UI
  InitializeUI;
  
  // Check authentication
  if not FAuthService.IsAuthenticated then
  begin
    // Show login form
    frmLogin := TfrmLogin.CreateNew(nil);
    try
      frmLogin.ShowModal(
        procedure(ModalResult: TModalResult)
        begin
          if ModalResult = mrOK then
          begin
            // Load user profile and setup UI
            LoadUserProfile;
            SetupMenu;
            SetupTheme;
            SetupLanguage;
            SetupNotifications;
            
            // Show dashboard by default
            ShowDashboard;
          end
          else
          begin
            Application.Terminate;
          end;
        end
      );
    finally
      frmLogin.Free;
    end;
  end
  else
  begin
    // Already authenticated
    LoadUserProfile;
    SetupMenu;
    SetupTheme;
    SetupLanguage;
    SetupNotifications;
    ShowDashboard;
  end;
end;

procedure TfrmMain.WebFormShow(Sender: TObject);
begin
  // Additional setup when form is shown
  tmrNotifications.Enabled := True;
end;

procedure TfrmMain.InitializeServices;
begin
  FAuthService := TAuthService.Create;
  FTranslationService := TTranslationService.Create;
  FThemeService := TThemeService.Create;
  FNotificationService := TNotificationService.Create;
  
  // Setup services
  FTranslationService.SetLanguage('es'); // Default to Spanish
  FThemeService.SetTheme('claro'); // Default to light theme
end;

procedure TfrmMain.InitializeUI;
begin
  // Setup main layout
  pnlMain.Align := alClient;
  pnlMain.Margins.Top := 0;
  pnlMain.Margins.Bottom := 0;
  pnlMain.Margins.Left := 0;
  pnlMain.Margins.Right := 0;
  
  // Setup header
  pnlHeader.Align := alTop;
  pnlHeader.Height := 60;
  pnlHeader.Margins.Top := 0;
  pnlHeader.Margins.Left := 0;
  pnlHeader.Margins.Right := 0;
  
  // Setup sidebar
  pnlSidebar.Align := alLeft;
  pnlSidebar.Width := 250;
  pnlSidebar.Margins.Top := 0;
  pnlSidebar.Margins.Bottom := 0;
  pnlSidebar.Margins.Left := 0;
  
  // Setup content area
  pnlContent.Align := alClient;
  pnlContent.Margins.Top := 0;
  pnlContent.Margins.Bottom := 0;
  pnlContent.Margins.Right := 0;
  
  // Setup footer
  pnlFooter.Align := alBottom;
  pnlFooter.Height := 40;
  pnlFooter.Margins.Bottom := 0;
  pnlFooter.Margins.Left := 0;
  pnlFooter.Margins.Right := 0;
  
  // Setup header components
  lblTitle.Caption := 'Transport Planner';
  lblTitle.Font.Size := 18;
  lblTitle.Font.Style := [fsBold];
  lblTitle.Align := alLeft;
  lblTitle.Margins.Left := 20;
  lblTitle.Margins.Top := 15;
  
  // Setup toggle button
  btnToggleSidebar.Caption := '☰';
  btnToggleSidebar.Width := 40;
  btnToggleSidebar.Height := 40;
  btnToggleSidebar.Align := alLeft;
  btnToggleSidebar.Margins.Top := 10;
  btnToggleSidebar.Margins.Left := 10;
  
  // Setup user profile button
  btnUserProfile.Caption := '👤';
  btnUserProfile.Width := 40;
  btnUserProfile.Height := 40;
  btnUserProfile.Align := alRight;
  btnUserProfile.Margins.Top := 10;
  btnUserProfile.Margins.Right := 10;
  
  // Setup notifications button
  btnNotifications.Caption := '🔔';
  btnNotifications.Width := 40;
  btnNotifications.Height := 40;
  btnNotifications.Align := alRight;
  btnNotifications.Margins.Top := 10;
  btnNotifications.Margins.Right := 10;
  
  // Setup theme toggle button
  btnThemeToggle.Caption := '🌙';
  btnThemeToggle.Width := 40;
  btnThemeToggle.Height := 40;
  btnThemeToggle.Align := alRight;
  btnThemeToggle.Margins.Top := 10;
  btnThemeToggle.Margins.Right := 10;
  
  // Setup language button
  btnLanguage.Caption := '🌐';
  btnLanguage.Width := 40;
  btnLanguage.Height := 40;
  btnLanguage.Align := alRight;
  btnLanguage.Margins.Top := 10;
  btnLanguage.Margins.Right := 10;
  
  // Setup notifications panel
  pnlNotifications.Visible := False;
  pnlNotifications.Width := 300;
  pnlNotifications.Height := 400;
  pnlNotifications.Top := 60;
  pnlNotifications.Left := Self.Width - 320;
  pnlNotifications.Anchors := [akTop, akRight];
  
  lblNotificationsCount.Caption := '0';
  lblNotificationsCount.Font.Color := clRed;
  lblNotificationsCount.Font.Style := [fsBold];
  
  // Setup logo in sidebar
  imgLogo.Align := alTop;
  imgLogo.Height := 80;
  imgLogo.Margins.Top := 20;
  imgLogo.Margins.Left := 20;
  imgLogo.Margins.Right := 20;
  imgLogo.URL := 'assets/logo.png';
  
  // Setup company name
  lblCompanyName.Caption := 'Transport Planner';
  lblCompanyName.Align := alTop;
  lblCompanyName.Font.Size := 16;
  lblCompanyName.Font.Style := [fsBold];
  lblCompanyName.Margins.Top := 10;
  lblCompanyName.Margins.Left := 20;
  lblCompanyName.Margins.Right := 20;
  lblCompanyName.TextSettings.HorzAlign := taCenter;
  
  // Setup menu tree
  tvMenu.Align := alClient;
  tvMenu.Margins.Top := 20;
  tvMenu.Margins.Left := 10;
  tvMenu.Margins.Right := 10;
  
  // Setup user info panel
  pnlUserInfo.Align := alBottom;
  pnlUserInfo.Height := 80;
  pnlUserInfo.Margins.Bottom := 20;
  pnlUserInfo.Margins.Left := 10;
  pnlUserInfo.Margins.Right := 10;
  
  imgUserAvatar.Align := alLeft;
  imgUserAvatar.Width := 50;
  imgUserAvatar.Height := 50;
  imgUserAvatar.Margins.Top := 15;
  imgUserAvatar.Margins.Left := 15;
  imgUserAvatar.Margins.Bottom := 15;
  imgUserAvatar.Stretch := True;
  
  lblUserName.Align := alTop;
  lblUserName.Margins.Top := 15;
  lblUserName.Margins.Left := 10;
  lblUserName.Font.Size := 14;
  lblUserName.Font.Style := [fsBold];
  
  lblUserRole.Align := alTop;
  lblUserRole.Margins.Top := 5;
  lblUserRole.Margins.Left := 10;
  lblUserRole.Font.Size := 12;
  lblUserRole.Font.Color := clGray;
  
  // Setup footer
  lblVersion.Caption := 'v1.0.0';
  lblVersion.Align := alLeft;
  lblVersion.Margins.Left := 20;
  lblVersion.Font.Size := 10;
  lblVersion.Font.Color := clGray;
  
  lblCopyright.Caption := '© 2024 Transport Planner';
  lblCopyright.Align := alRight;
  lblCopyright.Margins.Right := 20;
  lblCopyright.Font.Size := 10;
  lblCopyright.Font.Color := clGray;
  
  // Initialize sidebar state
  FSidebarCollapsed := False;
end;

procedure TfrmMain.LoadUserProfile;
begin
  FCurrentUser := FAuthService.GetCurrentUser;
  if Assigned(FCurrentUser) then
  begin
    lblUserName.Caption := FCurrentUser.Nombre + ' ' + FCurrentUser.Apellidos;
    lblUserRole.Caption := FTranslationService.Translate('ROL_' + FCurrentUser.Rol);
    
    if not FCurrentUser.FotoURL.IsEmpty then
    begin
      imgUserAvatar.URL := FCurrentUser.FotoURL;
    end
    else
    begin
      imgUserAvatar.URL := 'assets/default-avatar.png';
    end;
  end;
end;

procedure TfrmMain.SetupMenu;
var
  LRootNode, LNode: TTreeNode;
begin
  tvMenu.Items.Clear;
  
  // Dashboard
  LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_DASHBOARD'));
  LRootNode.ImageIndex := 0;
  LRootNode.SelectedIndex := 0;
  LRootNode.Data := Pointer(1); // Dashboard
  
  // Servicios (solo para usuarios con permisos)
  if FCurrentUser.Rol in ['ADMIN', 'RESPONSABLE_ZONA', 'CHOFER'] then
  begin
    LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_SERVICIOS'));
    LRootNode.ImageIndex := 1;
    LRootNode.SelectedIndex := 1;
    LRootNode.Data := Pointer(2); // Servicios
    
    // Submenú para ADMIN y RESPONSABLE_ZONA
    if FCurrentUser.Rol in ['ADMIN', 'RESPONSABLE_ZONA'] then
    begin
      LNode := tvMenu.Items.AddChild(LRootNode, FTranslationService.Translate('MENU_PLANIFICAR'));
      LNode.Data := Pointer(21);
      
      LNode := tvMenu.Items.AddChild(LRootNode, FTranslationService.Translate('MENU_ASIGNAR'));
      LNode.Data := Pointer(22);
    end;
  end;
  
  // Planificador (Caso de Uso 1)
  if FCurrentUser.Rol in ['ADMIN', 'RESPONSABLE_ZONA'] then
  begin
    LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_PLANIFICADOR'));
    LRootNode.ImageIndex := 2;
    LRootNode.SelectedIndex := 2;
    LRootNode.Data := Pointer(3); // Planificador
  end;
  
  // Panel de Administración (solo ADMIN)
  if FCurrentUser.Rol = 'ADMIN' then
  begin
    LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_ADMIN'));
    LRootNode.ImageIndex := 3;
    LRootNode.SelectedIndex := 3;
    LRootNode.Data := Pointer(4); // Admin
    
    // Submenú de administración
    LNode := tvMenu.Items.AddChild(LRootNode, FTranslationService.Translate('MENU_USUARIOS'));
    LNode.Data := Pointer(41);
    
    LNode := tvMenu.Items.AddChild(LRootNode, FTranslationService.Translate('MENU_ZONAS'));
    LNode.Data := Pointer(42);
    
    LNode := tvMenu.Items.AddChild(LRootNode, FTranslationService.Translate('MENU_CLIENTES'));
    LNode.Data := Pointer(43);
    
    LNode := tvMenu.Items.AddChild(LRootNode, FTranslationService.Translate('MENU_CONFIGURACION'));
    LNode.Data := Pointer(44);
  end;
  
  // Reportes
  LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_REPORTES'));
  LRootNode.ImageIndex := 4;
  LRootNode.SelectedIndex := 4;
  LRootNode.Data := Pointer(5); // Reports
  
  // Configuración
  LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_CONFIGURACION'));
  LRootNode.ImageIndex := 5;
  LRootNode.SelectedIndex := 5;
  LRootNode.Data := Pointer(6); // Settings
  
  // Logout
  LRootNode := tvMenu.Items.Add(nil, FTranslationService.Translate('MENU_LOGOUT'));
  LRootNode.ImageIndex := 6;
  LRootNode.SelectedIndex := 6;
  LRootNode.Data := Pointer(7); // Logout
end;

procedure TfrmMain.SetupTheme;
begin
  FThemeService.ApplyTheme(Self);
  
  // Update theme toggle button
  if FThemeService.CurrentTheme = 'oscuro' then
    btnThemeToggle.Caption := '☀️'
  else
    btnThemeToggle.Caption := '🌙';
end;

procedure TfrmMain.SetupLanguage;
begin
  // Update UI translations
  lblTitle.Caption := FTranslationService.Translate('TITULO_SISTEMA');
  lblCompanyName.Caption := FTranslationService.Translate('TITULO_SISTEMA');
  
  // Update menu
  SetupMenu;
end;

procedure TfrmMain.SetupNotifications;
begin
  tmrNotifications.Interval := 30000; // 30 seconds
  UpdateNotificationsCount;
end;

procedure TfrmMain.btnToggleSidebarClick(Sender: TObject);
begin
  ToggleSidebar;
end;

procedure TfrmMain.btnUserProfileClick(Sender: TObject);
var
  LProfile: TUserProfile;
begin
  LProfile := TUserProfile.Create(Self);
  try
    LProfile.ShowModal(
      procedure(ModalResult: TModalResult)
      begin
        if ModalResult = mrOK then
        begin
          // Refresh user profile
          LoadUserProfile;
        end;
      end
    );
  finally
    LProfile.Free;
  end;
end;

procedure TfrmMain.btnNotificationsClick(Sender: TObject);
begin
  pnlNotifications.Visible := not pnlNotifications.Visible;
  
  if pnlNotifications.Visible then
  begin
    // Load notifications
    // TODO: Implement notification loading
  end;
end;

procedure TfrmMain.btnThemeToggleClick(Sender: TObject);
begin
  if FThemeService.CurrentTheme = 'claro' then
    FThemeService.SetTheme('oscuro')
  else
    FThemeService.SetTheme('claro');
    
  SetupTheme;
end;

procedure TfrmMain.btnLanguageClick(Sender: TObject);
var
  LCurrentLang: string;
begin
  LCurrentLang := FTranslationService.CurrentLanguage;
  
  case LCurrentLang of
    'es': FTranslationService.SetLanguage('ca');
    'ca': FTranslationService.SetLanguage('en');
    'en': FTranslationService.SetLanguage('es');
  end;
  
  SetupLanguage;
end;

procedure TfrmMain.tvMenuClick(Sender: TObject);
var
  LNode: TTreeNode;
  LData: Integer;
begin
  if Assigned(tvMenu.Selected) then
  begin
    LNode := tvMenu.Selected;
    LData := Integer(LNode.Data);
    
    case LData of
      1: ShowDashboard;
      2: ShowServicios;
      3: ShowPlanificador;
      4: ShowAdminPanel;
      5: ShowReports;
      6: ShowSettings;
      7: Logout;
      21: ShowPlanificador; // Planificar
      22: ShowServicios; // Asignar
      41..44: ShowAdminPanel; // Admin submenus
    end;
  end;
end;

procedure TfrmMain.tmrNotificationsTimer(Sender: TObject);
begin
  UpdateNotificationsCount;
end;

procedure TfrmMain.ToggleSidebar;
begin
  FSidebarCollapsed := not FSidebarCollapsed;
  
  if FSidebarCollapsed then
  begin
    pnlSidebar.Width := 60;
    lblCompanyName.Visible := False;
    tvMenu.Visible := False;
    pnlUserInfo.Visible := False;
    btnToggleSidebar.Caption := '☰';
  end
  else
  begin
    pnlSidebar.Width := 250;
    lblCompanyName.Visible := True;
    tvMenu.Visible := True;
    pnlUserInfo.Visible := True;
    btnToggleSidebar.Caption := '◀';
  end;
end;

procedure TfrmMain.ShowFrame(FrameClass: TBaseFrameClass);
var
  LFrame: TBaseFrame;
begin
  HideCurrentFrame;
  
  LFrame := FrameClass.Create(Self);
  try
    LFrame.Parent := pnlContent;
    LFrame.Align := alClient;
    LFrame.Margins.Top := 0;
    LFrame.Margins.Bottom := 0;
    LFrame.Margins.Left := 0;
    LFrame.Margins.Right := 0;
    
    // Initialize frame with services
    LFrame.Initialize(
      FAuthService,
      FTranslationService,
      FThemeService,
      FNotificationService,
      FCurrentUser
    );
    
    LFrame.Visible := True;
    FCurrentFrame := LFrame;
  except
    LFrame.Free;
    raise;
  end;
end;

procedure TfrmMain.HideCurrentFrame;
begin
  if Assigned(FCurrentFrame) then
  begin
    FCurrentFrame.Visible := False;
    FreeAndNil(FCurrentFrame);
  end;
end;

procedure TfrmMain.ShowDashboard;
begin
  ShowFrame(TDashboardFrame);
end;

procedure TfrmMain.ShowServicios;
begin
  ShowFrame(TServiciosFrame);
end;

procedure TfrmMain.ShowPlanificador;
begin
  ShowFrame(TPlanificadorFrame);
end;

procedure TfrmMain.ShowAdminPanel;
begin
  if FCurrentUser.Rol = 'ADMIN' then
    ShowFrame(TAdminFrame)
  else
    ShowMessage(FTranslationService.Translate('ERROR_ACCESS_DENIED'));
end;

procedure TfrmMain.ShowReports;
begin
  ShowMessage(FTranslationService.Translate('MENU_REPORTES') + ' - ' + 
              FTranslationService.Translate('COMING_SOON'));
end;

procedure TfrmMain.ShowSettings;
begin
  ShowMessage(FTranslationService.Translate('MENU_CONFIGURACION') + ' - ' + 
              FTranslationService.Translate('COMING_SOON'));
end;

procedure TfrmMain.Logout;
begin
  // Confirm logout
  if MessageDlg(
    FTranslationService.Translate('CONFIRM_LOGOUT'),
    TMsgDlgType.mtConfirmation,
    [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo],
    procedure(const AResult: TModalResult)
    begin
      if AResult = mrYes then
      begin
        // Perform logout
        FAuthService.Logout(
          procedure(Success: Boolean)
          begin
            if Success then
            begin
              Application.Terminate;
            end;
          end
        );
      end;
    end
  ) then;
end;

procedure TfrmMain.UpdateNotificationsCount;
begin
  FNotificationService.GetUnreadCount(
    FCurrentUser.ID,
    procedure(Count: Integer)
    begin
      lblNotificationsCount.Caption := Count.ToString;
      lblNotificationsCount.Visible := Count > 0;
    end
  );
end;

procedure TfrmMain.HandleSessionExpired;
begin
  MessageDlg(
    FTranslationService.Translate('SESSION_EXPIRED'),
    TMsgDlgType.mtInformation,
    [TMsgDlgBtn.mbOK],
    procedure(const AResult: TModalResult)
    begin
      Application.Terminate;
    end
  );
end;

procedure TfrmMain.HandleUnauthorized;
begin
  MessageDlg(
    FTranslationService.Translate('UNAUTHORIZED'),
    TMsgDlgType.mtError,
    [TMsgDlgBtn.mbOK],
    procedure(const AResult: TModalResult)
    begin
      Application.Terminate;
    end
  );
end;

end.