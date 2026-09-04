import 'dart:math';
import 'package:flutter/material.dart';

class WaveVisualizer extends StatefulWidget {
  final bool isPlaying;
  final Color color;

  const WaveVisualizer({
    super.key,
    required this.isPlaying,
    this.color = const Color(0xFF0DF5E3), // Mint color
  });

  @override
  State<WaveVisualizer> createState() => _WaveVisualizerState();
}

class _WaveVisualizerState extends State<WaveVisualizer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _baseHeights = [15, 30, 25, 45, 20, 35, 15, 28, 40, 22, 15, 30];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant WaveVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(_baseHeights.length, (index) {
            double scale = 0.3;
            if (widget.isPlaying) {
              final phase = (_controller.value * 2 * pi) + (index * 0.8);
              scale = 0.3 + 0.7 * (sin(phase).abs());
            }

            final height = _baseHeights[index] * scale;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 5,
              height: height.clamp(4.0, 50.0),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(widget.isPlaying ? 1.0 : 0.4),
                borderRadius: BorderRadius.circular(3),
                boxShadow: widget.isPlaying
                    ? [
                        BoxShadow(
                          color: widget.color.withOpacity(0.3),
                          blurRadius: 4,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
            );
          }),
        );
      },
    );
  }
}
