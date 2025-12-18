unit MapService;

interface

uses
  System.SysUtils, System.Classes, JS, Web, WEBLib.Graphics, WEBLib.Controls,
  WEBLib.Forms, WEBLib.Dialogs, WEBLib.StdCtrls, WEBLib.JSON;

type
  TMapService = class
  private
    FMapContainer: TWebHTMLDiv;
    FMap: TJSObject;
    FMarkers: TJSArray;
    FRoutes: TJSArray;
    FShowTraffic: Boolean;
    FShowRoutes: Boolean;
    FShowVehicles: Boolean;
    FVehicleMarkers: TJSArray;
    procedure InitializeMap;
    procedure ClearMarkers;
    procedure ClearRoutes;
    procedure ClearVehicleMarkers;
    procedure AddServiceMarker(Lat, Lng: Double; const Title, Info: string; ServiceId: Integer);
    procedure AddVehicleMarker(Lat, Lng: Double; const Matricula, Conductor: string);
    procedure DrawRoute(const Origin, Destination: string);
  public
    constructor Create(MapContainer: TWebHTMLDiv);
    destructor Destroy; override;
    procedure LoadServiceLocations(Locations: TJSONArray);
    procedure LoadVehicleLocations(Locations: TJSONArray);
    procedure CenterMap;
    procedure CenterOnService(ServiceId: Integer);
    procedure CenterOnVehicle(const Matricula: string);
    procedure ToggleTraffic;
    procedure ToggleRoutes;
    procedure ToggleVehicles;
    procedure UpdateServiceLocation(ServiceId: Integer; Lat, Lng: Double);
    procedure UpdateVehicleLocation(const Matricula: string; Lat, Lng: Double);
    procedure ShowRoute(const OriginAddress, DestinationAddress: string);
    procedure OptimizeRoute(ServiceIds: TJSArray);
    procedure Refresh;
  end;

implementation

uses WEBLib.WebTools;

constructor TMapService.Create(MapContainer: TWebHTMLDiv);
begin
  inherited Create;
  FMapContainer := MapContainer;
  FMarkers := TJSArray.new;
  FRoutes := TJSArray.new;
  FVehicleMarkers := TJSArray.new;
  FShowTraffic := False;
  FShowRoutes := True;
  FShowVehicles := True;
  InitializeMap;
end;

destructor TMapService.Destroy;
begin
  ClearMarkers;
  ClearRoutes;
  ClearVehicleMarkers;
  inherited Destroy;
end;

procedure TMapService.InitializeMap;
var
  LScript: TJSHTMLScriptElement;
begin
  // Cargar la API de Google Maps si no está cargada
  if not Assigned(FMap) then
  begin
    LScript := TJSHTMLScriptElement(Document.CreateElement('script'));
    LScript.src := 'https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY&callback=initMap';
    LScript.async_ := True;
    Document.Head.AppendChild(LScript);
    
    // Esperar a que la API se cargue
    asm
      window.initMap = function() {
        var mapOptions = {
          center: { lat: 40.416775, lng: -3.703790 }, // Madrid
          zoom: 10,
          mapTypeId: google.maps.MapTypeId.ROADMAP
        };
        
        this.FMap = new google.maps.Map(@FMapContainer.Handle, mapOptions);
        
        // Agregar controles de tráfico
        var trafficLayer = new google.maps.TrafficLayer();
        trafficLayer.setMap(this.FShowTraffic ? this.FMap : null);
      }
    end;
  end;
end;

procedure TMapService.LoadServiceLocations(Locations: TJSONArray);
var
  I: Integer;
  LLocation: TJSONObject;
  LLat, LLng: Double;
  LTitle, LInfo: string;
  LServiceId: Integer;
begin
  ClearMarkers;
  
  for I := 0 to Locations.Count - 1 do
  begin
    LLocation := TJSONObject(Locations.Items[I]);
    
    try
      LLat := LLocation.Get('lat', 0.0);
      LLng := LLocation.Get('lng', 0.0);
      LTitle := LLocation.Get('titulo', '');
      LInfo := LLocation.Get('info', '');
      LServiceId := LLocation.Get('id', 0);
      
      if (LLat <> 0.0) and (LLng <> 0.0) then
        AddServiceMarker(LLat, LLng, LTitle, LInfo, LServiceId);
        
    except
      on E: Exception do
        Console.Log('Error adding marker: ' + E.Message);
    end;
  end;
