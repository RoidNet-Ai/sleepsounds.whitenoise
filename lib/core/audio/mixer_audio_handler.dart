import 'package:audio_service/audio_service.dart';

/// Owns the media notification / lock-screen controls for the sound mixer.
/// The mixer runs several plain just_audio players (one per active sound);
/// just_audio_background supports only one player, so audio_service is used
/// directly and this handler mirrors the combined state.
class MixerAudioHandler extends BaseAudioHandler {
  /// The single live handler once [AudioService.init] ran (null in tests).
  static MixerAudioHandler? instance;

  /// Wired by the audio backend provider to the mixer controller.
  Future<void> Function()? onPlayRequested;
  Future<void> Function()? onPauseRequested;
  Future<void> Function()? onStopRequested;

  /// Show the notification for [title] with the given play state.
  void publish({required bool playing, String title = 'Sleep sounds'}) {
    mediaItem.add(MediaItem(id: 'mix', title: title, artist: 'RoidNet'));
    playbackState.add(
      PlaybackState(
        controls: [
          playing ? MediaControl.pause : MediaControl.play,
          MediaControl.stop,
        ],
        systemActions: const {MediaAction.play, MediaAction.pause},
        androidCompactActionIndices: const [0, 1],
        processingState: AudioProcessingState.ready,
        playing: playing,
      ),
    );
  }

  /// Remove the notification and stop the foreground service.
  Future<void> end() async {
    playbackState.add(
      PlaybackState(processingState: AudioProcessingState.idle, playing: false),
    );
    await super.stop();
  }

  @override
  Future<void> play() async => onPlayRequested?.call();

  @override
  Future<void> pause() async => onPauseRequested?.call();

  @override
  Future<void> stop() async => onStopRequested?.call();
}
