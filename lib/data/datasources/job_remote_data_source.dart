import 'package:dio/dio.dart';

import '../../core/constants/api_constants.dart';
import '../models/job_model.dart';

class JobRemoteDataSource {
  final Dio dio;

  JobRemoteDataSource(this.dio);

  Future<List<JobModel>> getJobs({
    required int page,
    int limit = 10,
    String searchQuery = '',
    String? status,
    int? userId,
    CancelToken? cancelToken,
  })
  async {
    try {
      final skip = (page - 1) * limit;

      final response = await dio.get(
        ApiConstants.jobs,
        queryParameters: {
          'limit': 254,
          'skip': 0,
        },
        cancelToken: cancelToken,
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned ${response.statusCode}',
        );
      }

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw Exception('Invalid API response');
      }

      final todos = data['todos'];

      if (todos is! List) {
        throw Exception('Invalid jobs response');
      }

      List<JobModel> jobs = todos
          .whereType<Map<String, dynamic>>()
          .map(
            (json) => JobModel.fromJson(json),
      )
          .toList();

      // SEARCH
      final query = searchQuery.trim().toLowerCase();

      if (query.isNotEmpty) {
        jobs = jobs.where((job) {
          return job.title.toLowerCase().contains(query) ||
              job.id.toString().contains(query);
        }).toList();
      }

      // STATUS FILTER
      if (status != null && status.isNotEmpty) {
        jobs = jobs.where((job) {
          return job.status == status;
        }).toList();
      }

      // USER FILTER
      if (userId != null) {
        jobs = jobs.where((job) {
          return job.userId == userId;
        }).toList();
      }

      // PAGINATION
      if (skip >= jobs.length) {
        return [];
      }

      final end = (skip + limit > jobs.length)
          ? jobs.length
          : skip + limit;

      return jobs.sublist(
        skip,
        end,
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        rethrow;
      }

      throw Exception(
        e.message ?? 'Failed to fetch jobs',
      );
    }
  }

  Future<JobModel> updateJobStatus({
    required int jobId,
    required String status,
  }) async {
    try {
      final response = await dio.put(
        '${ApiConstants.jobs}/$jobId',
        data: {
          'completed': status == 'completed',
          'status': status,
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Server returned ${response.statusCode}',
        );
      }

      final data = response.data;

      if (data is! Map<String, dynamic>) {
        throw Exception(
          'Invalid update job response',
        );
      }



      return JobModel(
        id: data['id'] ?? jobId,
        title: data['todo'] ?? '',
        completed: status == 'completed',
        userId: data['userId'] ?? 0,
        status: status,
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        rethrow;
      }

      throw Exception(
        e.message ?? 'Failed to update job status',
      );
    }
  }
}