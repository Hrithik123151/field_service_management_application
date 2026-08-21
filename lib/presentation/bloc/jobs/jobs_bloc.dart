import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/notification_service.dart';
import '../../../data/models/job_model.dart';
import '../../../domain/repositories/job_repository.dart';
import 'jobs_event.dart';
import 'jobs_state.dart';

class JobBloc extends Bloc<JobEvent, JobState> {
  final JobRepository repository;

  static const int pageSize = 10;

  Timer? _searchDebounce;
  CancelToken? _cancelToken;

  String _currentSearch = '';
  String? _currentStatus;
  int? _currentUserId;

  // ==========================================================
  // KNOWN JOB IDS
  // ==========================================================

  final Set<int> _knownJobIds = {};

  JobBloc({
    required this.repository,
  }) : super(const JobInitial()) {
    on<FetchJobs>(_fetchJobs);
    on<LoadMoreJobs>(_loadMoreJobs);
    on<RefreshJobs>(_refreshJobs);
    on<SearchQueryChanged>(_searchQueryChanged);
    on<_PerformSearch>(_performSearch);
    on<JobFiltersChanged>(_filtersChanged);
    on<UpdateJobStatus>(_updateJobStatus);
  }

  // ==========================================================
  // NEW JOB NOTIFICATION
  // ==========================================================

  Future<void> _notifyNewJobs(List<JobModel> jobs) async {
    for (final job in jobs) {
      if (_knownJobIds.contains(job.id)) {
        continue;
      }

      try {
        await NotificationService.instance.showNewJobNotification(
          jobId: job.id,
          title: job.title,
        );

        _knownJobIds.add(job.id);

        print(
          'NEW JOB NOTIFICATION → '
              'id=${job.id}, title=${job.title}',
        );
      } catch (e) {
        print(
          'NOTIFICATION ERROR → $e',
        );
      }
    }
  }

  // ==========================================================
  // FILTERS
  // ==========================================================

