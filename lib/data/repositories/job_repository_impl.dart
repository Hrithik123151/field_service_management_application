import 'package:dio/dio.dart';

import '../../data/datasources/job_remote_data_source.dart';
import '../../data/models/job_model.dart';
import '../../domain/repositories/job_repository.dart';

class JobRepositoryImpl implements JobRepository {

  final JobRemoteDataSource remoteDataSource;

  JobRepositoryImpl({
    required this.remoteDataSource,
  });



  @override
  Future<List<JobModel>> getJobs({
    required int page,
    int limit = 10,
    String searchQuery = '',
    String? status,
    int? userId,
    CancelToken? cancelToken,
  }) async {
    return await remoteDataSource.getJobs(
      page: page,
      limit: limit,
      searchQuery: searchQuery,
      status: status,
      userId: userId,
      cancelToken: cancelToken,
    );
  }


  @override
  Future<JobModel> updateJobStatus({
    required int jobId,
    required String status,
  }) async {
    return await remoteDataSource.updateJobStatus(
      jobId: jobId,
      status: status,
    );
  }
}