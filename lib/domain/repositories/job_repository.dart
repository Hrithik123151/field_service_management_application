import 'package:dio/dio.dart';

import '../../data/models/job_model.dart';

abstract class JobRepository {

  Future<List<JobModel>> getJobs({
    required int page,
    int limit = 10,
    String searchQuery = '',
    String? status,
    int? userId,
    CancelToken? cancelToken,
  });


  Future<JobModel> updateJobStatus({
    required int jobId,
    required String status,
  });
}