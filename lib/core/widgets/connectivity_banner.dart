import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection_container.dart';
import '../../core/network/network_info.dart';

/// Wrap any screen's body with this to show a live connectivity banner.
/// It listens to the network stream and animates in/out automatically.
class ConnectivityBanner extends StatefulWidget {
  final Widget child;

  const ConnectivityBanner({super.key, required this.child});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _heightAnimation;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _heightAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    // Subscribe to live connectivity changes
    sl<NetworkInfo>().onConnectivityChanged.listen((connected) {
      if (!mounted) return;
      setState(() => _isConnected = connected);
      if (!connected) {
        _controller.forward();
      } else {
        // Keep banner visible briefly before hiding
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _controller.reverse();
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Animated connectivity banner
        SizeTransition(
          sizeFactor: _heightAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            color: _isConnected ? Colors.green : Colors.red.shade700,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  _isConnected ? 'Back online' : 'No internet connection',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Main content
        Expanded(child: widget.child),
      ],
    );
  }
}