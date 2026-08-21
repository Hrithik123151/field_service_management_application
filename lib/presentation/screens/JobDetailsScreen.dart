import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/services/image_upload_service.dart';
import '../../data/models/job_model.dart';
import '../bloc/jobs/jobs_bloc.dart';
import '../bloc/jobs/jobs_event.dart';
import '../bloc/jobs/jobs_state.dart';

class JobDetailsScreen extends StatefulWidget {
  final JobModel job;

  const JobDetailsScreen({
    super.key,
    required this.job,
  });

  @override
  State<JobDetailsScreen> createState() =>
      _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  late String _currentStatus;
  bool _isUpdatingStatus = false;
  File? _selectedImage;
  Position? _currentPosition;
  bool _isLocationLoading = false;
  String? _locationError;
  double _uploadProgress = 0.0;

  bool _isUploading = false;

  String? _uploadError;
  @override
  void initState() {
    super.initState();

    _currentStatus = widget.job.status;
    _getCurrentLocation();
  }

  JobModel get job => widget.job;

  @override
  Widget build(BuildContext context) {
    return BlocListener<JobBloc, JobState>(
      listener: (context, state) {
        if (state is JobLoaded) {
          final updatedJob = state.jobs.cast<JobModel?>().firstWhere(
                (item) => item?.id == job.id,
            orElse: () => null,
          );

          if (updatedJob != null) {
            if (mounted) {
              setState(() {
                _currentStatus = updatedJob.status;
                _isUpdatingStatus = false;
              });
            }
          }
        }

        if (state is JobError) {
          if (mounted) {
            setState(() {
              _isUpdatingStatus = false;
            });

            _showMessage(
              state.message,
              isError: true,
            );
          }
        }
      },

      child: Scaffold(
        backgroundColor: const Color(0xFFF5F9FF),

        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,

          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF263238),
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),

          title: const Text(
            'Job Details',
            style: TextStyle(
              color: Color(0xFF263238),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              _jobHeader(),

              const SizedBox(height: 20),



              _sectionTitle(
                'Status Workflow',
                Icons.sync_alt_rounded,
              ),

              const SizedBox(height: 10),

              _statusWorkflow(),

              const SizedBox(height: 20),


              _sectionTitle(
                'Job Information',
                Icons.work_outline_rounded,
              ),

              const SizedBox(height: 10),

              _infoCard(),

              const SizedBox(height: 20),



              _sectionTitle(
                'Timeline',
                Icons.timeline_rounded,
              ),

              const SizedBox(height: 10),

              _timeline(),

              const SizedBox(height: 20),


              _sectionTitle(
                'Location',
                Icons.location_on_outlined,
              ),

              const SizedBox(height: 10),

              _mapCard(),




              const SizedBox(height: 20),

              _sectionTitle(
                'Image Capture',
                Icons.camera_alt_outlined,
              ),

              const SizedBox(height: 10),

              _imageUploadSection(),

              const SizedBox(height: 20),


              _sectionTitle(
                'Attachments',
                Icons.attach_file_rounded,
              ),

              const SizedBox(height: 10),

              _attachments(),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }


  Widget _jobHeader() {
    final statusColor = _statusColor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,

                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Icon(
                  Icons.work_outline_rounded,
                  color: statusColor,
                  size: 27,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Job #${job.id}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF90A4AE),
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      job.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF263238),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),

            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Text(
              _currentStatus.toUpperCase(),

              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _statusWorkflow() {
    final statuses = [
      'pending',
      'active',
      'completed',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          const Text(
            'Current Status',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF607D8B),
            ),
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Icon(
                _statusIcon(),
                color: _statusColor(),
                size: 24,
              ),

              const SizedBox(width: 8),

              Text(
                _currentStatus.toUpperCase(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _statusColor(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          const Divider(),

          const SizedBox(height: 12),

          const Text(
            'Change Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF263238),
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,

            children: statuses.map((status) {
              final isCurrent =
                  status == _currentStatus;

              return ChoiceChip(
                label: Text(
                  status.toUpperCase(),
                ),

                selected: isCurrent,

                onSelected: _isUpdatingStatus
                    ? null
                    : (_) {
                  _changeStatus(status);
                },

                selectedColor:
                _statusColor().withOpacity(0.15),

                labelStyle: TextStyle(
                  color: isCurrent
                      ? _statusColor()
                      : const Color(0xFF607D8B),

                  fontWeight:
                  isCurrent
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          if (_isUpdatingStatus)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),

                  SizedBox(width: 10),

                  Text(
                    'Updating status...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF607D8B),
                    ),
                  ),
                ],
              ),
            ),

          Container(
            padding: const EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: const Color(0xFFF5F9FF),
              borderRadius: BorderRadius.circular(10),
            ),

            child: const Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: Color(0xFF1565C0),
                ),

                SizedBox(width: 8),

                Expanded(
                  child: Text(
                    'Status can only move forward: '
                        'Pending → Active → Completed.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF607D8B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Future<void> _changeStatus(String newStatus) async {
    if (newStatus == _currentStatus) {
      return;
    }


    final isValid = _isValidTransition(
      _currentStatus,
      newStatus,
    );

    if (!isValid) {
      _showMessage(
        'Invalid status transition: '
            '${_currentStatus.toUpperCase()} → '
            '${newStatus.toUpperCase()}',
        isError: true,
      );

      return;
    }

    // ==========================================================
    // UPDATE THROUGH BLOC
    // ==========================================================

    context.read<JobBloc>().add(
      UpdateJobStatus(
        jobId: job.id,
        newStatus: newStatus,
      ),
    );



    setState(() {
      _currentStatus = newStatus;
    });

    _showMessage(
      'Job status changed to '
          '${newStatus.toUpperCase()}',
    );
  }


  bool _isValidTransition(
      String current,
      String next,
      ) {
    switch (current) {
      case 'pending':
        return next == 'active';

      case 'active':
        return next == 'completed';

      case 'completed':
        return false;

      default:
        return false;
    }
  }



  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),

          backgroundColor:
          isError
              ? Colors.red.shade700
              : Colors.green.shade700,

          behavior:
          SnackBarBehavior.floating,

          duration:
          const Duration(seconds: 2),
        ),
      );
  }



  Widget _infoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          _infoRow(
            Icons.numbers_rounded,
            'Job ID',
            job.id.toString(),
          ),

          const Divider(height: 24),

          _infoRow(
            Icons.person_outline_rounded,
            'User ID',
            job.userId.toString(),
          ),

          const Divider(height: 24),

          _infoRow(
            Icons.check_circle_outline_rounded,
            'Completed',
            _currentStatus == 'completed'
                ? 'Yes'
                : 'No',
          ),

          const Divider(height: 24),

          _infoRow(
            Icons.flag_outlined,
            'Status',
            _currentStatus.toUpperCase(),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 22,
          color: const Color(0xFF1565C0),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF607D8B),
            ),
          ),
        ),

        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF263238),
          ),
        ),
      ],
    );
  }



  Widget _timeline() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: [
          _timelineItem(
            icon: Icons.add_task_rounded,
            title: 'Job Created',
            subtitle: 'Job was created',
          ),

          _timelineItem(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Job Assigned',
            subtitle:
            'Assigned to user #${job.userId}',
          ),

          _timelineItem(
            icon: Icons.engineering_outlined,
            title: 'Work Started',
            subtitle:
            _currentStatus == 'pending'
                ? 'Waiting for work to start'
                : 'Field work started',
          ),

          _timelineItem(
            icon: _currentStatus == 'completed'
                ? Icons.check_circle_outline
                : Icons.pending_outlined,

            title: _currentStatus == 'completed'
                ? 'Job Completed'
                : 'Job Pending',

            subtitle: _currentStatus == 'completed'
                ? 'Work has been completed'
                : 'Waiting for completion',

            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _timelineItem({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [
        Column(
          children: [
            Container(
              width: 38,
              height: 38,

              decoration: BoxDecoration(
                color: const Color(0xFF1565C0)
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),

              child: Icon(
                icon,
                size: 20,
                color: const Color(0xFF1565C0),
              ),
            ),

            if (!isLast)
              Container(
                width: 2,
                height: 45,
                color: const Color(0xFFE0E0E0),
              ),
          ],
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(
              top: 3,
              bottom: 18,
            ),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263238),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF90A4AE),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }



  Widget _mapCard() {
    return Container(
      width: double.infinity,
      height: 250,

      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(16),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),

        child: Stack(
          children: [

            // ==================================================
            // MAP BACKGROUND
            // ==================================================

            Positioned.fill(
              child: Container(
                color: const Color(0xFFE3F2FD),

                child: const Center(
                  child: Icon(
                    Icons.map_outlined,
                    size: 80,
                    color: Color(0xFF90CAF9),
                  ),
                ),
              ),
            ),

            // ==================================================
            // LOCATION MARKER
            // ==================================================

            if (_currentPosition != null)
              const Center(
                child: Icon(
                  Icons.location_on,
                  size: 52,
                  color: Colors.red,
                ),
              ),

            // ==================================================
            // LOADING
            // ==================================================

            if (_isLocationLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.white.withOpacity(0.75),

                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),

                        SizedBox(height: 10),

                        Text(
                          'Fetching current location...',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // ==================================================
            // LOCATION ERROR
            // ==================================================

            if (_locationError != null &&
                !_isLocationLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.white.withOpacity(0.9),

                  child: Center(
                    child: Padding(
                      padding:
                      const EdgeInsets.all(20),

                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          Icon(
                            Icons.location_off_outlined,
                            size: 40,
                            color: Colors.red.shade600,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            _locationError!,
                            textAlign: TextAlign.center,

                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF607D8B),
                            ),
                          ),

                          const SizedBox(height: 10),

                          OutlinedButton.icon(
                            onPressed:
                            _getCurrentLocation,

                            icon: const Icon(
                              Icons.refresh,
                            ),

                            label: const Text(
                              'Retry',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // ==================================================
            // LOCATION INFO
            // ==================================================

            if (_currentPosition != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,

                child: Container(
                  padding:
                  const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(12),

                    boxShadow: [
                      BoxShadow(
                        color:
                        Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                      ),
                    ],
                  ),

                  child: Row(
                    children: [

                      Container(
                        width: 40,
                        height: 40,

                        decoration: BoxDecoration(
                          color:
                          const Color(0xFFE8F5E9),
                          borderRadius:
                          BorderRadius.circular(10),
                        ),

                        child: const Icon(
                          Icons.my_location,
                          color: Colors.green,
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            const Text(
                              'Current Location',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight:
                                FontWeight.bold,
                                color:
                                Color(0xFF263238),
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color:
                                Color(0xFF607D8B),
                              ),
                            ),

                            Text(
                              'Lng: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color:
                                Color(0xFF607D8B),
                              ),
                            ),
                          ],
                        ),
                      ),

                      IconButton(
                        onPressed:
                        _getCurrentLocation,

                        icon: const Icon(
                          Icons.refresh,
                          color:
                          Color(0xFF1565C0),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ==================================================
            // JOB LOCATION LABEL
            // ==================================================

            Positioned(
              top: 12,
              left: 12,

              child: Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(10),

                  boxShadow: [
                    BoxShadow(
                      color:
                      Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                    ),
                  ],
                ),

                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: Color(0xFF1565C0),
                    ),

                    SizedBox(width: 6),

                    Text(
                      'Job Location',
                      style: TextStyle(
                        fontWeight:
                        FontWeight.w600,
                        color:
                        Color(0xFF263238),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _attachments() {
    final attachments = [
      'job_document.pdf',
      'site_photo.jpg',
      'work_report.pdf',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        children: attachments.map((file) {
          return ListTile(
            contentPadding: EdgeInsets.zero,

            leading: Container(
              width: 42,
              height: 42,

              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius:
                BorderRadius.circular(10),
              ),

              child: Icon(
                _fileIcon(file),
                color: const Color(0xFF1565C0),
              ),
            ),

            title: Text(
              file,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),

            trailing: IconButton(
              icon: const Icon(
                Icons.download_outlined,
                color: Color(0xFF1565C0),
              ),

              onPressed: () {
                _showMessage(
                  'Download feature will be added later.',
                );
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _fileIcon(String file) {
    if (file.endsWith('.jpg') ||
        file.endsWith('.png') ||
        file.endsWith('.jpeg')) {
      return Icons.image_outlined;
    }

    if (file.endsWith('.pdf')) {
      return Icons.picture_as_pdf_outlined;
    }

    return Icons.insert_drive_file_outlined;
  }



  Widget _sectionTitle(
      String title,
      IconData icon,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          size: 21,
          color: const Color(0xFF1565C0),
        ),

        const SizedBox(width: 8),

        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF263238),
          ),
        ),
      ],
    );
  }


  Color _statusColor() {
    switch (_currentStatus) {
      case 'completed':
        return Colors.green;

      case 'active':
        return Colors.orange;

      default:
        return Colors.purple;
    }
  }



  IconData _statusIcon() {
    switch (_currentStatus) {
      case 'completed':
        return Icons.check_circle_rounded;

      case 'active':
        return Icons.engineering_rounded;

      default:
        return Icons.pending_actions_rounded;
    }
  }
  Future<void> _captureImage() async {
    try {
      final service = ImageUploadService(
        Dio(),
      );

      final image =
      await service.captureImage();

      if (image == null) {
        return;
      }

      setState(() {
        _selectedImage = image;
        _uploadError = null;
        _uploadProgress = 0.0;
      });
    } catch (e) {
      _showMessage(
        'Image capture failed',
        isError: true,
      );
    }
  }
  Future<void> _uploadImage() async {
    if (_selectedImage == null) {
      _showMessage(
        'Please capture an image first',
        isError: true,
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _uploadError = null;
    });

    try {
      final service = ImageUploadService(
        Dio(),
      );

      await service.uploadImageWithRetry(
        jobId: job.id,
        image: _selectedImage!,
        onProgress: (progress) {
          if (!mounted) {
            return;
          }

          setState(() {
            _uploadProgress = progress;
          });
        },
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isUploading = false;
        _uploadProgress = 1.0;
      });

      _showMessage(
        'Image uploaded successfully',
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isUploading = false;
        _uploadError =
        'Image upload failed';
      });

      _showMessage(
        'Image upload failed',
        isError: true,
      );
    }
  }
  Future<void> _retryUpload() async {
    if (_selectedImage == null) {
      return;
    }

    await _uploadImage();
  }
  Widget _imageUploadSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [



          if (_selectedImage != null) ...[
            ClipRRect(
              borderRadius:
              BorderRadius.circular(12),
              child: Image.file(
                _selectedImage!,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 14),
          ],



          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
              _isUploading
                  ? null
                  : _captureImage,
              icon: const Icon(
                Icons.camera_alt_outlined,
              ),
              label: const Text(
                'Capture Image',
              ),
            ),
          ),



          if (_selectedImage != null) ...[
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                _isUploading
                    ? null
                    : _uploadImage,
                icon: const Icon(
                  Icons.cloud_upload_outlined,
                ),
                label: const Text(
                  'Upload Image',
                ),
              ),
            ),
          ],


          if (_isUploading) ...[
            const SizedBox(height: 18),

            Row(
              children: [
                const Text(
                  'Uploading...',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),

                const Spacer(),

                Text(
                  '${(_uploadProgress * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            LinearProgressIndicator(
              value: _uploadProgress,
              minHeight: 7,
              borderRadius:
              BorderRadius.circular(10),
            ),
          ],



          if (_uploadError != null &&
              !_isUploading) ...[
            const SizedBox(height: 14),

            Container(
              padding:
              const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                Colors.red.shade50,
                borderRadius:
                BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color:
                    Colors.red.shade700,
                  ),

                  const SizedBox(width: 8),

                  const Expanded(
                    child: Text(
                      'Image upload failed.',
                      style: TextStyle(
                        fontSize: 13,
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed:
                    _retryUpload,
                    child: const Text(
                      'Retry',
                    ),
                  ),
                ],
              ),
            ),
          ],

  

          if (_uploadProgress == 1.0 &&
              _uploadError == null &&
              !_isUploading) ...[
            const SizedBox(height: 12),

            const Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                ),

                SizedBox(width: 8),

                Text(
                  'Image uploaded successfully',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  Future<void> _getCurrentLocation() async {
    if (!mounted) return;

    setState(() {
      _isLocationLoading = true;
      _locationError = null;
    });

    try {
      bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Location service is disabled. Please enable GPS.',
        );
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
        await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception(
          'Location permission denied.',
        );
      }

      if (permission ==
          LocationPermission.deniedForever) {
        throw Exception(
          'Location permission permanently denied. '
              'Please enable it from settings.',
        );
      }

      final position =
      await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _currentPosition = position;
        _isLocationLoading = false;
        _locationError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLocationLoading = false;
        _locationError = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }
}