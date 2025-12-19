import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Motion & Location Lab',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: SimpleLabScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SimpleLabScreen extends StatefulWidget {
  @override
  _SimpleLabScreenState createState() => _SimpleLabScreenState();
}

class _SimpleLabScreenState extends State<SimpleLabScreen> {
  // Motion variables
  double _accelMagnitude = 0.0;
  double _pitch = 0.0;
  double _roll = 0.0;
  bool _isMoving = false;
  int _stepCount = 0;
  bool _motionTracking = false;

  // Location variables
  Position? _currentPosition;
  String _locationStatus = "Tap 'Start Location'";
  bool _locationTracking = false;

  // Sensors
  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription<Position>? _positionSub;

  // Map
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _positionSub?.cancel();
    super.dispose();
  }

  // =================== MOTION FUNCTIONS ===================

  void startMotionTracking() async {
    // Request sensor permission
    await Permission.sensors.request();

    setState(() {
      _motionTracking = true;
      _stepCount = 0;
    });

    DateTime? lastTime;
    double lastVerticalAccel = 0.0;
    bool wasGoingUp = false;

    // Accelerometer
    _accelSub = accelerometerEvents.listen((AccelerometerEvent event) {
      final magnitude =
          sqrt(event.x * event.x + event.y * event.y + event.z * event.z);

      // Step detection (simple)
      if (lastVerticalAccel != 0.0) {
        if (wasGoingUp && event.z < lastVerticalAccel && event.z < -1.2) {
          setState(() => _stepCount++);
          wasGoingUp = false;
        } else if (!wasGoingUp &&
            event.z > lastVerticalAccel &&
            event.z > 1.2) {
          wasGoingUp = true;
        }
      }
      lastVerticalAccel = event.z;

      // Calculate pitch and roll from accelerometer
      final pitch =
          atan2(-event.x, sqrt(event.y * event.y + event.z * event.z));
      final roll = atan2(event.y, event.z);

      setState(() {
        _accelMagnitude = magnitude;
        _isMoving = magnitude > 11.0; // Threshold for movement
        _pitch = pitch;
        _roll = roll;
      });
    });

    // Gyroscope for better orientation
    _gyroSub = gyroscopeEvents.listen((GyroscopeEvent event) {
      final now = DateTime.now();
      if (lastTime == null) lastTime = now;

      final dt = now.difference(lastTime!).inMilliseconds / 1000.0;
      lastTime = now;

      // Simple complementary filter
      setState(() {
        _pitch = 0.98 * (_pitch + event.x * dt) + 0.02 * _pitch;
        _roll = 0.98 * (_roll + event.y * dt) + 0.02 * _roll;
      });
    });
  }

  void stopMotionTracking() {
    setState(() => _motionTracking = false);
    _accelSub?.cancel();
    _gyroSub?.cancel();
  }

  // =================== LOCATION FUNCTIONS ===================

  void startLocationTracking() async {
    // Request location permission
    var status = await Permission.location.request();

    if (status.isGranted) {
      setState(() {
        _locationTracking = true;
        _locationStatus = "Getting location...";
      });

      // Get initial position
      try {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
        );

        setState(() {
          _currentPosition = position;
          _locationStatus = "Tracking active";
        });

        // Update map marker
        _updateMarker(position);

        // Listen to position updates
        _positionSub = Geolocator.getPositionStream(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 10, // meters
          ),
        ).listen((Position position) {
          setState(() {
            _currentPosition = position;
          });
          _updateMarker(position);

          // Check geofence (simple)
          _checkGeofence(position);
        });
      } catch (e) {
        setState(() => _locationStatus = "Error: $e");
      }
    } else {
      setState(() => _locationStatus = "Permission denied");
    }
  }

  void stopLocationTracking() {
    setState(() {
      _locationTracking = false;
      _locationStatus = "Stopped";
    });
    _positionSub?.cancel();
  }

  void _updateMarker(Position position) {
    final marker = Marker(
      markerId: MarkerId('current_location'),
      position: LatLng(position.latitude, position.longitude),
      infoWindow: InfoWindow(
        title: 'Your Location',
        snippet: 'Accuracy: ${position.accuracy?.toStringAsFixed(1)}m',
      ),
    );

    setState(() {
      _markers.clear();
      _markers.add(marker);
    });

    // Move camera
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(position.latitude, position.longitude),
        15.0,
      ),
    );
  }

  void _checkGeofence(Position position) {
    // Example geofence: Duke University coordinates
    const double dukeLat = 36.0014;
    const double dukeLng = -78.9382;
    const double radius = 100.0; // meters

    double distance = Geolocator.distanceBetween(
      dukeLat,
      dukeLng,
      position.latitude,
      position.longitude,
    );

    if (distance < radius) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '📍 You entered Duke area (${distance.toStringAsFixed(0)}m away)'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // =================== UI ===================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Simple Motion & Location Lab'),
        backgroundColor: Colors.blue[700],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // MOTION SECTION
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.directions_run, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Motion Tracking',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Motion data display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            Text('Acceleration',
                                style: TextStyle(color: Colors.grey)),
                            Text('${_accelMagnitude.toStringAsFixed(2)} m/s²',
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Steps', style: TextStyle(color: Colors.grey)),
                            Text('$_stepCount',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green)),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Status',
                                style: TextStyle(color: Colors.grey)),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: _isMoving
                                    ? Colors.green[100]
                                    : Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _isMoving ? 'MOVING' : 'STILL',
                                style: TextStyle(
                                  color: _isMoving
                                      ? Colors.green[800]
                                      : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Orientation indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildAngleIndicator('Pitch', _pitch),
                        _buildAngleIndicator('Roll', _roll),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Control buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _motionTracking
                              ? stopMotionTracking
                              : startMotionTracking,
                          icon: Icon(
                              _motionTracking ? Icons.stop : Icons.play_arrow),
                          label: Text(
                              _motionTracking ? 'Stop Motion' : 'Start Motion'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                _motionTracking ? Colors.red : Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () => setState(() => _stepCount = 0),
                          child: Text('Reset Steps'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // LOCATION SECTION
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Location Tracking',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 16),

                    // Location status
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _locationTracking
                            ? Colors.green[50]
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(_locationStatus,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 8),
                          if (_currentPosition != null) ...[
                            Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Latitude',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                    Text(_currentPosition!.latitude
                                        .toStringAsFixed(6)),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Longitude',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                    Text(_currentPosition!.longitude
                                        .toStringAsFixed(6)),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Accuracy',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                    Text(
                                        '${_currentPosition!.accuracy?.toStringAsFixed(1) ?? 'N/A'} m'),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    SizedBox(height: 16),

                    // Location buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _locationTracking
                              ? stopLocationTracking
                              : startLocationTracking,
                          icon: Icon(_locationTracking
                              ? Icons.location_off
                              : Icons.location_on),
                          label: Text(_locationTracking
                              ? 'Stop Location'
                              : 'Start Location'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _locationTracking
                                ? Colors.orange
                                : Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // MAP SECTION (only show when we have location)
            if (_currentPosition != null) ...[
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text('Location Map',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                _currentPosition!.latitude,
                                _currentPosition!.longitude,
                              ),
                              zoom: 15.0,
                            ),
                            markers: _markers,
                            onMapCreated: (controller) {
                              _mapController = controller;
                            },
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text('Tap location button on map to center',
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],

            SizedBox(height: 20),

            // INFO SECTION
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ℹ️ Lab Info',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Text('• Motion: Detects movement using accelerometer'),
                    Text('• Steps: Counts steps using vertical acceleration'),
                    Text('• Location: Shows GPS position on map'),
                    Text('• Geofence: Alerts when near Duke University'),
                    SizedBox(height: 10),
                    Text('⚠️ Run on a real device for accurate sensors',
                        style: TextStyle(color: Colors.orange, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAngleIndicator(String label, double angle) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey)),
        SizedBox(height: 4),
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blue, width: 2),
          ),
          child: Center(
            child: Transform.rotate(
              angle: angle,
              child: Icon(Icons.arrow_upward, size: 30, color: Colors.blue),
            ),
          ),
        ),
        SizedBox(height: 4),
        Text('${(angle * 180 / pi).toStringAsFixed(1)}°',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
