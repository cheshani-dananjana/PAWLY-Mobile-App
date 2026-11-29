import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../reports/models/report_model.dart';
import '../../reports/services/report_service.dart';

class AdminDashboardScreen extends StatelessWidget {
  AdminDashboardScreen({super.key});

  final ReportService _reportService = ReportService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard & Moderation'),
        backgroundColor: AppColors.primary,
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: _reportService.getPendingReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'All caught up! No pending moderation tasks. 🐾',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            );
          }

          final reports = snapshot.data!;

          return ListView.builder(
            itemCount: reports.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final report = reports[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text(
                              report.targetType.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                            backgroundColor: AppColors.primary,
                          ),
                          Text(
                            report.createdAt.toLocal().toString().split(' ')[0],
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Reason: ${report.reason}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Target ID: ${report.targetId}',
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8.0,
                        children: [
                          OutlinedButton(
                            onPressed: () =>
                                _reportService.updateReportStatus(report.id, 'dismissed'),
                            child: const Text('Dismiss'),
                          ),
                          if (report.targetType == 'post')
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              onPressed: () async {
                                await _reportService.hidePost(report.targetId);
                                await _reportService.updateReportStatus(report.id, 'resolved');
                              },
                              child: const Text('Hide Post'),
                            ),
                          if (report.targetType == 'user')
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              onPressed: () async {
                                await _reportService.restrictUser(report.targetId);
                                await _reportService.updateReportStatus(report.id, 'resolved');
                              },
                              child: const Text('Restrict User'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}