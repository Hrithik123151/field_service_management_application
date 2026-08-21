import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/job_model.dart';

class JobLocalDataSource {
  static const String _jobsKey = 'cached_jobs';



  Future<void> saveJobs(
      List<JobModel> jobs,
      ) async {
    final prefs =
    await SharedPreferences.getInstance();

    final jsonList = jobs.map((job) {
      return {
        'id': job.id,
        'todo': job.title,
        'completed': job.completed,
        'userId': job.userId,
        'localStatus': job.localStatus,
        'status': job.status, // ADD THIS
      };
    }).toList();

    await prefs.setString(
      _jobsKey,
      jsonEncode(jsonList),
    );
  }



  Future<List<JobModel>> getCachedJobs() async {
    final prefs =
    await SharedPreferences.getInstance();

    final cachedData =
    prefs.getString(_jobsKey);

    if (cachedData == null ||
        cachedData.isEmpty) {
      return [];
    }

    try {
      final decoded =
      jsonDecode(cachedData);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(
            (json) =>
            JobModel.fromJson(json),
      )
          .toList();
    } catch (e) {
      return [];
    }
  }



  Future<void> updateJobStatusLocally({
    required int jobId,
    required String status,
  }) async {
    final jobs =
    await getCachedJobs();

    final index = jobs.indexWhere(
          (job) => job.id == jobId,
    );

    if (index == -1) {
      return;
    }

    final job = jobs[index];

    final updatedJob = job.copyWith(
      completed:
      status == 'completed',
      localStatus: status,
    );

    jobs[index] = updatedJob;

    await saveJobs(jobs);
  }



  Future<JobModel?> getJobById(
      int jobId,
      ) async {
    final jobs =
    await getCachedJobs();

    try {
      return jobs.firstWhere(
            (job) => job.id == jobId,
      );
    } catch (_) {
      return null;
    }
  }



  Future<void> clearJobs() async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.remove(_jobsKey);
  }



  Future<bool> hasCachedJobs() async {
    final prefs =
    await SharedPreferences.getInstance();

    return prefs.containsKey(_jobsKey);
  }
}