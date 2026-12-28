import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'models.dart';

class VideoSlide extends StatefulWidget {
  final VideoItem item;
  final bool isActive; // true only for the page currently on screen
  final VoidCallback onCompleted;

  const VideoSlide({
    super.key,
    required this.item,
    required this.isActive,
    required this.onCompleted,
  });

  @override
  State<VideoSlide> createState() => _VideoSlideState();
}

class _VideoSlideState extends State<VideoSlide> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;
  bool _muted = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.item.lesson.videoAsset);
    _controller.addListener(_onTick);
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      if (widget.isActive) _controller.play();
    }).catchError((Object e) {
      if (mounted) setState(() => _failed = true);
    });
  }

  void _onTick() {
    if (!mounted) return;
    if (_controller.value.isCompleted && !_finished) {
      _finished = true;
      widget.onCompleted();
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant VideoSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready) return;
    if (widget.isActive && !oldWidget.isActive) {
      // The page just came on screen: start from the beginning.
      _controller.seekTo(Duration.zero).then((_) {
        if (!mounted) return;
        _controller.play();
        setState(() => _finished = false);
      });
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller.pause();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _replay() async {
    await _controller.seekTo(Duration.zero);
    await _controller.play();
    if (mounted) setState(() => _finished = false);
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    _controller.setVolume(_muted ? 0 : 1);
  }

  void _togglePlay() {
    if (_controller.value.isPlaying) {
      _controller.pause();
    } else {
      _controller.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const Center(
        child: Text(
          'Could not load this video',
          style: TextStyle(color: Colors.white),
        ),
      );
    }
    if (!_ready) {
      return const Center(child: CircularProgressIndicator());
    }
    final size = _controller.value.size;
    final playing = _controller.value.isPlaying;
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: _togglePlay,
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          ),
        ),
        if (!playing && !_finished)
          const IgnorePointer(
            child: Center(
              child: Icon(Icons.play_arrow, size: 96, color: Colors.white70),
            ),
          ),
        if (_finished)
          Container(
            color: Colors.black54,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 64, color: Colors.greenAccent),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _replay,
                    icon: const Icon(Icons.replay),
                    label: const Text('Replay'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Swipe up for the next one',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const Icon(Icons.keyboard_arrow_up, color: Colors.white, size: 32),
                ],
              ),
            ),
          ),
        Positioned(
          right: 12,
          bottom: 90,
          child: IconButton(
            onPressed: _toggleMute,
            icon: Icon(
              _muted ? Icons.volume_off : Icons.volume_up,
              color: Colors.white,
            ),
            style: IconButton.styleFrom(backgroundColor: Colors.black45),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 28,
          child: VideoProgressIndicator(_controller, allowScrubbing: true),
        ),
      ],
    );
  }
}