import '../mockfile/app_state.dart';

/// Small helpers so Kathleen's files can ask simple questions about an upload.
extension UploadItemFeedback on UploadItem {
  bool get isDone => status == UploadStatus.completed;

  /// Storage-full failure OR Wi-Fi drop both count as "unsuccessful".
  bool get isUnsuccessful =>
      status == UploadStatus.failed || status == UploadStatus.pausedOffline;
}
