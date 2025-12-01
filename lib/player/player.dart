import 'dart:typed_data';
import 'package:flutter_soloud/flutter_soloud.dart';

class Player {
  final int sampleRate;
  final Channels channels;
  dynamic _audioOutStream;
  SoundHandle? _handle;

  Player({this.sampleRate = 24000, this.channels = Channels.mono});

  Future<void> init() async {
    await SoLoud.instance.init(sampleRate: sampleRate, channels: channels);
  }

  Future<void> createBufferStream({
    BufferingType bufferingType = BufferingType.released,
    double bufferingTimeNeeds = 0.0,
    BufferType format = BufferType.s16le,
  }) async {
    _audioOutStream = SoLoud.instance.setBufferStream(
      bufferingType: bufferingType,
      bufferingTimeNeeds: bufferingTimeNeeds,
      format: format,
    );
  }

  /// Start playback of the current buffer stream. Returns the handle.
  Future<SoundHandle?> play() async {
    if (_audioOutStream == null) {
      await createBufferStream();
    }
    _handle = await SoLoud.instance.play(_audioOutStream);
    return _handle;
  }

  /// Add a chunk of audio data to the output stream.
  void addAudioChunk(Uint8List audioChunk) {
    if (_audioOutStream != null) {
      SoLoud.instance.addAudioDataStream(_audioOutStream, audioChunk);
    }
  }

  /// Signal that no more data will be added to the stream.
  void setDataEnded() {
    if (_audioOutStream != null) {
      SoLoud.instance.setDataIsEnded(_audioOutStream);
    }
  }

  /// Stop playback of the current handle (if any).
  Future<void> stop() async {
    if (_handle != null) {
      await SoLoud.instance.stop(_handle!);
      _handle = null;
    }
  }
}
