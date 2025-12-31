pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Service

// Weather logic and caching with stable UI properties
Singleton {
  id: root

  property string cacheDir: Quickshell.env("XDG_CACHE_HOME") ? (Quickshell.env("XDG_CACHE_HOME") + "/quickshell/") : (Quickshell.env("HOME") + "/.cache/quickshell/")
  property string locationFile: cacheDir + "location.json"
  property int weatherUpdateFrequency: 30 * 60 // 30 minutes expressed in seconds
  property bool isFetchingWeather: false

  readonly property alias data: adapter // Used to access via LocationService.data.xxx from outside

  // Stable UI properties - only updated when location is fully resolved
  property bool coordinatesReady: false
  property string stableLatitude: ""
  property string stableLongitude: ""
  property string stableName: ""

  // Ensure cache directory exists
  Process {
      command: ["mkdir", "-p", root.cacheDir]
      running: true
  }

  FileView {
    id: locationFileView
    path: locationFile
    // printErrors: false
    onAdapterUpdated: saveTimer.start()
    onLoaded: {
      console.log("[Location] Loaded cached data");
      // Initialize stable properties on load
      if (adapter.latitude !== "" && adapter.longitude !== "" && adapter.weatherLastFetch > 0) {
        root.stableLatitude = adapter.latitude;
        root.stableLongitude = adapter.longitude;
        root.stableName = adapter.name || Service.SettingsService.locationName;
        root.coordinatesReady = true;
        console.info("[Location] Coordinates ready");
      }
      updateWeather();
    }
    // onLoadFailed: function (error) {
    //   updateWeather();
    // }

    JsonAdapter {
      id: adapter

      // Core data properties
      property string latitude: ""
      property string longitude: ""
      property string name: ""
      property double weatherLastFetch: 0
      property var weather: null
    }
  }

  // Helper property for UI components
  readonly property string displayCoordinates: {
    if (!root.coordinatesReady || root.stableLatitude === "" || root.stableLongitude === "") {
      return "";
    }
    const lat = parseFloat(root.stableLatitude).toFixed(4);
    const lon = parseFloat(root.stableLongitude).toFixed(4);
    return `${lat}, ${lon}`;
  }

  // Every 20s check if we need to fetch new weather
  Timer {
    id: updateTimer
    interval: 20 * 1000
    running: Service.SettingsService.weatherEnabled
    repeat: true
    onTriggered: {
      updateWeather();
    }
  }

  Timer {
    id: saveTimer
    running: false
    interval: 1000
    onTriggered: locationFileView.writeAdapter()
  }

  // --------------------------------
  function init() {
    console.info("[Location] Service started");
  }

  // --------------------------------
  function resetWeather() {
    console.info("[Location] Resetting weather data");

    // Mark as changing to prevent UI updates
    root.coordinatesReady = false;
    // Reset stable properties
    root.stableLatitude = "";
    root.stableLongitude = "";
    root.stableName = "";

    // Reset core data
    adapter.latitude = "";
    adapter.longitude = "";
    adapter.name = "";
    adapter.weatherLastFetch = 0;
    adapter.weather = null;

    // Try to fetch immediately
    updateWeather();
  }

  // --------------------------------
  function updateWeather() {
    if (!Service.SettingsService.weatherEnabled) {
      return;
    }

    if (isFetchingWeather) {
      console.warn("[Location] Weather is still fetching");
      return;
    }

    var now = Math.floor(Date.now() / 1000);

    if ((adapter.weatherLastFetch === 0) || (adapter.weather === null) || (adapter.latitude === "") || (adapter.longitude === "") || (adapter.name !== Service.SettingsService.locationName) || (now >= adapter.weatherLastFetch + weatherUpdateFrequency)) {
      getFreshWeather();
    }
  }

  // --------------------------------
  function getFreshWeather() {
    isFetchingWeather = true;

    // Check if location name has changed
    const locationChanged = adapter.name !== Service.SettingsService.locationName;
    if (locationChanged) {
      root.coordinatesReady = false;
      console.log("[Location] Location changed from", adapter.name, "to", Service.SettingsService.locationName);
    }

    if ((adapter.latitude === "") || (adapter.longitude === "") || locationChanged) {
      _geocodeLocation(Service.SettingsService.locationName, function (latitude, longitude, name, country) {
        console.log("[Location] Geocoded", Service.SettingsService.locationName, "to:", latitude, "/", longitude);

        // Save location name
        adapter.name = Service.SettingsService.locationName;

        // Save GPS coordinates
        adapter.latitude = latitude.toString();
        adapter.longitude = longitude.toString();

        root.stableName = `${name}, ${country}`;

        _fetchWeather(latitude, longitude, errorCallback);
      }, errorCallback);
    } else {
      _fetchWeather(adapter.latitude, adapter.longitude, errorCallback);
    }
  }

  // --------------------------------
  function _geocodeLocation(locationName, callback, errorCallback) {
    console.log("[Location] Geocoding location name");
    var geoUrl = "https://geocoding-api.open-meteo.com/v1/search?name=" + encodeURIComponent(locationName) + "&count=1&language=en&format=json";

    var xhr = new XMLHttpRequest();
    xhr.onreadystatechange = function () {
      if (xhr.readyState === XMLHttpRequest.DONE) {
        if (xhr.status === 200) {
          try {
            var response = JSON.parse(xhr.responseText);
            if (response.results && response.results.length > 0) {
              var geoData = response.results[0];
              callback(geoData.latitude, geoData.longitude, geoData.name, geoData.country);
            } else {
              errorCallback("Location", "could not resolve location name");
            }
          } catch (e) {
            errorCallback("Location", "Failed to parse geocoding data: " + e);
          }
        } else {
          errorCallback("Location", "Geocoding error: " + xhr.status);
        }
      }
    };
    xhr.open("GET", geoUrl);
    xhr.send();
  }

  // --------------------------------
  function _fetchWeather(latitude, longitude, errorCallback) {
    console.log("[Location] Fetching weather from api.open-meteo.com");
    var url = "https://api.open-meteo.com/v1/forecast?latitude=" + latitude + "&longitude=" + longitude + "&current_weather=true&current=relativehumidity_2m,surface_pressure&daily=temperature_2m_max,temperature_2m_min,weathercode,sunset,sunrise&timezone=auto";
    var xhr = new XMLHttpRequest();
    xhr.onreadystatechange = function () {
      if (xhr.readyState === XMLHttpRequest.DONE) {
        if (xhr.status === 200) {
          try {
            var weatherData = JSON.parse(xhr.responseText);
            //console.log(JSON.stringify(weatherData))

            // Save core data
            adapter.weather = weatherData;
            adapter.weatherLastFetch = Math.floor(Date.now() / 1000);

            // Update stable display values only when complete and successful
            root.stableLatitude = weatherData.latitude.toString();
            root.stableLongitude = weatherData.longitude.toString();
            root.coordinatesReady = true;

            isFetchingWeather = false;
            console.log("[Location] Cached weather to disk - stable coordinates updated");
            
            // Force save
            locationFileView.writeAdapter();
            
          } catch (e) {
            errorCallback("Location", "Failed to parse weather data");
          }
        } else {
          errorCallback("Location", "Weather fetch error: " + xhr.status);
        }
      }
    };
    xhr.open("GET", url);
    xhr.send();
  }

  // --------------------------------
  function errorCallback(module, message) {
    console.error("[" + module + "]", message);
    isFetchingWeather = false;
  }

  // --------------------------------
  function weatherSymbolFromCode(code) {
    if (code === 0)
      return "weather_sunny"; // Material Symbols name
    if (code === 1 || code === 2)
      return "partly_cloudy_day";
    if (code === 3)
      return "cloud";
    if (code >= 45 && code <= 48)
      return "foggy";
    if (code >= 51 && code <= 67)
      return "rainy";
    if (code >= 80 && code <= 82)
      return "rainy"; // showers
    if (code >= 71 && code <= 77)
      return "weather_snowy";
    if (code >= 85 && code <= 86)
      return "weather_snowy";
    if (code >= 95 && code <= 99)
      return "thunderstorm";
    return "cloud";
  }

  // --------------------------------
  function weatherDescriptionFromCode(code) {
    if (code === 0)
      return "Clear sky";
    if (code === 1)
      return "Mainly clear";
    if (code === 2)
      return "Partly cloudy";
    if (code === 3)
      return "Overcast";
    if (code === 45 || code === 48)
      return "Fog";
    if (code >= 51 && code <= 67)
      return "Drizzle";
    if (code >= 71 && code <= 77)
      return "Snow";
    if (code >= 80 && code <= 82)
      return "Rain showers";
    if (code >= 95 && code <= 99)
      return "Thunderstorm";
    return "Unknown";
  }

  // --------------------------------
  function celsiusToFahrenheit(celsius) {
    return 32 + celsius * 1.8;
  }
}