  Future<void> _filtersChanged(
      JobFiltersChanged event,
      Emitter<JobState> emit,
      ) async {
    _cancelCurrentRequest();

    _currentStatus = event.status;
    _currentUserId = event.userId;

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    try {
      print(
        'FILTER CHANGE → '
            'status=$_currentStatus, '
            'userId=$_currentUserId',
      );

      final jobs = await repository.getJobs(
        page: 1,
        limit: pageSize,
        searchQuery: _currentSearch,
        status: _currentStatus,
        userId: _currentUserId,
        cancelToken: cancelToken,
      );

      // ======================================================
      // NEW JOB NOTIFICATION
      // ======================================================

      await _notifyNewJobs(jobs);

      // Request old ho gaya to ignore
      if (_cancelToken != cancelToken) {
        return;
      }

      emit(
        JobLoaded(
          jobs: jobs,
          currentPage: 1,
          hasMore: jobs.length == pageSize,
          searchQuery: _currentSearch,
          status: _currentStatus,
          userId: _currentUserId,
          isLoadingMore: false,
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        return;
      }

      emit(
        JobError(
          _cleanError(e),
        ),
      );
    } catch (e) {
      emit(
        JobError(
          _cleanError(e),
        ),
      );
    } finally {
      if (_cancelToken == cancelToken) {
        _cancelToken = null;
      }
    }
  }

  // ==========================================================
  // FETCH JOBS
  // ==========================================================

  Future<void> _fetchJobs(
      FetchJobs event,
      Emitter<JobState> emit,
      ) async {
    _cancelCurrentRequest();

    _currentSearch = '';

    emit(const JobLoading());

    try {
      print('FETCH JOBS START');

      final jobs = await repository.getJobs(
        page: 1,
        limit: pageSize,
        searchQuery: '',
        status: _currentStatus,
        userId: _currentUserId,
      );

      print(
        'FETCH JOBS SUCCESS → ${jobs.length}',
      );

      // ======================================================
      // NEW JOB NOTIFICATION
      // ======================================================

      await _notifyNewJobs(jobs);

      emit(
        JobLoaded(
          jobs: jobs,
          currentPage: 1,
          hasMore: jobs.length == pageSize,
          searchQuery: '',
          status: _currentStatus,
          userId: _currentUserId,
          isLoadingMore: false,
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        print('FETCH REQUEST CANCELLED');
        return;
      }

      print(
        'FETCH DIO ERROR → ${e.message}',
      );

      emit(
        JobError(
          _cleanError(e),
        ),
      );
    } catch (e) {
      print(
        'FETCH ERROR → $e',
      );

      emit(
        JobError(
          _cleanError(e),
        ),
      );
    }
  }

  // ==========================================================
  // SEARCH TEXT CHANGE
  // ==========================================================

  void _searchQueryChanged(
      SearchQueryChanged event,
      Emitter<JobState> emit,
      ) {
    final query = event.query.trim();

    print(
      'SEARCH TEXT → "$query"',
    );

    _currentSearch = query;

    _searchDebounce?.cancel();

    _cancelCurrentRequest();

    if (query.isEmpty) {
      add(const FetchJobs());
      return;
    }

    _searchDebounce = Timer(
      const Duration(milliseconds: 300),
          () {
        if (_currentSearch == query) {
          add(
            _PerformSearch(query),
          );
        }
      },
    );
  }

  // ==========================================================
  // PERFORM SEARCH
  // ==========================================================

  Future<void> _performSearch(
      _PerformSearch event,
      Emitter<JobState> emit,
      ) async {
    if (event.query != _currentSearch) {
      print(
        'OLD SEARCH IGNORED',
      );

      return;
    }

    _cancelCurrentRequest();

    final cancelToken = CancelToken();

    _cancelToken = cancelToken;

    try {
      print(
        'SEARCH API START → "${event.query}"',
      );

      final jobs = await repository.getJobs(
        page: 1,
        limit: pageSize,
        searchQuery: event.query,
        status: _currentStatus,
        userId: _currentUserId,
        cancelToken: cancelToken,
      );

      if (event.query != _currentSearch) {
        print(
          'OLD SEARCH RESPONSE IGNORED',
        );

        return;
      }

      print(
        'SEARCH API SUCCESS → ${jobs.length}',
      );

      // ======================================================
      // IMPORTANT:
      // Search par NEW JOB notification nahi bhejni
      // ======================================================

      emit(
        JobLoaded(
          jobs: jobs,
          currentPage: 1,
          hasMore: jobs.length == pageSize,
          searchQuery: event.query,
          status: _currentStatus,
          userId: _currentUserId,
          isLoadingMore: false,
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        print(
          'SEARCH REQUEST CANCELLED',
        );

        return;
      }

      print(
        'SEARCH DIO ERROR → ${e.message}',
      );

      emit(
        JobError(
          _cleanError(e),
        ),
      );
    } catch (e) {
      print(
        'SEARCH ERROR → $e',
      );

      emit(
        JobError(
          _cleanError(e),
        ),
      );
    } finally {
      if (_cancelToken == cancelToken) {
        _cancelToken = null;
      }
    }
  }

  // ==========================================================
  // LOAD MORE
  // ==========================================================

  Future<void> _loadMoreJobs(
      LoadMoreJobs event,
      Emitter<JobState> emit,
      ) async {
    final currentState = state;

    if (currentState is! JobLoaded) {
      return;
    }

    if (currentState.isLoadingMore) {
      return;
    }

    if (!currentState.hasMore) {
      print(
        'NO MORE JOBS',
      );

      return;
    }

    final nextPage =
        currentState.currentPage + 1;

    emit(
      currentState.copyWith(
        isLoadingMore: true,
      ),
    );

    final cancelToken = CancelToken();

    _cancelToken = cancelToken;

    try {
      print(
        'LOAD MORE → '
            'page=$nextPage '
            'search=$_currentSearch',
      );

      final newJobs =
      await repository.getJobs(
        page: nextPage,
        limit: pageSize,
        searchQuery: _currentSearch,
        status: _currentStatus,
        userId: _currentUserId,
        cancelToken: cancelToken,
      );

      // ======================================================
      // NEW JOB NOTIFICATION
      // ======================================================

      await _notifyNewJobs(newJobs);

      if (_cancelToken != cancelToken) {
        return;
      }

      final allJobs = [
        ...currentState.jobs,
        ...newJobs,
      ];

      emit(
        JobLoaded(
          jobs: allJobs,
          currentPage: nextPage,
          hasMore: newJobs.length == pageSize,
          searchQuery: _currentSearch,
          status: _currentStatus,
          userId: _currentUserId,
          isLoadingMore: false,
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        print(
          'LOAD MORE CANCELLED',
        );

        return;
      }

      print(
        'LOAD MORE ERROR → ${e.message}',
      );

      emit(
        currentState.copyWith(
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      print(
        'LOAD MORE ERROR → $e',
      );

      emit(
        currentState.copyWith(
          isLoadingMore: false,
        ),
      );
    } finally {
      if (_cancelToken == cancelToken) {
        _cancelToken = null;
      }
    }
  }

  // ==========================================================
  // REFRESH
  // ==========================================================

  Future<void> _refreshJobs(
      RefreshJobs event,
      Emitter<JobState> emit,
      ) async {
    _cancelCurrentRequest();

    final search = _currentSearch;

    try {
      print(
        'REFRESH → search="$search"',
      );

      final jobs =
      await repository.getJobs(
        page: 1,
        limit: pageSize,
        searchQuery: search,
        status: _currentStatus,
        userId: _currentUserId,
      );



      await _notifyNewJobs(jobs);

      emit(
        JobLoaded(
          jobs: jobs,
          currentPage: 1,
          hasMore: jobs.length == pageSize,
          searchQuery: search,
          status: _currentStatus,
          userId: _currentUserId,
          isLoadingMore: false,
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        return;
      }

      emit(
        JobError(
          _cleanError(e),
        ),
      );
    } catch (e) {
      emit(
        JobError(
          _cleanError(e),
        ),
      );
    }
  }



  void _cancelCurrentRequest() {
    if (_cancelToken != null &&
        !_cancelToken!.isCancelled) {
      print(
        'CANCELLING PREVIOUS REQUEST',
      );

      _cancelToken!.cancel(
        'New request started',
      );
    }

    _cancelToken = null;
  }

  String _cleanError(Object e) {
    return e
        .toString()
        .replaceFirst(
      'Exception: ',
      '',
    );
  }

  // ==========================================================
  // UPDATE JOB STATUS
  // ==========================================================

  Future<void> _updateJobStatus(
      UpdateJobStatus event,
      Emitter<JobState> emit,
      ) async {
    final currentState = state;

    if (currentState is! JobLoaded) {
      return;
    }


    final jobIndex =
    currentState.jobs.indexWhere(
          (job) => job.id == event.jobId,
    );

    if (jobIndex == -1) {
      print(
        'JOB NOT FOUND → ${event.jobId}',
      );

      return;
    }

    final job =
    currentState.jobs[jobIndex];


    if (!job.canTransitionTo(
      event.newStatus,
    )) {
      print(
        'INVALID STATUS TRANSITION: '
            '${job.status} → ${event.newStatus}',
      );

      return;
    }

    try {
      print(
        'STATUS UPDATE START → '
            'job=${event.jobId}, '
            '${job.status} → ${event.newStatus}',
      );


      final updatedJob =
      await repository.updateJobStatus(
        jobId: event.jobId,
        status: event.newStatus,
      );

      print(
        'STATUS UPDATE SUCCESS → '
            '${updatedJob.status}',
      );



      final updatedJobs =
      List<JobModel>.from(
        currentState.jobs,
      );

      updatedJobs[jobIndex] =
          updatedJob;

      emit(
        currentState.copyWith(
          jobs: updatedJobs,
        ),
      );
    } catch (e) {
      print(
        'STATUS UPDATE ERROR → $e',
      );

      emit(
        currentState.copyWith(
          jobs: currentState.jobs,
        ),
      );
    }
  }


  @override
  Future<void> close() {
    _searchDebounce?.cancel();

    _cancelCurrentRequest();

    return super.close();
  }
}



class _PerformSearch extends JobEvent {
  final String query;

  const _PerformSearch(this.query);
}