program TransportPlanner;

uses
  System.StartUpCopy,
  Forms,
  WEBLib.Forms,
  MainForm in 'MainForm.pas' {frmMain},
  LoginForm in 'Forms\LoginForm.pas' {frmLogin},
  DashboardForm in 'Forms\DashboardForm.pas' {frmDashboard},
  ServiciosForm in 'Forms\ServiciosForm.pas' {frmServicios},
  AdminForm in 'Forms\AdminForm.pas' {frmAdmin},
  PlanificadorForm in 'Forms\PlanificadorForm.pas' {frmPlanificador},
  BaseFrame in 'Components\BaseFrame.pas' {BaseFrame: TWebFrame},
  TranslationService in 'Services\TranslationService.pas',
  AuthService in 'Services\AuthService.pas',
  NotificationService in 'Services\NotificationService.pas',
  MapService in 'Services\MapService.pas',
  DialogUsuario in 'Dialogs\DialogUsuario.pas' {frmDialogUsuario};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.s\BaseFrame.pas',
  ServiciosGrid in 'Components\ServiciosGrid.pas',
  DashboardCards in 'Components\DashboardCards.pas',
  UserProfile in 'Components\UserProfile.pas',
  
  // Models
  UserModel in 'Models\UserModel.pas',
  ServicioModel in 'Models\ServicioModel.pas',
  
  // Utils
  DateUtils in 'Utils\DateUtils.pas',
  StringUtils in 'Utils\StringUtils.pas',
  ValidationUtils in 'Utils\ValidationUtils.pas',
  
  // External libraries
  WEBLib.REST,
  WEBLib.JSON,
  WEBLib.Graphics,
  WEBLib.Controls,
  WEBLib.Dialogs,
  WEBLib.ExtCtrls,
  WEBLib.StdCtrls,
  WEBLib.ComCtrls,
  WEBLib.DBGrid,
  WEBLib.DBCtrls,
  WEBLib.DB,
  WEBLib.MemDataset,
  WEBLib.LeafletMaps,
  WEBLib.Charts,
  WEBLib.Gauge,
  WEBLib.Crypto;

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  
  // Configurar aplicación
  Application.Title := 'Transport Planner';
  Application.DefaultFont.Name := 'Segoe UI';
  Application.DefaultFont.Size := 14;
  
  // Crear formulario principal
  Application.CreateForm(TfrmMain, frmMain);
  
  Application.Run;
end.