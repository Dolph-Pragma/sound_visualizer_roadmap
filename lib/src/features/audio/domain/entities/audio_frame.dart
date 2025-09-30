class AudioFrame {
  final List<double> samples; // mono
  final int sampleRate;
  AudioFrame({required this.samples, required this.sampleRate});
}
