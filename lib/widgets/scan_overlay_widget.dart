import 'package:flutter/material.dart';
import 'package:usher_checkin_app/models/event.dart';

class ScanOverlayWidget extends StatefulWidget {
  final bool isScanning;
  final Event? selectedEvent;

  const ScanOverlayWidget({
    super.key,
    required this.isScanning,
    this.selectedEvent,
  });

  @override
  State<ScanOverlayWidget> createState() => _ScanOverlayWidgetState();
}

class _ScanOverlayWidgetState extends State<ScanOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = Tween(begin: 0.0, end: 1.0).animate(_animationController);
    
    if (widget.isScanning) {
      _animationController.repeat();
    }
  }

  @override
  void didUpdateWidget(ScanOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !oldWidget.isScanning) {
      _animationController.repeat();
    } else if (!widget.isScanning && oldWidget.isScanning) {
      _animationController.stop();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final scanAreaSize = screenSize.width * 0.7;
    
    return Stack(
      children: [
        // Dark overlay with cut-out for scan area
        Container(
          width: double.infinity,
          height: double.infinity,
          child: CustomPaint(
            painter: ScanOverlayPainter(
              scanAreaSize: scanAreaSize,
              screenSize: screenSize,
            ),
          ),
        ),
        
        // Scan area frame
        Center(
          child: Container(
            width: scanAreaSize,
            height: scanAreaSize,
            decoration: BoxDecoration(
              border: Border.all(
                color: widget.isScanning ? Colors.green : Colors.orange,
                width: 3,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                // Corner brackets
                ...List.generate(4, (index) => _buildCornerBracket(index, scanAreaSize)),
                
                // Scanning line animation
                if (widget.isScanning)
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return Positioned(
                        top: _animation.value * (scanAreaSize - 4),
                        left: 8,
                        right: 8,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.green,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        
        // Instructions
        Positioned(
          bottom: 120,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.isScanning ? Icons.qr_code_scanner : Icons.pause_circle,
                  color: widget.isScanning ? Colors.green : Colors.orange,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.isScanning 
                    ? 'Point camera at QR code'
                    : 'Processing check-in...',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isScanning 
                    ? 'Automatic check-in enabled'
                    : 'Please wait',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        
        // No event selected warning
        if (widget.selectedEvent == null)
          Positioned(
            top: 100,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'No Event Selected',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Please select an event to start scanning',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCornerBracket(int index, double scanAreaSize) {
    const bracketSize = 30.0;
    const bracketWidth = 4.0;
    
    Widget bracket;
    
    switch (index) {
      case 0: // Top-left
        bracket = Positioned(
          top: -bracketWidth / 2,
          left: -bracketWidth / 2,
          child: Container(
            width: bracketSize,
            height: bracketSize,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white, width: bracketWidth),
                left: BorderSide(color: Colors.white, width: bracketWidth),
              ),
            ),
          ),
        );
        break;
      case 1: // Top-right
        bracket = Positioned(
          top: -bracketWidth / 2,
          right: -bracketWidth / 2,
          child: Container(
            width: bracketSize,
            height: bracketSize,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white, width: bracketWidth),
                right: BorderSide(color: Colors.white, width: bracketWidth),
              ),
            ),
          ),
        );
        break;
      case 2: // Bottom-left
        bracket = Positioned(
          bottom: -bracketWidth / 2,
          left: -bracketWidth / 2,
          child: Container(
            width: bracketSize,
            height: bracketSize,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white, width: bracketWidth),
                left: BorderSide(color: Colors.white, width: bracketWidth),
              ),
            ),
          ),
        );
        break;
      case 3: // Bottom-right
        bracket = Positioned(
          bottom: -bracketWidth / 2,
          right: -bracketWidth / 2,
          child: Container(
            width: bracketSize,
            height: bracketSize,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white, width: bracketWidth),
                right: BorderSide(color: Colors.white, width: bracketWidth),
              ),
            ),
          ),
        );
        break;
      default:
        bracket = Container();
    }
    
    return bracket;
  }
}

class ScanOverlayPainter extends CustomPainter {
  final double scanAreaSize;
  final Size screenSize;

  ScanOverlayPainter({
    required this.scanAreaSize,
    required this.screenSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Create the full screen rect
    final fullRect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    // Create the scan area rect (centered)
    final scanAreaRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanAreaSize,
      height: scanAreaSize,
    );

    // Create path with hole for scan area
    final path = Path()
      ..addRect(fullRect)
      ..addRRect(
        RRect.fromRectAndRadius(
          scanAreaRect,
          const Radius.circular(20),
        ),
      )
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
