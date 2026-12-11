import 'dart:io';
import 'package:flutter/material.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';

class AppVideoController {
  final int index;
  final String videoUrl;

  BetterPlayerController? betterPlayerController;
  VideoPlayerController? videoPlayerController;

  bool get isIOS => Platform.isIOS;

  AppVideoController({required this.index, required this.videoUrl});

  // ---------------------------------------------------------------------------
  // Prefetch (bytes only, no decoder) for videos beyond the live player window
  // ---------------------------------------------------------------------------
  static final Set<String> _prefetching = {};
  static BetterPlayerController? _androidPrefetcher;

  static BetterPlayerDataSource _buildDataSource(String url) {
    final isHls = url.contains('.m3u8');
    final isDash = url.contains('.mpd');
    return BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      url,
      videoFormat: isHls
          ? BetterPlayerVideoFormat.hls
          : (isDash ? BetterPlayerVideoFormat.dash : null),
      useAsmsSubtitles: false,
      useAsmsTracks: true,
      useAsmsAudioTracks: true,
      cacheConfiguration: const BetterPlayerCacheConfiguration(
        useCache: true,
        maxCacheSize: 300 * 1024 * 1024,
        maxCacheFileSize: 50 * 1024 * 1024,
      ),
      bufferingConfiguration: const BetterPlayerBufferingConfiguration(
        minBufferMs: 2500,
        maxBufferMs: 10000,
        bufferForPlaybackMs: 500,
        bufferForPlaybackAfterRebufferMs: 1500,
      ),
    );
  }

  /// Downloads/caches the video bytes so a later player starts instantly.
  static Future<void> prefetch(String url) async {
    if (url.isEmpty || _prefetching.contains(url)) return;
    _prefetching.add(url);
    try {
      if (Platform.isIOS) {
        final cache = DefaultCacheManager();
        final cached = await cache.getFileFromCache(url);
        if (cached == null) {
          await cache.downloadFile(url);
        }
      } else {
        // Warms the same ExoPlayer cache used by the real players.
        // NOTE: verify preCache exists in your better_player_plus version.
        _androidPrefetcher ??=
            BetterPlayerController(const BetterPlayerConfiguration());
        await _androidPrefetcher!.preCache(_buildDataSource(url));
      }
    } catch (e) {
      debugPrint('Prefetch failed for $url: $e');
    } finally {
      _prefetching.remove(url);
    }
  }

  Future<void> initialize({required VoidCallback onInitialized}) async {
    if (isIOS) {
      try {
        // Play from the local cache file when prefetched, else stream.
        final cached = await DefaultCacheManager().getFileFromCache(videoUrl);
        videoPlayerController = cached != null
            ? VideoPlayerController.file(cached.file)
            : VideoPlayerController.networkUrl(Uri.parse(videoUrl));
        if (cached == null) {
          // Fire and forget: next time this video is opened it's local.
          DefaultCacheManager().downloadFile(videoUrl).catchError((_) {});
        }
        await videoPlayerController!.initialize();
        videoPlayerController!.setLooping(true);
        onInitialized();
      } catch (e) {
        debugPrint('iOS Video init error: $e');
      }
    } else {
      final dataSource = _buildDataSource(videoUrl);

      betterPlayerController = BetterPlayerController(
        const BetterPlayerConfiguration(
          autoPlay: false,
          looping: true,
          fit: BoxFit.cover,
          expandToFill: true,
          aspectRatio: 9 / 16,
          handleLifecycle: false,
          autoDispose: false,
          allowedScreenSleep: false,
          controlsConfiguration: BetterPlayerControlsConfiguration(
            showControls: false,
            loadingWidget: SizedBox.shrink(),
          ),
        ),
        betterPlayerDataSource: dataSource,
      );

      betterPlayerController!.addEventsListener((event) {
        if (event.betterPlayerEventType == BetterPlayerEventType.initialized) {
          onInitialized();
        }
      });
    }
  }

  bool get isInitialized {
    if (isIOS) {
      return videoPlayerController?.value.isInitialized ?? false;
    } else {
      return betterPlayerController?.videoPlayerController?.value.initialized ??
          false;
    }
  }

  bool get isPlaying {
    if (isIOS) {
      return videoPlayerController?.value.isPlaying ?? false;
    } else {
      return betterPlayerController?.videoPlayerController?.value.isPlaying ??
          false;
    }
  }

  bool get isBuffering {
    if (isIOS) {
      return videoPlayerController?.value.isBuffering ?? false;
    } else {
      return betterPlayerController?.videoPlayerController?.value.isBuffering ??
          false;
    }
  }

  Duration get position {
    if (isIOS) {
      return videoPlayerController?.value.position ?? Duration.zero;
    } else {
      return betterPlayerController?.videoPlayerController?.value.position ??
          Duration.zero;
    }
  }

  Duration? get duration {
    if (isIOS) {
      return videoPlayerController?.value.duration;
    } else {
      return betterPlayerController?.videoPlayerController?.value.duration;
    }
  }

  Size get size {
    if (isIOS) {
      return videoPlayerController?.value.size ?? const Size(1080, 1920);
    } else {
      return betterPlayerController?.videoPlayerController?.value.size ??
          const Size(1080, 1920);
    }
  }

  void addListener(VoidCallback listener) {
    if (isIOS) {
      videoPlayerController?.addListener(listener);
    } else {
      betterPlayerController?.videoPlayerController?.addListener(listener);
    }
  }

  void removeListener(VoidCallback listener) {
    if (isIOS) {
      videoPlayerController?.removeListener(listener);
    } else {
      betterPlayerController?.videoPlayerController?.removeListener(listener);
    }
  }

  void play() {
    if (isIOS) {
      videoPlayerController?.play();
    } else {
      betterPlayerController?.play();
    }
  }

  void pause() {
    if (isIOS) {
      videoPlayerController?.pause();
    } else {
      betterPlayerController?.pause();
    }
  }

  void seekTo(Duration position) {
    if (isIOS) {
      videoPlayerController?.seekTo(position);
    } else {
      betterPlayerController?.seekTo(position);
    }
  }

  void setVolume(double volume) {
    if (isIOS) {
      videoPlayerController?.setVolume(volume);
    } else {
      betterPlayerController?.setVolume(volume);
    }
  }

  void dispose() {
    if (isIOS) {
      videoPlayerController?.dispose();
    } else {
      betterPlayerController?.dispose(forceDispose: true);
    }
  }
}