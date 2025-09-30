import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../presentation/controllers/visualizer_controller.dart';
import '../presentation/controllers/mode_provider.dart';
import 'widgets/visualizer_canvas.dart';

class VisualizerScreen extends ConsumerWidget {
  const VisualizerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(visualizerControllerProvider);
    final mode = ref.watch(visualModeProvider);
    final ctrl = ref.read(visualizerControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Waves in real time'),
        actions: [
          IconButton(
            tooltip: st.playing ? 'Pausar' : 'Reproducir',
            icon: Icon(st.playing ? Icons.pause : Icons.play_arrow),
            onPressed: () => ctrl.playPause(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Canvas principal
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: const Color(0xFF12141A),
                  child: VisualizerCanvas(
                    mode: mode,
                    time: st.time,
                    freqs: st.freqs,
                    spectrogram: st.spectrogram,
                  ),
                ),
              ),
            ),
          ),
          // Controles inferiores
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ChipBtn(
                      'Mic',
                      Icons.mic,
                      st.micActive,
                      () => ctrl.startMic(),
                    ),
                    _ChipBtn(
                      'Archivo WAV',
                      Icons.audio_file,
                      st.fileName != null,
                      () => ctrl.pickWavAndPlay(),
                    ),
                    _ChipBtn('Stop', Icons.stop, false, () => ctrl.stopAll()),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  childAspectRatio: 3.6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    _ModeCard('Barras', VisualMode.bars, mode, ref),
                    _ModeCard('Circular', VisualMode.circular, mode, ref),
                    _ModeCard('Línea', VisualMode.line, mode, ref),
                    _ModeCard(
                      'Espectrograma',
                      VisualMode.spectrogram,
                      mode,
                      ref,
                    ),
                    _ModeCard('Partículas', VisualMode.particles, mode, ref),
                    _ModeCard('Geométrico', VisualMode.geometric, mode, ref),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _ChipBtn(this.label, this.icon, this.active, this.onTap);
  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
      ),
      selected: active,
      onSelected: (_) => onTap(),
    );
  }
}

class _ModeCard extends ConsumerWidget {
  final String label;
  final VisualMode value;
  final VisualMode current;
  const _ModeCard(this.label, this.value, this.current, thisRef);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(visualModeProvider) == value;
    return InkWell(
      onTap: () => ref.read(visualModeProvider.notifier).state = value,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.white10,
          ),
          color: const Color(0xFF141820),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
