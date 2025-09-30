import 'package:flutter_riverpod/legacy.dart';

enum VisualMode { bars, circular, line, spectrogram, particles, geometric }

final visualModeProvider = StateProvider<VisualMode>((_) => VisualMode.bars);
