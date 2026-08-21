import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/jobs/jobs_bloc.dart';
import '../bloc/jobs/jobs_event.dart';
import '../bloc/jobs/jobs_state.dart';
import 'jobs_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    context.read<JobBloc>().add(
      const FetchJobs(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FieldForce',
              style: TextStyle(
                color: Color(0xFF1565C0),
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),

        actions: [

            IconButton(
              onPressed: widget.onToggleTheme,
              icon: Icon(
               widget.isDarkMode
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
            ),
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFF1565C0),
            ),
            onPressed: () {
              context.read<AuthBloc>().add(
                LogoutRequested(),
              );
            },
          ),
        ],
      ),

      body: BlocBuilder<JobBloc, JobState>(
        builder: (context, state) {
          if (state is JobLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is JobError) {
            return _buildError(state.message);
          }

          if (state is JobLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<JobBloc>().add(
                  const RefreshJobs(),
                );
              },
              child: _buildDashboard(state),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildDashboard(JobLoaded state) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Good Morning 👋',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263238),
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Here is your job overview',
          style: TextStyle(
            color: Color(0xFF78909C),
            fontSize: 15,
          ),
        ),

        const SizedBox(height: 25),

        // Statistics
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.45,
          children: [
            _statCard(
              title: 'Total Jobs',
              value: state.totalJobs,
              icon: Icons.work_outline_rounded,
              color: const Color(0xFF1565C0),
            ),

            _statCard(
              title: 'Active',
              value: state.activeJobs,
              icon: Icons.pending_actions_rounded,
              color: const Color(0xFFFF9800),
            ),

            _statCard(
              title: 'Completed',
              value: state.completedJobs,
              icon: Icons.check_circle_outline_rounded,
              color: const Color(0xFF2E7D32),
            ),

            _statCard(
              title: 'Pending',
              value: state.pendingJobs,
              icon: Icons.schedule_rounded,
              color: const Color(0xFF7B1FA2),
            ),
          ],
        ),

        const SizedBox(height: 30),

        Row(
          mainAxisAlignment:
          MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Jobs',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const JobsScreen(),
                  ),
                );
              },
              child: const Text(
                'View All',
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        ...state.jobs
            .take(10)
            .map(
              (job) => _jobCard(job),
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),

              Text(
                value.toString(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),

          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF607D8B),
              fontWeight: FontWeight.w600,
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
        statusColor = Colors.green;
        break;

      case 'active':
        statusColor = Colors.orange;
        break;

      default:
        statusColor = Colors.purple;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.work_outline,
              color: statusColor,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  job.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Job #${job.id}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius:
              BorderRadius.circular(20),
            ),
            child: Text(
              job.status.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),

            const SizedBox(height: 15),

            Text(
              message,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                context.read<JobBloc>().add(
                  const FetchJobs(),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}