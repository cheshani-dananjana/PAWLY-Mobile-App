import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/report_model.dart';
import '../services/report_service.dart';

class ReportDialog extends StatefulWidget {
  final String targetId;
  final String targetType; 
  final String currentUserId;

  const ReportDialog({
    super.key,
    required this.targetId,
    required this.targetType,
    required this.currentUserId,
  });

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final ReportService _reportService = ReportService();
  String _selectedReason = 'Inappropriate Content';
  bool _isSubmitting = false;

  final List<String> _reasons = [
    'Inappropriate Content',
    'Spam or Scam',
    'Animal Abuse or Neglect',
    'Harassment',
    'False Information',
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report Inappropriate Item'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Please select a reason for reporting:'),
          const SizedBox(height: 12),
          ..._reasons.map((reason) => RadioListTile<String>(
                title: Text(reason, style: const TextStyle(fontSize: 14)),
                value: reason,
                groupValue: _selectedReason,
                activeColor: AppColors.primary,
                onChanged: (value) {
                  setState(() => _selectedReason = value!);
                },
              )),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: _isSubmitting
              ? null
              : () async {
                  setState(() => _isSubmitting = true);
                  try {
                    final newReport = ReportModel(
                      id: '',
                      reporterId: widget.currentUserId,
                      targetId: widget.targetId,
                      targetType: widget.targetType,
                      reason: _selectedReason,
                      status: 'pending',
                      createdAt: DateTime.now(),
                    );
                    await _reportService.submitReport(newReport);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Report submitted successfully. Thank you!'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      setState(() => _isSubmitting = false);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text('Submit'),
        ),
      ],
    );
  }
}