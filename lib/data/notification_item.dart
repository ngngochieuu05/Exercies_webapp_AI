/// Một dòng của GET /notifications.
class NotificationItem {
  final String id, title, body;
  final DateTime? sentAt;

  NotificationItem.fromJson(Map<String, dynamic> j)
      : id = '${j['id'] ?? ''}',
        title = '${j['title'] ?? ''}',
        body = '${j['body'] ?? ''}',
        sentAt = DateTime.tryParse('${j['sent_at']}')?.toLocal();
}
