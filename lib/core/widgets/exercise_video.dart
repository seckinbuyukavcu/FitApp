import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Origin the embedded player reports to YouTube. YouTube needs to know
/// which app embeds the player ("client identity"); without it Android
/// WebViews often show "Error 153 - video player configuration error".
/// The recommended value is https:// + the Android application id.
const _appOrigin = 'https://com.se380.fit_app';

/// Short vertical YouTube clip (a "Short") that shows how a movement is done.
/// The video is only cued, so nothing plays or makes sound until the user
/// taps it. If the embedded player fails, an "Open in YouTube" button is
/// shown instead.
class ExerciseVideo extends StatefulWidget {
  const ExerciseVideo({super.key, required this.videoId, this.maxHeight = 460});

  final String videoId;

  /// Shorts are 9:16, so the height decides the width (460 -> ~259 px).
  final double maxHeight;

  @override
  State<ExerciseVideo> createState() => _ExerciseVideoState();
}

class _ExerciseVideoState extends State<ExerciseVideo> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        // Suggested videos at the end come from the same channel only.
        strictRelatedVideos: true,
        playsInline: true,
        origin: _appOrigin,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  Future<void> _openInYoutube() async {
    final url = Uri.parse('https://www.youtube.com/shorts/${widget.videoId}');
    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open YouTube')));
    }
  }

  @override
  Widget build(BuildContext context) {
    const aspectRatio = 9 / 16;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: widget.maxHeight,
              maxWidth: widget.maxHeight * aspectRatio,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: aspectRatio,
                child: YoutubeValueBuilder(
                  controller: _controller,
                  builder: (context, value) {
                    if (value.hasError) {
                      return _VideoError(onOpen: _openInYoutube);
                    }
                    return YoutubePlayer(
                      controller: _controller,
                      aspectRatio: aspectRatio,
                      backgroundColor: Colors.black,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _openInYoutube,
          icon: const Icon(Icons.open_in_new, size: 16),
          label: const Text('Open in YouTube'),
        ),
      ],
    );
  }
}

class _VideoError extends StatelessWidget {
  const _VideoError({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off_outlined, color: colors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              "This video can't be played here.",
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onOpen,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('Open in YouTube'),
            ),
          ],
        ),
      ),
    );
  }
}
