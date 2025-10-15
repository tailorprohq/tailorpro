import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class SeamlessLoopVideo extends StatefulWidget {
  final String assetPath;
  final double playbackSpeed;
  final double crossfadeSeconds;

  const SeamlessLoopVideo({
    super.key,
    required this.assetPath,
    this.playbackSpeed = 1.0,
    this.crossfadeSeconds = 0.8,
  });

  @override
  State<SeamlessLoopVideo> createState() => _SeamlessLoopVideoState();
}

class _SeamlessLoopVideoState extends State<SeamlessLoopVideo> {
  late VideoPlayerController _controllerA;
  late VideoPlayerController _controllerB;
  bool _showA = true;

  @override
  void initState() {
    super.initState();
    _controllerA = VideoPlayerController.asset(widget.assetPath);
    _controllerB = VideoPlayerController.asset(widget.assetPath);

    _initializeControllers();
  }

  Future<void> _initializeControllers() async {
    await _controllerA.initialize();
    await _controllerB.initialize();

    _controllerA
      ..setLooping(false)
      ..setVolume(0)
      ..setPlaybackSpeed(widget.playbackSpeed)
      ..play();

    // Schedule the fade and swap cycle
    _controllerA.addListener(_handleLoop);
  }

  void _handleLoop() async {
    final duration = _controllerA.value.duration;
    final position = _controllerA.value.position;

    // When nearing the end, start fading in the next video
    if (duration.inMilliseconds - position.inMilliseconds <
        (widget.crossfadeSeconds * 1000)) {
      _controllerA.removeListener(_handleLoop);
      _startCrossfade();
    }
  }

  Future<void> _startCrossfade() async {
    final nextController = _showA ? _controllerB : _controllerA;

    await nextController.seekTo(Duration.zero);
    nextController
      ..setLooping(false)
      ..setVolume(0)
      ..setPlaybackSpeed(widget.playbackSpeed)
      ..play();

    setState(() => _showA = !_showA);

    // Reattach listener to new "active" controller
    (_showA ? _controllerA : _controllerB).addListener(_handleLoop);
  }

  @override
  void dispose() {
    _controllerA.dispose();
    _controllerB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controllerA.value.isInitialized) {
      return const SizedBox.expand(child: ColoredBox(color: Colors.black));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedOpacity(
          opacity: _showA ? 1.0 : 0.0,
          duration:
              Duration(milliseconds: (widget.crossfadeSeconds * 1000).toInt()),
          child: VideoPlayer(_controllerA),
        ),
        AnimatedOpacity(
          opacity: _showA ? 0.0 : 1.0,
          duration:
              Duration(milliseconds: (widget.crossfadeSeconds * 1000).toInt()),
          child: VideoPlayer(_controllerB),
        ),
      ],
    );
  }
}
