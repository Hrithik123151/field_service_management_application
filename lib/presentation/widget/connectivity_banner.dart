import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityBanner extends StatefulWidget {
  final Widget child;

  const ConnectivityBanner({
    super.key,
    required this.child,
  });

  @override
  State<ConnectivityBanner> createState() =>
      _ConnectivityBannerState();
}

class _ConnectivityBannerState
    extends State<ConnectivityBanner> {

  StreamSubscription<List<ConnectivityResult>>?
  _connectivitySubscription;

  bool _isOffline = false;
  bool _showBackOnline = false;

  @override
  void initState() {
    super.initState();

    _checkInitialConnection();

    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen(
          _onConnectivityChanged,
        );
  }

  Future<void> _checkInitialConnection() async {
    final result =
    await Connectivity().checkConnectivity();

    _updateConnection(result);
  }

  void _onConnectivityChanged(
      List<ConnectivityResult> result,
      ) {
    _updateConnection(result);
  }

  void _updateConnection(
      List<ConnectivityResult> result,
      ) {
    final offline =
    result.contains(ConnectivityResult.none);

    if (!mounted) {
      return;
    }

    if (offline) {
      setState(() {
        _isOffline = true;
        _showBackOnline = false;
      });
    } else {
      if (_isOffline) {
        setState(() {
          _isOffline = false;
          _showBackOnline = true;
        });

        Future.delayed(
          const Duration(seconds: 2),
              () {
            if (!mounted) {
              return;
            }

            setState(() {
              _showBackOnline = false;
            });
          },
        );
      }
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,

        if (_isOffline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Material(
                color: Colors.red,
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off,
                        color: Colors.white,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'You are offline',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        if (_showBackOnline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Material(
                color: Colors.green,
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi,
                        color: Colors.white,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Back online',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}