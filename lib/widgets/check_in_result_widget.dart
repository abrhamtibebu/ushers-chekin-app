import 'package:flutter/material.dart';
import 'package:usher_checkin_app/providers/checkin_provider.dart';

class CheckInResultWidget extends StatelessWidget {
  final CheckInResult result;
  final VoidCallback onDismiss;

  const CheckInResultWidget({
    super.key,
    required this.result,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: result.success ? Colors.green.shade100 : Colors.red.shade100,
              ),
              child: Icon(
                result.success ? Icons.check_circle : Icons.error,
                size: 50,
                color: result.success ? Colors.green : Colors.red,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Status Title
            Text(
              result.success ? 'Check-in Successful!' : 'Check-in Failed',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: result.success ? Colors.green : Colors.red,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 12),
            
            // Message
            Text(
              result.message,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (result.attendee != null) ...[
              const SizedBox(height: 20),
              
              // Attendee Information
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow(
                      'Name',
                      result.attendee!.displayName,
                      Icons.person,
                    ),
                    if (result.attendee!.displayCompany.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        'Company',
                        result.attendee!.displayCompany,
                        Icons.business,
                      ),
                    ],
                    if (result.attendee!.displayJobTitle.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        'Job Title',
                        result.attendee!.displayJobTitle,
                        Icons.work,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Guest Type',
                      result.attendee!.displayGuestType,
                      Icons.badge,
                    ),
                    if (result.attendee!.checkInTime != null) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        'Check-in Time',
                        result.attendee!.formattedCheckInTime,
                        Icons.access_time,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            
            if (result.isOffline) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline mode - will sync when connected',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Close Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onDismiss,
                style: ElevatedButton.styleFrom(
                  backgroundColor: result.success ? Colors.green : Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue Scanning',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
