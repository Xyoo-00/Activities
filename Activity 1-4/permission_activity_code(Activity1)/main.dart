import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const PermissionDemoApp());
}

class PermissionDemoApp extends StatelessWidget {
  const PermissionDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Permissions Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const PermissionScreen(),
    );
  }
}

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  // Variables to store permission status
  String cameraStatus = 'Checking...';
  String locationStatus = 'Checking...';
  String coordinates = 'Not available';

  // Colors for status display
  Color getStatusColor(String status) {
    if (status.toLowerCase().contains('granted')) {
      return Colors.green;
    } else if (status.toLowerCase().contains('denied')) {
      return Colors.red;
    } else {
      return Colors.orange;
    }
  }

  @override
  void initState() {
    super.initState();
    // Check permissions when app starts
    checkAllPermissions();
  }

  // Check current permission status
  Future<void> checkAllPermissions() async {
    final cameraPermission = await Permission.camera.status;
    final locationPermission = await Permission.location.status;

    setState(() {
      cameraStatus = getPermissionText(cameraPermission);
      locationStatus = getPermissionText(locationPermission);
    });
  }

  // Convert permission status to readable text
  String getPermissionText(PermissionStatus status) {
    // Remove "PermissionStatus." from the string
    final text = status.toString();
    if (text.contains('.')) {
      return text.split('.').last;
    }
    return text;
  }

  // Request camera permission
  Future<void> requestCameraPermission() async {
    print('Requesting camera permission...');

    // Step 1: Check current status
    var status = await Permission.camera.status;

    // Step 2: If not granted, request permission
    if (!status.isGranted) {
      status = await Permission.camera.request();
      print('User responded: $status');
    }

    // Step 3: Update UI
    setState(() {
      cameraStatus = getPermissionText(status);
    });

    // Step 4: Handle permanent denial
    if (status.isPermanentlyDenied) {
      showPermanentDenialDialog('camera');
    }
  }

  // Request location permission
  Future<void> requestLocationPermission() async {
    print('Requesting location permission...');

    // Request location permission
    final status = await Permission.location.request();
    print('Location permission status: $status');

    setState(() {
      locationStatus = getPermissionText(status);
      coordinates = 'Not available';
    });

    // If granted, get current location
    if (status.isGranted) {
      await getCurrentLocation();
    }

    // If permanently denied
    if (status.isPermanentlyDenied) {
      showPermanentDenialDialog('location');
    }
  }

  // Get current location coordinates
  Future<void> getCurrentLocation() async {
    try {
      print('Getting current location...');

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          coordinates = 'Location services are disabled';
        });
        return;
      }

      // Check location permission again
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          coordinates = 'Location permission denied';
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        coordinates = 'Latitude: ${position.latitude.toStringAsFixed(6)}\n'
            'Longitude: ${position.longitude.toStringAsFixed(6)}';
      });

      print('Got location: ${position.latitude}, ${position.longitude}');
    } catch (error) {
      print('Error getting location: $error');
      setState(() {
        coordinates = 'Error: $error';
      });
    }
  }

  // Show dialog when permission is permanently denied
  void showPermanentDenialDialog(String permissionType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: Text(
            '$permissionType permission has been permanently denied. '
            'Please enable it in the app settings.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Open app settings
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  // Open app settings
  void openSettings() {
    openAppSettings();
  }

  // Refresh all permissions
  Future<void> refreshPermissions() async {
    await checkAllPermissions();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Permissions refreshed'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permissions Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: refreshPermissions,
            tooltip: 'Refresh permissions',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: openSettings,
            tooltip: 'Open app settings',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // App Description
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📱 Permission Demo',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'This app demonstrates how to request and handle '
                        'camera and location permissions in Flutter.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Camera Permission Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.camera_alt,
                        size: 60,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Camera Permission',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Status:',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        cameraStatus,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: getStatusColor(cameraStatus),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Request Camera Permission'),
                        onPressed: requestCameraPermission,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Location Permission Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 60,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Location Permission',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Status:',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        locationStatus,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: getStatusColor(locationStatus),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (coordinates != 'Not available')
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            coordinates,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.location_on),
                        label: const Text('Request Location Permission'),
                        onPressed: requestLocationPermission,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Settings Button
              OutlinedButton.icon(
                icon: const Icon(Icons.settings),
                label: const Text('Open App Settings'),
                onPressed: openSettings,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
