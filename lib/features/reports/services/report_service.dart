import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitReport(ReportModel report) async {
    await _firestore.collection('reports').add(report.toMap());
  }

  Stream<List<ReportModel>> getPendingReports() {
    return _firestore
        .collection('reports')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReportModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateReportStatus(String reportId, String newStatus) async {
    await _firestore.collection('reports').doc(reportId).update({
      'status': newStatus,
    });
  }

  Future<void> hidePost(String postId) async {
    await _firestore.collection('posts').doc(postId).update({
      'is_hidden': true,
    });
  }

  Future<void> restrictUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'account_status': 'restricted',
    });
  }
}