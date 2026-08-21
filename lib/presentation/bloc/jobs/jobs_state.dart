import '../../../data/models/job_model.dart';

abstract class JobState {
  const JobState();
}

class JobInitial extends JobState {
  const JobInitial();
}

class JobLoading extends JobState {
  const JobLoading();
}

class JobLoaded extends JobState {
  final List<JobModel> jobs;

  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final String? status;
  final int? userId;
  const JobLoaded({
    required this.jobs,
    required this.currentPage,
    required this.hasMore,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.status,
    this.userId,
  });

  int get totalJobs => jobs.length;

  int get completedJobs {
    return jobs
        .where(
          (job) => job.status == 'completed',
    )
        .length;
  }

  int get activeJobs {
    return jobs
        .where(
          (job) => job.status == 'active',
    )
        .length;
  }

  int get pendingJobs {
    return jobs
        .where(
          (job) => job.status == 'pending',
    )
        .length;
  }

  JobLoaded copyWith({
    List<JobModel>? jobs,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    String? status,
    int? userId,
  }) {
    return JobLoaded(
      jobs: jobs ?? this.jobs,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      userId: userId ?? this.userId,
    );
  }
}

class JobError extends JobState {
  final String message;

  const JobError(this.message);
}