end;

procedure TMapService.LoadVehicleLocations(Locations: TJSONArray);
var
  I: Integer;
  LLocation: TJSONObject;
  LLat, LLng: Double;
  LMatricula, LConductor: string;
begin
  ClearVehicleMarkers;
  
  if not FShowVehicles then Exit;
  
  for I := 0 to Locations.Count - 1 do
  begin
    LLocation := TJSONObject(Locations.Items[I]);
    
    try
      LLat := LLocation.Get('lat', 0.0);
      LLng := LLocation.Get('lng', 0.0);
      LMatricula := LLocation.Get('matricula', '');
      LConductor := LLocation.Get('conductor', '');
      
      if (LLat <> 0.0) and (LLng <> 0.0) and (LMatricula <> '') then
        AddVehicleMarker(LLat, LLng, LMatricula, LConductor);
        
    except
      on E: Exception do
        Console.Log('Error adding vehicle marker: ' + E.Message);
    end;
  end;
end;

procedure TMapService.AddServiceMarker(Lat, Lng: Double; const Title, Info: string; ServiceId: Integer);
var
  LMarker: TJSObject;
  LInfoWindow: TJSObject;
begin
  asm
    var marker = new google.maps.Marker({
      position: { lat: @Lat, lng: @Lng },
      map: this.FMap,
      title: @Title,
      icon: {
        url: 'http://maps.google.com/mapfiles/ms/icons/blue-dot.png',
        scaledSize: new google.maps.Size(32, 32)
      }
    });
    
    var infoWindow = new google.maps.InfoWindow({
      content: '<div><h3>' + @Title + '</h3><p>' + @Info + '</p></div>'
    });
    
    marker.addListener('click', function() {
      infoWindow.open(this.FMap, marker);
    });
    
    @LMarker := marker;
    @LInfoWindow := infoWindow;
  end;
  
  // Agregar a la lista de marcadores
  FMarkers.push(LMarker);
end;

procedure TMapService.AddVehicleMarker(Lat, Lng: Double; const Matricula, Conductor: string);
var
  LMarker: TJSObject;
  LInfoWindow: TJSObject;
begin
  asm
    var marker = new google.maps.Marker({
      position: { lat: @Lat, lng: @Lng },
      map: this.FShowVehicles ? this.FMap : null,
      title: @Matricula,
      icon: {
        url: 'http://maps.google.com/mapfiles/ms/icons/green-dot.png',
        scaledSize: new google.maps.Size(32, 32)
      }
    });
    
    var infoWindow = new google.maps.InfoWindow({
      content: '<div><h3>Vehículo: ' + @Matricula + '</h3><p>Conductor: ' + @Conductor + '</p></div>'
    });
    
    marker.addListener('click', function() {
      infoWindow.open(this.FMap, marker);
    });
    
    @LMarker := marker;
    @LInfoWindow := infoWindow;
  end;
  
  // Agregar a la lista de marcadores de vehículos
  FVehicleMarkers.push(LMarker);
end;

procedure TMapService.DrawRoute(const Origin, Destination: string);
var
  LDirectionsService: TJSObject;
  LDirectionsRenderer: TJSObject;
begin
  if not FShowRoutes then Exit;
  
  asm
    var directionsService = new google.maps.DirectionsService();
    var directionsRenderer = new google.maps.DirectionsRenderer({
      map: this.FMap,
      suppressMarkers: true,
      polylineOptions: {
        strokeColor: '#FF0000',
        strokeWeight: 3,
        strokeOpacity: 0.8
      }
    });
    
    var request = {
      origin: @Origin,
      destination: @Destination,
      travelMode: google.maps.TravelMode.DRIVING,
      optimizeWaypoints: true
    };
    
    var self = this;
    directionsService.route(request, function(result, status) {
      if (status === 'OK') {
        directionsRenderer.setDirections(result);
        self.FRoutes.push(directionsRenderer);
      }
    });
    
    @LDirectionsService := directionsService;
    @LDirectionsRenderer := directionsRenderer;
  end;
end;

procedure TMapService.ClearMarkers;
var
  I: Integer;
begin
  for I := 0 to FMarkers.length - 1 do
  begin
    asm
      @FMarkers[@I].setMap(null);
    end;
  end;
  FMarkers := TJSArray.new;
end;

procedure TMapService.ClearRoutes;
var
  I: Integer;
