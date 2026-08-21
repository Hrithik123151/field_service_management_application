class JobModel {
  final int id;
  final String title;
  final bool completed;
  final int userId;


  final String status;


  final String? localStatus;

  JobModel({
    required this.id,
    required this.title,
    required this.completed,
    required this.userId,
    required this.status,
    this.localStatus,
  });

  factory JobModel.fromJson(
      Map<String, dynamic> json,
      ) {
    String serverStatus;

    if (json['status'] != null &&
        json['status'].toString().isNotEmpty) {
      serverStatus = json['status'].toString();
    } else if (json['completed'] == true) {
      serverStatus = 'completed';
    } else if ((json['id'] ?? 0) % 2 == 0) {
      serverStatus = 'active';
    } else {
      serverStatus = 'pending';
    }

    return JobModel(
      id: json['id'] ?? 0,
      title: json['todo'] ?? '',
      completed: json['completed'] ?? false,
      userId: json['userId'] ?? 0,
      status: serverStatus,


      localStatus: json['localStatus'],
    );
  }



  String get effectiveStatus {
    return localStatus ?? status;
  }



  bool canTransitionTo(String newStatus) {
    switch (effectiveStatus) {
      case 'pending':
        return newStatus == 'active';

      case 'active':
        return newStatus == 'completed';

      case 'completed':
        return false;

      default:
        return false;
    }
  }



  JobModel copyWith({
    int? id,
    String? title,
    bool? completed,
    int? userId,
    String? status,
    String? localStatus,
  }) {
    return JobModel(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      localStatus: localStatus ?? this.localStatus,
    );
  }
}