program TransportPlannerBackend;

{$APPTYPE CONSOLE}
{$R *.res}

uses
  System.SysUtils,
  System.IOUtils,
  MVCFramework,
  MVCFramework.Commons,
  MVCFramework.Server,
  MVCFramework.Middleware.Authentication,
  MVCFramework.Middleware.CORS,
  MVCFramework.Middleware.Compression,
  MVCFramework.Middleware.Trace,
  MVCFramework.JWT,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.Stan.Error,
  FireDAC.UI.Intf,
  FireDAC.Phys.Intf,
  FireDAC.Stan.Def,
  FireDAC.Stan.Pool,
  FireDAC.Stan.Async,
  FireDAC.Phys,
  FireDAC.Phys.MySQL,
  FireDAC.Phys.MySQLDef,
  FireDAC.VCLUI.Wait,
  FireDAC.Comp.Client,
  MyDAC.Data.DBMySQL,
  MyAccess,
  MainControllerU in 'Controllers\MainControllerU.pas',
  AuthControllerU in 'Controllers\AuthControllerU.pas',
  ServiciosControllerU in 'Controllers\ServiciosControllerU.pas',
  ChoferesControllerU in 'Controllers\ChoferesControllerU.pas',
  AdminControllerU in 'Controllers\AdminControllerU.pas',
  EntitiesU in 'Entities\EntitiesU.pas',
  ServicesU in 'Services\ServicesU.pas',
  AuthServiceU in 'Services\AuthServiceU.pas',
  ServiciosServiceU in 'Services\ServiciosServiceU.pas',
  DataModuleU in 'Data\DataModuleU.pas',
  CommonsU in 'Commons\CommonsU.pas',
  JWTServiceU in 'Services\JWTServiceU.pas',
  NotificationServiceU in 'Services\NotificationServiceU.pas',
  CacheServiceU in 'Services\CacheServiceU.pas',
  AuditServiceU in 'Services\AuditServiceU.pas';

var
  lServer: TMVCServer;
  lConfig: TMVCConfig;
  lPort: Integer;

begin
  try
    // Configuración del servidor
    lPort := StrToIntDef(GetEnvironmentVariable('SERVER_PORT'), '8080');
    
    lConfig := TMVCConfig.Create;
    try
      lConfig.SetValue('server_port', lPort);
      lConfig.SetValue('document_root', ExtractFilePath(ParamStr(0)) + 'www');
      lConfig.SetValue('jwt_secret', GetEnvironmentVariable('JWT_SECRET'));
      lConfig.SetValue('jwt_expiration_seconds', '3600'); // 1 hora
      lConfig.SetValue('jwt_refresh_expiration_seconds', '86400'); // 24 horas
      lConfig.SetValue('default_content_type', TMVCConstants.DEFAULT_CONTENT_TYPE);
      lConfig.SetValue('max_entities_record_count', '1000');
      lConfig.SetValue('middleware_analytics_enabled', 'true');
      lConfig.SetValue('middleware_analytics_subscribers', 'TMVCAnalyticsMemorySubscriber');
      lConfig.SetValue('enable_server_push', 'true');
      lConfig.SetValue('server_push_keep_alive_seconds', '30');
      lConfig.SetValue('log_level', 'INFO');
      lConfig.SetValue('log_filename', 'transportplanner.log');
      
      // Configuración de la base de datos
      lConfig.SetValue('db_server', GetEnvironmentVariable('DB_SERVER'));
      lConfig.SetValue('db_port', GetEnvironmentVariable('DB_PORT'));
      lConfig.SetValue('db_database', GetEnvironmentVariable('DB_DATABASE'));
      lConfig.SetValue('db_username', GetEnvironmentVariable('DB_USERNAME'));
      lConfig.SetValue('db_password', GetEnvironmentVariable('DB_PASSWORD'));
      
      // Crear servidor
      lServer := TMVCServer.Create(lPort, lConfig);
      try
        // Configurar middleware
        lServer.AddMiddleware(TMVCCORSMiddleware.Create(
          procedure(const CORS: TMVCCORSConfig)
          begin
            CORS
              .AddDefaultOrigin
              .AddOrigin('http://localhost:3000')
              .AddOrigin('http://localhost:8080')
              .AllowCredentials(True)
              .ExposeHeaders(['X-Custom-Header', 'X-Another-Custom-Header'])
              .MaxAge(86400);
          end));
        
        lServer.AddMiddleware(TMVCCompressionMiddleware.Create);
        lServer.AddMiddleware(TMVCTraceMiddleware.Create);
        
        // Middleware de autenticación JWT
        lServer.AddMiddleware(TMVCJWTAuthenticationMiddleware.Create(
          lConfig.Value['jwt_secret'],
          StrToInt(lConfig.Value['jwt_expiration_seconds']),
          StrToInt(lConfig.Value['jwt_refresh_expiration_seconds'])
        ));
        
        // Registrar controladores
        lServer.AddController(TMainController);
        lServer.AddController(TAuthController);
        lServer.AddController(TServiciosController);
        lServer.AddController(TChoferesController);
        lServer.AddController(TAdminController);
        
        // Iniciar servidor
        Writeln('========================================');
        Writeln('Transport Planner Backend Server');
        Writeln('========================================');
        Writeln('Port: ' + lPort.ToString);
        Writeln('Database: ' + lConfig.Value['db_database']);
        Writeln('Environment: ' + GetEnvironmentVariable('ENVIRONMENT'));
        Writeln('========================================');
        Writeln('Server started. Press Ctrl+C to stop.');
        Writeln('========================================');
        
        lServer.Start;
        
        // Mantener servidor activo
        Readln;
        
      finally
        lServer.Free;
      end;
    finally
      lConfig.Free;
    end;
  except
    on E: Exception do
    begin
      Writeln(E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;
end.