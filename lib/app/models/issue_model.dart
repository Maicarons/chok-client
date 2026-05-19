class IssueReport {
  final int? id;
  final String appUid;
  final String issueType;
  final String title;
  final String description;
  final String status;

  IssueReport({
    this.id,
    required this.appUid,
    this.issueType = 'user_report',
    required this.title,
    required this.description,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() => {
        'app_uid': appUid,
        'issue_type': issueType,
        'title': title,
        'description': description,
      };
}
