import 'package:flutter/material.dart';

// Simple battery level simulator - single file solution
class BatteryLevelSimulator {
  static int getSimulatedBatteryLevel() {
    // Simulate different battery levels based on time
    final now = DateTime.now();
    final minute = now.minute;

    if (minute < 15) return 85; // High
    if (minute < 30) return 45; // Medium
    if (minute < 45) return 20; // Low
    return 10; // Very low
  }

  static String getBatteryStatus(int level) {
    if (level > 70) return '🔋 High Battery';
    if (level > 30) return '⚡ Medium Battery';
    if (level > 15) return '⚠️ Low Battery';
    return '🪫 Critical Battery';
  }

  static Color getBatteryColor(int level) {
    if (level > 70) return Colors.green;
    if (level > 30) return Colors.orange;
    return Colors.red;
  }
}

void main() {
  runApp(const BatteryDemoApp());
}

class BatteryDemoApp extends StatefulWidget {
  const BatteryDemoApp({super.key});

  @override
  State<BatteryDemoApp> createState() => _BatteryDemoAppState();
}

class _BatteryDemoAppState extends State<BatteryDemoApp> {
  int? batteryLevel;
  bool isDraining = false;
  bool isCharging = false;

  void _checkBattery() {
    setState(() {
      batteryLevel = BatteryLevelSimulator.getSimulatedBatteryLevel();
    });
  }

  void _simulateDrain() {
    if (isDraining) {
      setState(() {
        isDraining = false;
      });
      return;
    }

    setState(() {
      isDraining = true;
      isCharging = false;
      batteryLevel = 100;
    });

    _drainBattery();
  }

  void _simulateCharge() {
    if (isCharging) {
      setState(() {
        isCharging = false;
      });
      return;
    }

    setState(() {
      isCharging = true;
      isDraining = false;
      batteryLevel = 0;
    });

    _chargeBattery();
  }

  void _drainBattery() async {
    while (isDraining && batteryLevel! > 0) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (!isDraining) break;

      setState(() {
        batteryLevel = batteryLevel! - 1;
      });
    }

    if (isDraining) {
      setState(() {
        isDraining = false;
      });
    }
  }

  void _chargeBattery() async {
    while (isCharging && batteryLevel! < 100) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!isCharging) break;

      setState(() {
        batteryLevel = batteryLevel! + 1;
      });
    }

    if (isCharging) {
      setState(() {
        isCharging = false;
      });
    }
  }

  Widget _buildBatteryIcon(double size) {
    final level = batteryLevel ?? 0;
    final color = BatteryLevelSimulator.getBatteryColor(level);

    return Container(
      width: size,
      height: size * 0.5,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade700, width: 3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          // Battery fill
          Container(
            width: (level / 100) * (size - 6),
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          // Battery percentage
          Center(
            child: Text(
              '$level%',
              style: TextStyle(
                fontSize: size * 0.2,
                fontWeight: FontWeight.bold,
                color: level > 40 ? Colors.black : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = batteryLevel ?? 0;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Battery Simulator'),
          centerTitle: true,
          elevation: 2,
        ),
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Battery visualization
                _buildBatteryIcon(200),

                // Battery tip
                Container(
                  width: 40,
                  height: 15,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade700,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(4),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Battery status
                Text(
                  batteryLevel != null
                      ? BatteryLevelSimulator.getBatteryStatus(level)
                      : 'Tap "Check Battery"',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color:
                        batteryLevel != null
                            ? BatteryLevelSimulator.getBatteryColor(level)
                            : Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                // Battery level text
                Text(
                  batteryLevel != null
                      ? 'Current level: $level%'
                      : 'Simulated battery data for UI testing',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),

                const SizedBox(height: 40),

                // Control buttons
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _checkBattery,
                      icon: const Icon(Icons.battery_std),
                      label: const Text('Check Battery'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: _simulateDrain,
                      icon: Icon(isDraining ? Icons.stop : Icons.battery_alert),
                      label: Text(isDraining ? 'Stop Drain' : 'Simulate Drain'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isDraining ? Colors.red : Colors.orange,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: _simulateCharge,
                      icon: Icon(
                        isCharging ? Icons.stop : Icons.battery_charging_full,
                      ),
                      label: Text(
                        isCharging ? 'Stop Charge' : 'Simulate Charge',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isCharging ? Colors.green : Colors.blue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Information panel
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue),
                          SizedBox(width: 12),
                          Text(
                            'About This Simulator',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'This is a single-file Flutter app that simulates battery behavior for UI/UX testing.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Real battery APIs require platform-specific implementations.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),

                      const SizedBox(height: 16),

                      // Napoli reflection
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Column(
                          children: [
                            Text(
                              '🔄 Napoli Ethical Consideration:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Avoid degrading app functionality based on battery level. '
                              'Low-battery users should still access essential features.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Battery level indicators
                if (batteryLevel != null) ...[
                  const Divider(),
                  const Text(
                    'Battery Level Indicators:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildStatusIndicator('High', Colors.green, level > 70),
                      _buildStatusIndicator(
                        'Medium',
                        Colors.orange,
                        level > 30 && level <= 70,
                      ),
                      _buildStatusIndicator('Low', Colors.red, level <= 30),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),

        // Floating action button for quick check
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _checkBattery,
          icon: const Icon(Icons.battery_unknown),
          label: const Text('Check'),
          backgroundColor: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(String label, Color color, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.2) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? color : Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? color : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
