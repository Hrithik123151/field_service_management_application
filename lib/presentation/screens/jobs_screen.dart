import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/jobs/jobs_bloc.dart';
import '../bloc/jobs/jobs_event.dart';
import '../bloc/jobs/jobs_state.dart';
import 'JobDetailsScreen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final ScrollController _scrollController =
  ScrollController();

  final TextEditingController _searchController =
  TextEditingController();
  String? _selectedStatus;
  int? _selectedUserId;
  @override
  void initState() {
    super.initState();

    _scrollController.addListener(
      _onScroll,
    );

    context.read<JobBloc>().add(
      const FetchJobs(),
    );
  }


  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position =
        _scrollController.position;

    if (position.pixels >=
        position.maxScrollExtent - 300) {
      context.read<JobBloc>().add(
        const LoadMoreJobs(),
      );
    }
  }


  void _onSearchChanged(String value) {
    final query = value.trim();

    // Search clear kiya
    if (query.isEmpty) {
      context.read<JobBloc>().add(
        const SearchQueryChanged(''),
      );
      return;
    }


    if (query.length < 2) {
      return;
    }

    context.read<JobBloc>().add(
      SearchQueryChanged(query),
    );
  }



  void _clearSearch() {
    _searchController.clear();

    context.read<JobBloc>().add(
      const SearchQueryChanged(''),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      const Color(0xFFF5F9FF),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        title: const Text(
          'All Jobs',
          style: TextStyle(
            color: Color(0xFF263238),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [


          Padding(
            padding:
            const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              8,
            ),

            child: TextField(
              controller:
              _searchController,

              onChanged:
              _onSearchChanged,

              textInputAction:
              TextInputAction.search,

              decoration:
              InputDecoration(
                hintText:
                'Search jobs...',

                prefixIcon:
                const Icon(
                  Icons.search_rounded,
                  color:
                  Color(0xFF1565C0),
                ),

                suffixIcon:
                ValueListenableBuilder<
                    TextEditingValue>(
                  valueListenable:
                  _searchController,
                  builder:
                      (
                      context,
                      value,
                      child,
                      ) {
                    if (value.text.isEmpty) {
                      return const SizedBox();
                    }

                    return IconButton(
                      onPressed:
                      _clearSearch,
                      icon: const Icon(
                        Icons
                            .clear_rounded,
                      ),
                    );
                  },
                ),

                filled: true,

                fillColor:
                Colors.white,

                border:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                  borderSide:
                  BorderSide.none,
                ),

                focusedBorder:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                  borderSide:
                  const BorderSide(
                    color:
                    Color(0xFF1565C0),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              4,
              16,
              8,
            ),
            child: Row(
              children: [
                // STATUS FILTER
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All Status'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'active',
                        child: Text('Active'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem<String?>(
                        value: 'completed',
                        child: Text('Completed'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedStatus = value;
                      });

                      _applyFilters();
                    },
                  ),
                ),

                const SizedBox(width: 10),


                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'User ID',
                      hintText: 'e.g. 10',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      final id = int.tryParse(value.trim());

                      _selectedUserId = id;

                      _applyFilters();
                    },
                  ),
                ),
              ],
            ),
          ),


          Expanded(
            child:
            BlocBuilder<JobBloc, JobState>(
              builder:
                  (context, state) {


                if (state is JobLoading) {
                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }



                if (state is JobLoaded) {


                  if (state.jobs.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<JobBloc>().add(
                          const RefreshJobs(),
                        );

                        await Future.delayed(
                          const Duration(milliseconds: 500),
                        );
                      },

                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),

                        children: [
                          SizedBox(
                            height: 300,

                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,

                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 60,
                                    color: Colors.grey.shade400,
                                  ),

                                  const SizedBox(height: 16),

                                  Text(
                                    state.searchQuery.isNotEmpty
                                        ? 'No jobs found'
                                        : 'No jobs available',

                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF263238),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    state.searchQuery.isNotEmpty
                                        ? 'Try searching with a different keyword.'
                                        : 'There are no jobs to display.',

                                    textAlign: TextAlign.center,

                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF90A4AE),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }



                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<JobBloc>().add(
                        const RefreshJobs(),
                      );

                      await Future.delayed(
                        const Duration(milliseconds: 500),
                      );
                    },

                    child: ListView.builder(
                      controller: _scrollController,

                      physics:
                      const AlwaysScrollableScrollPhysics(),

                      padding: const EdgeInsets.all(16),

                      itemCount:
                      state.jobs.length +
                          (state.isLoadingMore ? 1 : 0),

                      itemBuilder: (context, index) {
                        if (index == state.jobs.length) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final job = state.jobs[index];

                        return  InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => JobDetailsScreen(job: job),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: _jobCard(job),
                        );
                      },
                    ),
                  );
                }



                if (state is JobLoaded) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      context
                          .read<JobBloc>()
                          .add(
                        const RefreshJobs(),
                      );

                      await Future.delayed(
                        const Duration(
                          milliseconds: 500,
                        ),
                      );
                    },

                    child:
                    ListView.builder(
                      controller:
                      _scrollController,

                      physics:
                      const AlwaysScrollableScrollPhysics(),

                      padding:
                      const EdgeInsets.all(
                        16,
                      ),

                      itemCount:
                      state.jobs.length +
                          (state
                              .isLoadingMore
                              ? 1
                              : 0),

                      itemBuilder:
                          (context, index) {
                        // Bottom loader
                        if (index ==
                            state.jobs.length) {
                          return const Padding(
                            padding:
                            EdgeInsets.all(
                              20,
                            ),
                            child: Center(
                              child:
                              CircularProgressIndicator(),
                            ),
                          );
                        }

                        final job =
                        state.jobs[index];

                        return _jobCard(
                          job,
                        );
                      },
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }



  Widget _jobCard(dynamic job) {
    Color statusColor;

    switch (job.status) {
      case 'completed':
        statusColor =
            Colors.green;
        break;

      case 'active':
        statusColor =
            Colors.orange;
        break;

      default:
        statusColor =
            Colors.purple;
    }

    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 12,
      ),

      padding:
      const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.04),
            blurRadius: 10,
            offset:
            const Offset(0, 4),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,

            decoration:
            BoxDecoration(
              color: statusColor
                  .withOpacity(0.1),
              borderRadius:
              BorderRadius.circular(
                14,
              ),
            ),

            child: Icon(
              Icons
                  .work_outline_rounded,
              color:
              statusColor,
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,
              children: [
                Text(
                  job.title,

                  maxLines: 2,

                  overflow:
                  TextOverflow.ellipsis,

                  style:
                  const TextStyle(
                    fontSize: 15,
                    fontWeight:
                    FontWeight.w600,
                    color:
                    Color(0xFF263238),
                  ),
                ),

                const SizedBox(
                  height: 7,
                ),

                Row(
                  children: [
                    Text(
                      'Job #${job.id}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF90A4AE),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Text(
                      'User ID: ${job.userId}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF90A4AE),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(
            width: 8,
          ),

          Container(
            padding:
            const EdgeInsets
                .symmetric(
              horizontal: 9,
              vertical: 6,
            ),

            decoration:
            BoxDecoration(
              color: statusColor
                  .withOpacity(0.1),
              borderRadius:
              BorderRadius.circular(
                20,
              ),
            ),

            child: Text(
              job.status
                  .toUpperCase(),

              style: TextStyle(
                fontSize: 9,
                fontWeight:
                FontWeight.bold,
                color:
                statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
  void _applyFilters() {
    context.read<JobBloc>().add(
      JobFiltersChanged(
        status: _selectedStatus,
        userId: _selectedUserId,
      ),
    );
  }
}