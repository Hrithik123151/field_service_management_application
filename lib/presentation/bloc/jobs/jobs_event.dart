abstract class JobEvent {
  const JobEvent();
}

class FetchJobs extends JobEvent {
  const FetchJobs();
}

class RefreshJobs extends JobEvent {
  const RefreshJobs();
}


// Load next page
class LoadMoreJobs extends JobEvent {
  const LoadMoreJobs();
}
// Search text changed
class SearchQueryChanged extends JobEvent {
  final String query;

  const SearchQueryChanged(this.query);
}
class JobFiltersChanged extends JobEvent {
  final String? status;
  final int? userId;

  const JobFiltersChanged({
    this.status,
    this.userId,
  });
}
class UpdateJobStatus extends JobEvent {
  final int jobId;
  final String newStatus;

  const UpdateJobStatus({
    required this.jobId,
    required this.newStatus,
  });
}