begin
  for I := 0 to FRoutes.length - 1 do
  begin
    asm
      @FRoutes[@I].setMap(null);
    end;
  end;
  FRoutes := TJSArray.new;
end;

procedure TMapService.ClearVehicleMarkers;
var
  I: Integer;
begin
  for I := 0 to FVehicleMarkers.length - 1 do
  begin
    asm
      @FVehicleMarkers[@I].setMap(null);
    end;
  end;
  FVehicleMarkers := TJSArray.new;
end;

procedure TMapService.CenterMap;
begin
  asm
    if (this.FMap) {
      this.FMap.setCenter({ lat: 40.416775, lng: -3.703790 });
      this.FMap.setZoom(10);
    }
  end;
end;

procedure TMapService.CenterOnService(ServiceId: Integer);
begin
  // Buscar el marcador del servicio y centrar el mapa
  asm
    // Implementar búsqueda del marcador por ServiceId
    // y centrar el mapa en esa posición
  end;
end;

procedure TMapService.CenterOnVehicle(const Matricula: string);
begin
  // Buscar el marcador del vehículo y centrar el mapa
  asm
    // Implementar búsqueda del marcador por matrícula
    // y centrar el mapa en esa posición
  end;
end;

procedure TMapService.ToggleTraffic;
begin
  FShowTraffic := not FShowTraffic;
  
  asm
    if (this.FMap) {
      var trafficLayer = new google.maps.TrafficLayer();
      if (@FShowTraffic) {
        trafficLayer.setMap(this.FMap);
      } else {
        trafficLayer.setMap(null);
      }
    }
  end;
end;

procedure TMapService.ToggleRoutes;
begin
  FShowRoutes := not FShowRoutes;
  
  // Mostrar/ocultar todas las rutas
  asm
    for (var i = 0; i < this.FRoutes.length; i++) {
      if (@FShowRoutes) {
        @this.FRoutes[@i].setMap(this.FMap);
      } else {
        @this.FRoutes[@i].setMap(null);
      }
    }
  end;
end;

procedure TMapService.ToggleVehicles;
begin
  FShowVehicles := not FShowVehicles;
  
  // Mostrar/ocultar todos los marcadores de vehículos
  asm
    for (var i = 0; i < this.FVehicleMarkers.length; i++) {
      if (@FShowVehicles) {
        @this.FVehicleMarkers[@i].setMap(this.FMap);
      } else {
        @this.FVehicleMarkers[@i].setMap(null);
      }
    }
  end;
end;

procedure TMapService.UpdateServiceLocation(ServiceId: Integer; Lat, Lng: Double);
begin
  // Actualizar la ubicación de un servicio específico
  asm
    // Buscar el marcador por ServiceId y actualizar su posición
  end;
end;

procedure TMapService.UpdateVehicleLocation(const Matricula: string; Lat, Lng: Double);
begin
  // Actualizar la ubicación de un vehículo específico
  asm
    // Buscar el marcador por matrícula y actualizar su posición
  end;
end;

procedure TMapService.ShowRoute(const OriginAddress, DestinationAddress: string);
begin
  DrawRoute(OriginAddress, DestinationAddress);
end;

procedure TMapService.OptimizeRoute(ServiceIds: TJSArray);
var
  LWaypoints: TJSArray;
  I: Integer;
begin
  // Optimizar ruta para múltiples servicios
  LWaypoints := TJSArray.new;
  
  for I := 0 to ServiceIds.length - 1 do
  begin
    // Agregar puntos intermedios
    asm
      LWaypoints.push({
        location: { lat: 0, lng: 0 }, // Obtener coordenadas del servicio
        stopover: true
      });
    end;
  end;
  
  // Implementar optimización de ruta con waypoints
  asm
    var directionsService = new google.maps.DirectionsService();
    var request = {
      origin: @OriginAddress,
      destination: @DestinationAddress,
      waypoints: @LWaypoints,
      optimizeWaypoints: true,
      travelMode: google.maps.TravelMode.DRIVING
    };
    
    directionsService.route(request, function(result, status) {
      if (status === 'OK') {
        // Mostrar ruta optimizada
      }
    });
  end;
end;

procedure TMapService.Refresh;
begin
  // Refrescar el mapa
  asm
    if (this.FMap) {
      google.maps.event.trigger(this.FMap, 'resize');
    }
  end;
end;

end.