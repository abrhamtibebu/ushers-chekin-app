import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:usher_checkin_app/providers/checkin_provider.dart';
import 'package:usher_checkin_app/providers/event_provider.dart';
import 'package:usher_checkin_app/models/event.dart';
import 'package:usher_checkin_app/services/storage_service.dart';
import 'package:usher_checkin_app/widgets/check_in_result_widget.dart';
import 'package:usher_checkin_app/widgets/scan_overlay_widget.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  late MobileScannerController _controller;
  late AudioPlayer _audioPlayer;
  
  bool _isScanning = true;
  String? _lastScannedCode;
  DateTime? _lastScanTime;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  Event? _selectedEvent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeScanner();
    _loadSettings();
    _loadSelectedEvent();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _controller.start();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        _controller.stop();
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _initializeScanner() {
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    _audioPlayer = AudioPlayer();
  }

  Future<void> _loadSettings() async {
    final soundEnabled = await StorageService.getSoundEnabled();
    final vibrationEnabled = await StorageService.getVibrationEnabled();
    
    setState(() {
      _soundEnabled = soundEnabled;
      _vibrationEnabled = vibrationEnabled;
    });
  }

  Future<void> _loadSelectedEvent() async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    final selectedEventId = await StorageService.getSelectedEvent();
    
    if (selectedEventId != null) {
      final event = eventProvider.events.firstWhere(
        (e) => e.id == selectedEventId,
        orElse: () => eventProvider.events.isNotEmpty ? eventProvider.events.first : null,
      );
      
      setState(() {
        _selectedEvent = event;
      });
    } else if (eventProvider.events.isNotEmpty) {
      setState(() {
        _selectedEvent = eventProvider.events.first;
      });
      await StorageService.setSelectedEvent(_selectedEvent!.id);
    }
  }

  Future<void> _handleScan(BarcodeCapture capture) async {
    if (!_isScanning || _selectedEvent == null) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? qrData = barcodes.first.rawValue;
    if (qrData == null || qrData.isEmpty) return;

    // Prevent duplicate scans within 2 seconds
    final now = DateTime.now();
    if (_lastScannedCode == qrData && 
        _lastScanTime != null && 
        now.difference(_lastScanTime!).inSeconds < 2) {
      return;
    }

    _lastScannedCode = qrData;
    _lastScanTime = now;

    // Temporarily disable scanning
    setState(() {
      _isScanning = false;
    });

    try {
      // Perform automatic check-in
      final checkInProvider = Provider.of<CheckInProvider>(context, listen: false);
      final result = await checkInProvider.performCheckIn(_selectedEvent!.id, qrData);

      // Provide feedback
      await _provideFeedback(result.success);

      // Show result dialog
      if (mounted) {
        await _showCheckInResult(result);
      }
    } catch (e) {
      await _provideFeedback(false);
      if (mounted) {
        _showErrorDialog('Check-in failed: ${e.toString()}');
      }
    } finally {
      // Re-enable scanning after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isScanning = true;
          });
        }
      });
    }
  }

  Future<void> _provideFeedback(bool success) async {
    // Haptic feedback
    if (_vibrationEnabled) {
      if (success) {
        await Vibration.vibrate(duration: 100);
      } else {
        await Vibration.vibrate(pattern: [100, 50, 100]);
      }
    }

    // Sound feedback
    if (_soundEnabled) {
      try {
        final soundFile = success ? 'sounds/success.mp3' : 'sounds/error.mp3';
        await _audioPlayer.play(AssetSource(soundFile));
      } catch (e) {
        // Ignore sound errors
      }
    }

    // System feedback
    if (success) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> _showCheckInResult(CheckInResult result) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CheckInResultWidget(
          result: result,
          onDismiss: () => Navigator.of(context).pop(),
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _toggleFlash() {
    _controller.toggleTorch();
  }

  Future<void> _selectEvent() async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    
    final Event? selectedEvent = await showDialog<Event>(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Select Event'),
          children: eventProvider.events.map((event) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(context, event),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (event.location != null)
                      Text(
                        event.location!,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    Text(
                      event.formattedDate,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );

    if (selectedEvent != null) {
      setState(() {
        _selectedEvent = selectedEvent;
      });
      await StorageService.setSelectedEvent(selectedEvent.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Scanner'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: _toggleFlash,
          ),
          IconButton(
            icon: const Icon(Icons.event),
            onPressed: _selectEvent,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera view
          MobileScanner(
            controller: _controller,
            onDetect: _isScanning ? _handleScan : null,
          ),
          
          // Scan overlay
          ScanOverlayWidget(
            isScanning: _isScanning,
            selectedEvent: _selectedEvent,
          ),
          
          // Check-in stats
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Consumer<CheckInProvider>(
              builder: (context, checkInProvider, child) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_selectedEvent != null) ...[
                        Text(
                          _selectedEvent!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Checked in: ${checkInProvider.todayCheckInCount}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (checkInProvider.lastCheckIn != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Last: ${checkInProvider.lastCheckIn!.displayName}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ] else ...[
                        const Text(
                          'No event selected',
                          style: TextStyle(
                            color: Colors.orange,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          
          // Scanning status
          if (!_isScanning)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Processing check-in...',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
