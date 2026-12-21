import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundManager extends ChangeNotifier {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  static const _kMuted = 'bilsemgo_sound_muted';
  final AudioPlayer _player = AudioPlayer();

  bool isMuted = false;
  late final Uint8List _tapWav;
  late final Uint8List _correctWav;
  late final Uint8List _wrongWav;
  late final Uint8List _tickWav;
  late final Uint8List _winWav;
  bool _initialized = false;

  Future<void> load() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    isMuted = prefs.getBool(_kMuted) ?? false;

    _tapWav = _buildMelody([(520, 45, 0.25)]);
    _tickWav = _buildMelody([(780, 40, 0.22)]);
    _correctWav = _buildMelody([
      (523.25, 90, 0.35), // C5
      (659.25, 90, 0.35), // E5
      (783.99, 160, 0.38), // G5
    ]);
    _wrongWav = _buildMelody([
      (310, 120, 0.30),
      (245, 190, 0.28),
    ]);
    _winWav = _buildMelody([
      (523.25, 90, 0.35), // C5
      (659.25, 90, 0.35), // E5
      (783.99, 100, 0.35), // G5
      (1046.50, 260, 0.40), // C6
    ]);

    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleMute() async {
    isMuted = !isMuted;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMuted, isMuted);
    notifyListeners();
  }

  Future<void> _play(Uint8List bytes) async {
    if (isMuted || !_initialized) return;
    try {
      await _player.stop();
      await _player.play(BytesSource(bytes));
    } catch (_) {}
  }

  void playTap() => _play(_tapWav);
  void playTick() => _play(_tickWav);
  void playCorrect() => _play(_correctWav);
  void playWrong() => _play(_wrongWav);
  void playWin() => _play(_winWav);

  Uint8List _buildMelody(List<(double freq, int ms, double vol)> notes) {
    const sampleRate = 22050;
    final pcm = <int>[];

    for (final (freq, ms, vol) in notes) {
      final count = (sampleRate * ms / 1000).round();
      for (int i = 0; i < count; i++) {
        final t = i / sampleRate;
        // Yumuşak giriş/çıkış (fade in/out) ile pürüzsüz ses
        final envIn = min(1.0, i / (sampleRate * 0.01));
        final envOut = min(1.0, (count - i) / (sampleRate * 0.025));
        final env = envIn * envOut;
        final sample = sin(2 * pi * freq * t) * vol * env;
        final val = (sample * 32767).round().clamp(-32768, 32767);
        pcm.add(val & 0xFF);
        pcm.add((val >> 8) & 0xFF);
      }
    }

    final dataSize = pcm.length;
    final header = ByteData(44);
    void writeStr(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        header.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeStr(0, 'RIFF');
    header.setUint32(4, 36 + dataSize, Endian.little);
    writeStr(8, 'WAVE');
    writeStr(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little); // PCM
    header.setUint16(22, 1, Endian.little); // Mono
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    writeStr(36, 'data');
    header.setUint32(40, dataSize, Endian.little);

    final out = Uint8List(44 + dataSize);
    out.setRange(0, 44, header.buffer.asUint8List());
    out.setRange(44, 44 + dataSize, pcm);
    return out;
  }
}
