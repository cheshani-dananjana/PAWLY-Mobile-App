import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String reporterId;
  final String targetId;
  final String targetType; 
  final String reason;
  final String status; 
  final DateTime createdAt;

  ReportModel({
    required this.id,
    required this.reporterId,
    required this.targetId,
    required this.targetType,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory ReportModel.fromMap(Map<String, dynamic> map, String docId) {
    return ReportModel(
      id: docId,
      reporterId: map['reporter_id'] ?? '',
      targetId: map['target_id'] ?? '',
      targetType: map['target_type'] ?? 'post',
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reporter_id': reporterId,
      'target_id': targetId,
      'target_type': targetType,
      'reason': reason,
      'status': status,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }
}