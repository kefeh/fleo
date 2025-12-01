import 'package:record/record.dart';

class Recorder {
  final RecordConfig recordConfig;
  final AudioRecorder _recorder = AudioRecorder();

  Recorder({RecordConfig? config})
      : recordConfig = config ??
            RecordConfig(
              encoder: AudioEncoder.pcm16bits,
              sampleRate: 16000,
              numChannels: 1,
              echoCancel: true,
              noiseSuppress: true,
            );

  Future<bool> hasPermission() async {
    return await _recorder.hasPermission();
  }

  /// Starts the audio stream and returns a broadcast stream if available.
  Future<Stream<dynamic>?> startStream() async {
    final stream = await _recorder.startStream(recordConfig);
    return stream.asBroadcastStream();
  }

  /// Stops the audio stream if running.
  Future<void> stopStream() async {
    await _recorder.stop();
  }
}
