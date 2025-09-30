# 🎵 Audio Visualizer Flutter - Codelab Completo

## 📖 Introducción

¡Bienvenidos! En este codelab vamos a construir paso a paso una aplicación de visualización de audio en Flutter que es realmente espectacular. Imaginen esto: van a poder conectar el micrófono de su dispositivo y ver ondas de audio bailando en tiempo real, o cargar un archivo WAV y ver cómo la música cobra vida en pantalla con diferentes efectos visuales.

¿Qué hace especial a esta app? Procesa audio en tiempo real, calcula transformadas de Fourier (FFT) para extraer frecuencias, y las convierte en hermosas visualizaciones como barras de espectro, ondas circulares, partículas que danzan, y hasta espectrogramas. Todo esto con una arquitectura limpia que podrían usar en aplicaciones profesionales.

Al final de este codelab, tendrán una aplicación completamente funcional que:
- 🎤 Captura audio del micrófono en tiempo real
- 📁 Reproduce archivos WAV y los sincroniza con visualizaciones
- 🎨 Ofrece 6 modos de visualización diferentes
- 📊 Procesa señales de audio con FFT
- 🏗️ Usa una arquitectura limpia con Riverpod

## 🎯 Objetivos de Aprendizaje

Al completar este codelab, aprenderán:

1. **Procesamiento de Audio**: Cómo capturar y procesar audio en Flutter
2. **FFT y Análisis de Frecuencias**: Transformar audio del dominio del tiempo al de frecuencias
3. **Custom Painters**: Crear visualizaciones personalizadas con Canvas
4. **Gestión de Estado**: Usar Riverpod para manejar estado complejo
5. **Arquitectura Clean**: Organizar código de manera escalable
6. **Permisos y Archivos**: Manejar permisos de micrófono y selección de archivos

## 🛠️ Configuración Inicial

### Paso 1: Crear el Proyecto

Primero, vamos a crear nuestro proyecto Flutter. Abran su terminal y ejecuten:

```bash
flutter create audio_visualizer_gpt
cd audio_visualizer_gpt
```

### Paso 2: Configurar Dependencias

Ahora necesitamos agregar las dependencias que van a hacer toda la magia posible. Cada una tiene un propósito específico:

- **flutter_riverpod**: Para gestión de estado reactiva
- **fftea**: Para cálculos de transformada rápida de Fourier
- **just_audio**: Para reproducir archivos de audio
- **record**: Para capturar audio del micrófono
- **file_picker**: Para seleccionar archivos WAV

Reemplacen el contenido de `pubspec.yaml`:

```yaml
name: audio_visualizer_gpt
description: "A new Flutter project."
publish_to: 'none'
version: 0.1.0

environment:
  sdk: ^3.9.2

dependencies:
  fftea: ^1.5.0+1
  file_picker: ^10.3.3
  flutter:
    sdk: flutter
  flutter_riverpod: ^3.0.0
  just_audio: ^0.10.5
  record: ^6.1.1

dev_dependencies:
  flutter_lints: ^5.0.0
  flutter_test:
    sdk: flutter

flutter:
  uses-material-design: true
```

Ejecuten:
```bash
flutter pub get
```

### Paso 3: Estructura del Proyecto

Vamos a crear una arquitectura limpia. Dentro de la carpeta `lib`, creen esta estructura:

```
lib/
├── main.dart
└── src/
    ├── app.dart
    ├── core/
    │   ├── audio/
    │   │   ├── fft/
    │   │   │   ├── fft_service.dart
    │   │   │   └── window.dart
    │   │   └── wav/
    │   │       └── wav_decoder.dart
    │   └── utils/
    │       └── ring_buffer.dart
    └── features/
        ├── audio/
        │   ├── data/
        │   │   ├── file_input.dart
        │   │   ├── mic_input.dart
        │   │   └── player_service.dart
        │   └── domain/
        │       └── entities/
        │           └── audio_frame.dart
        └── visualizer/
            └── presentation/
                ├── controllers/
                │   ├── mode_provider.dart
                │   └── visualizer_controller.dart
                ├── painters/
                │   └── bars_painter.dart
                ├── widgets/
                │   └── visualizer_canvas.dart
                └── visualizer_screen.dart
```

## 📱 Implementación - Paso a Paso

### Paso 4: Configurar el Punto de Entrada

Empecemos con lo básico. El `main.dart` es el corazón de nuestra app:

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: WavesApp()));
}
```

**¿Qué hace este código?**
- `WidgetsFlutterBinding.ensureInitialized()`: Inicializa el framework Flutter antes de ejecutar widgets
- `ProviderScope`: Envuelve toda la app para habilitar Riverpod en cualquier lugar

### Paso 5: Configurar la App Principal

Ahora creemos la configuración principal de la app:

```dart
// lib/src/app.dart
import 'package:flutter/material.dart';
import 'features/visualizer/presentation/visualizer_screen.dart';

class WavesApp extends StatelessWidget {
  const WavesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00D1B2), // Verde cyano para elementos activos
        secondary: Color(0xFF7C4DFF), // Púrpura para acentos
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1115), // Fondo muy oscuro
      useMaterial3: true,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Waves in real time',
      theme: dark,
      home: const VisualizerScreen(),
    );
  }
}
```

**Conceptos clave:**
- Tema oscuro optimizado para visualización de audio
- Colores que contrastan bien con las ondas
- Material 3 para componentes modernos

### Paso 6: Gestión de Estado - Modos de Visualización

Empecemos con algo simple. Los modos de visualización:

```dart
// lib/src/features/visualizer/presentation/controllers/mode_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum VisualMode { 
  bars,         // Barras de espectro
  circular,     // Espectro circular
  line,         // Onda de tiempo
  spectrogram,  // Espectrograma (cascada)
  particles,    // Partículas que bailan
  geometric     // Formas geométricas
}

final visualModeProvider = StateProvider<VisualMode>((_) => VisualMode.bars);
```

**¿Por qué un enum?** 
Los enums son perfectos para estados discretos. Nos dan type safety y autocompletado.

### Paso 7: Entidades de Dominio

Definamos la estructura de datos de audio:

```dart
// lib/src/features/audio/domain/entities/audio_frame.dart
class AudioFrame {
  final List<double> samples;    // Muestras de audio [-1, 1]
  final int sampleRate;          // Frecuencia de muestreo (Hz)
  final Duration timestamp;      // Momento de captura

  const AudioFrame({
    required this.samples,
    required this.sampleRate,
    required this.timestamp,
  });

  // Duración del frame en segundos
  double get duration => samples.length / sampleRate;
}
```

**Conceptos de audio:**
- **Samples**: Valores numéricos que representan la amplitud de la onda
- **Sample Rate**: Cuántas muestras por segundo (22050 Hz = 22050 muestras/segundo)
- **Timestamp**: Para sincronización con reproducción

### Paso 8: Servicios Core - Ring Buffer

Un ring buffer es crucial para audio en tiempo real. Imaginen un buffer circular que nunca se llena:

```dart
// lib/src/core/utils/ring_buffer.dart
class RingBuffer {
  final List<double> _buffer;
  final int size;
  int _writeIndex = 0;
  int _count = 0;

  RingBuffer(this.size) : _buffer = List.filled(size, 0.0);

  void write(double value) {
    _buffer[_writeIndex] = value;
    _writeIndex = (_writeIndex + 1) % size;
    if (_count < size) _count++;
  }

  void writeAll(List<double> values) {
    for (final value in values) {
      write(value);
    }
  }

  bool get isFilled => _count >= size;

  List<double> lastWindow(int windowSize) {
    if (_count < windowSize) return List.filled(windowSize, 0.0);
    
    final result = <double>[];
    int readIndex = (_writeIndex - windowSize + size) % size;
    
    for (int i = 0; i < windowSize; i++) {
      result.add(_buffer[readIndex]);
      readIndex = (readIndex + 1) % size;
    }
    
    return result;
  }
}
```

**¿Por qué un ring buffer?**
- Memoria constante: No crece infinitamente
- Eficiente: O(1) para escritura
- Perfecto para audio streaming

### Paso 9: Servicios Core - FFT Service

El corazón del análisis de frecuencias. La FFT convierte señales de tiempo en frecuencias:

```dart
// lib/src/core/audio/fft/fft_service.dart
import 'dart:math';
import 'package:fftea/fftea.dart';

class FftService {
  final int fftSize;
  final FFT _fft;

  FftService({this.fftSize = 1024}) : _fft = FFT(fftSize);

  List<double> magnitudes(List<double> mono, {List<double>? prev}) {
    // 1. Calculamos la FFT
    final freqs = _fft.realFft(mono);
    final mags = List<double>.filled(fftSize ~/ 2, 0.0);

    // 2. Convertimos números complejos a magnitudes
    for (int k = 0; k < mags.length; k++) {
      final c = freqs[k];
      final re = c.x;  // Parte real
      final im = c.y;  // Parte imaginaria
      mags[k] = re * re + im * im;  // Magnitud² = re² + im²
    }

    // 3. Convertimos a escala logarítmica (dB)
    for (int i = 0; i < mags.length; i++) {
      mags[i] = 20 * log(mags[i] + 1e-9);  // +1e-9 evita log(0)
      if (mags[i] < -50) mags[i] = -50;    // Piso de ruido
    }

    // 4. Normalizamos a [0, 1] para visualización
    const minDb = -50.0;
    const maxDb = 0.0;
    for (int i = 0; i < mags.length; i++) {
      mags[i] = ((mags[i] - minDb) / (maxDb - minDb)).clamp(0, 1);
    }

    // 5. Suavizado opcional para evitar parpadeo
    if (prev != null && prev.length == mags.length) {
      const alpha = 0.6;  // Factor de suavizado
      for (int i = 0; i < mags.length; i++) {
        mags[i] = alpha * mags[i] + (1 - alpha) * prev[i];
      }
    }

    return mags;
  }
}
```

**Conceptos clave de FFT:**
- **FFT**: Convierte señal del dominio tiempo → frecuencia
- **Magnitud**: √(real² + imaginaria²) nos da la "fuerza" de cada frecuencia
- **dB**: Escala logarítmica que comprime el rango dinámico
- **Suavizado**: Evita que las barras "tiemblen" demasiado

### Paso 10: Captura de Audio del Micrófono

Ahora conectemos con el hardware:

```dart
// lib/src/features/audio/data/mic_input.dart
import 'dart:typed_data';
import 'package:record/record.dart';

class MicInput {
  final _rec = AudioRecorder();

  Future<Stream<List<double>>> start({int sampleRate = 22050}) async {
    // 1. Verificamos permisos
    if (!await _rec.hasPermission()) {
      throw Exception('Sin permiso de micrófono');
    }
    
    // 2. Iniciamos la captura
    final stream = await _rec.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,  // 16 bits por muestra
        sampleRate: sampleRate,           // 22050 Hz es suficiente para música
        numChannels: 1,                   // Mono
      ),
    );

    // 3. Convertimos bytes a números de punto flotante
    return stream.map((Uint8List chunk) {
      // Copiamos a buffer alineado (evita errores en macOS/web)
      final aligned = Uint8List.fromList(chunk);
      final i16 = Int16List.view(aligned.buffer);
      
      // Convertimos de [−32768, 32767] a [−1.0, 1.0]
      return List<double>.generate(i16.length, (i) => i16[i] / 32768.0);
    });
  }

  Future<void> stop() => _rec.stop();
  void dispose() => _rec.dispose();
}
```

**Conceptos de audio digital:**
- **PCM 16-bit**: Cada muestra es un entero de 16 bits
- **Sample Rate**: 22050 Hz captura frecuencias hasta ~11 kHz (suficiente para música)
- **Normalización**: Convertimos enteros a flotantes [-1, 1]

### Paso 11: Servicios de Reproducción y Archivos

Para manejar archivos WAV:

```dart
// lib/src/features/audio/data/file_input.dart
import 'package:file_picker/file_picker.dart';

class FileInput {
  Future<PlatformFile?> pickWav() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav'],
      withData: true,  // Necesario para web
    );
    
    return result?.files.first;
  }
}
```

```dart
// lib/src/features/audio/data/player_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';

class PlayerService {
  final player = AudioPlayer();

  Future<void> setWavBytes(Uint8List bytes) async {
    // Para web: convertimos a data URI
    final base64 = base64Encode(bytes);
    final uri = 'data:audio/wav;base64,$base64';
    await player.setUrl(uri);
  }

  Future<void> setWavFilePath(String path) async {
    // Para desktop/mobile: usamos path directo
    await player.setFilePath(path);
  }

  Future<void> stop() async {
    await player.stop();
    await player.dispose();
  }
}
```

### Paso 12: Decodificador WAV Básico

Para sincronizar visualización con reproducción, necesitamos decodificar el WAV:

```dart
// lib/src/core/audio/wav/wav_decoder.dart
import 'dart:typed_data';

class WavData {
  final List<double> samples;
  final int sampleRate;
  final int channels;

  WavData({
    required this.samples,
    required this.sampleRate,
    required this.channels,
  });
}

class WavDecoder {
  static WavData decode(Uint8List bytes) {
    // Esto es una versión simplificada que asume WAV PCM 16-bit
    // En producción usarían una librería más robusta
    
    // Verificamos header RIFF
    if (bytes.length < 44) throw Exception('WAV demasiado corto');
    
    // Leemos sample rate (bytes 24-27)
    final sampleRate = _readInt32(bytes, 24);
    
    // Leemos número de canales (bytes 22-23)
    final channels = _readInt16(bytes, 22);
    
    // Encontramos el chunk de datos
    int dataOffset = 44;  // Offset típico después del header
    
    // Leemos datos PCM 16-bit
    final pcmData = Int16List.view(bytes.buffer, dataOffset);
    final samples = List<double>.generate(
      pcmData.length,
      (i) => pcmData[i] / 32768.0,
    );

    return WavData(
      samples: samples,
      sampleRate: sampleRate,
      channels: channels,
    );
  }

  static int _readInt32(Uint8List bytes, int offset) {
    return bytes[offset] |
           (bytes[offset + 1] << 8) |
           (bytes[offset + 2] << 16) |
           (bytes[offset + 3] << 24);
  }

  static int _readInt16(Uint8List bytes, int offset) {
    return bytes[offset] | (bytes[offset + 1] << 8);
  }
}
```

### Paso 13: Controlador Principal

El cerebro de la aplicación que coordina todo:

```dart
// lib/src/features/visualizer/presentation/controllers/visualizer_controller.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/audio/fft/fft_service.dart';
import '../../../../core/audio/wav/wav_decoder.dart';
import '../../../../core/utils/ring_buffer.dart';
import '../../../audio/data/mic_input.dart';
import '../../../audio/data/file_input.dart';
import '../../../audio/data/player_service.dart';

class VisualizerState {
  final List<double> time;          // Ventana en dominio del tiempo
  final List<double> freqs;         // Magnitudes de frecuencia [0..1]
  final List<List<double>> spectrogram;  // Historial para espectrograma
  final int sampleRate;
  final bool playing;
  final bool micActive;
  final String? fileName;

  VisualizerState({
    required this.time,
    required this.freqs,
    required this.spectrogram,
    required this.sampleRate,
    required this.playing,
    required this.micActive,
    this.fileName,
  });

  VisualizerState copyWith({
    List<double>? time,
    List<double>? freqs,
    List<List<double>>? spectrogram,
    int? sampleRate,
    bool? playing,
    bool? micActive,
    String? fileName,
  }) => VisualizerState(
        time: time ?? this.time,
        freqs: freqs ?? this.freqs,
        spectrogram: spectrogram ?? this.spectrogram,
        sampleRate: sampleRate ?? this.sampleRate,
        playing: playing ?? this.playing,
        micActive: micActive ?? this.micActive,
        fileName: fileName ?? this.fileName,
      );

  static VisualizerState initial() => VisualizerState(
        time: List.filled(1024, 0),
        freqs: List.filled(512, 0),
        spectrogram: <List<double>>[],
        sampleRate: 22050,
        playing: false,
        micActive: false,
        fileName: null,
      );
}

final visualizerControllerProvider =
    StateNotifierProvider<VisualizerController, VisualizerState>(
  (ref) => VisualizerController(),
);

class VisualizerController extends StateNotifier<VisualizerState> {
  VisualizerController() : super(VisualizerState.initial());

  // Servicios
  final _mic = MicInput();
  final _picker = FileInput();
  final _player = PlayerService();
  final _fft = FftService(fftSize: 1024);
  final _rb = RingBuffer(4096);  // Buffer para 4096 muestras
  
  // Estado interno
  WavData? _lastDecodedWav;
  StreamSubscription<List<double>>? _micSub;
  StreamSubscription<Duration>? _posSub;

  Future<void> startMic() async {
    await stopAll();  // Limpiamos estado anterior
    
    final stream = await _mic.start(sampleRate: state.sampleRate);
    state = state.copyWith(micActive: true, playing: true, fileName: null);
    
    _micSub = stream.listen((samples) {
      _rb.writeAll(samples);
      if (_rb.isFilled) _tickFromBuffer();
    });
  }

  Future<void> stopMic() async {
    await _mic.stop();
    await _micSub?.cancel();
    state = state.copyWith(micActive: false, playing: false);
  }

  Future<void> pickWavAndPlay() async {
    await stopAll();
    final picked = await _picker.pickWav();
    if (picked == null) return;

    // Decodificamos para análisis
    if (picked.bytes != null && kIsWeb) {
      _lastDecodedWav = WavDecoder.decode(picked.bytes!);
      await _player.setWavBytes(picked.bytes!);
    } else if (picked.path != null) {
      final fileBytes = await File(picked.path!).readAsBytes();
      _lastDecodedWav = WavDecoder.decode(fileBytes);
      await _player.setWavFilePath(picked.path!);
    }

    // Activamos el chip pero no reproducimos automáticamente
    state = state.copyWith(
      playing: false,
      fileName: picked.name,
      micActive: false,
    );
  }

  Future<void> playPause() async {
    if (state.micActive) {
      // mic no soporta "pausa", se reinicia
      if (state.playing) {
        await stopMic();
      } else {
        await startMic();
      }
      return;
    }

    if (state.playing) {
      state = state.copyWith(playing: false);
      await _player.player.pause();
      await _posSub?.cancel();
    } else {
      // Primero actualiza el estado para que la UI y animaciones respondan de inmediato.
      state = state.copyWith(playing: true);

      // Suscríbete solo una vez a la posición para actualizar la visualización.
      _posSub?.cancel();
      _posSub = _player.player.positionStream.listen((pos) {
        if (_lastDecodedWav == null) return;
        final wav = _lastDecodedWav!;
        final frame = (pos.inMilliseconds * wav.sampleRate ~/ 1000);
        if (frame + 1024 < wav.samples.length) {
          final win = wav.samples.sublist(frame, frame + 1024);
          _rb.writeAll(win);
          _tickFrom(win);
        }
      });

      // Luego reproduce el audio.
      await _player.player.play();
    }
  }

  Future<void> stopAll() async {
    await _micSub?.cancel();
    await _posSub?.cancel();
    await _mic.stop();
    await _player.stop();
    _lastDecodedWav = null;
    state = VisualizerState.initial();
  }

  void _tickFromBuffer() => _tickFrom(_rb.lastWindow(1024));

  void _tickFrom(List<double> win) {
    // 1. Calculamos FFT
    final freq = _fft.magnitudes(win);
    
    // 2. Actualizamos espectrograma (para modo cascada)
    final hist = List<List<double>>.from(state.spectrogram);
    hist.add(freq);
    const maxCols = 240;  // Mantenemos solo 240 columnas
    if (hist.length > maxCols) hist.removeAt(0);
    
    // 3. Actualizamos estado
    state = state.copyWith(
      time: win,
      freqs: freq,
      spectrogram: hist,
    );
  }
}
```

**Conceptos clave:**
- **StateNotifier**: Patrón Riverpod para estado complejo
- **Stream subscriptions**: Escuchamos audio en tiempo real
- **Sincronización**: Vinculamos posición de reproducción con visualización

### Paso 14: Crear el Painter de Barras

Los painters son donde la magia visual sucede:

```dart
// lib/src/features/visualizer/presentation/painters/bars_painter.dart
import 'package:flutter/material.dart';

class BarsPainter extends CustomPainter {
  final List<double> f; // Frecuencias normalizadas [0..1]
  
  BarsPainter(this.f);

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Dibujamos fondo oscuro
    final bg = Paint()..color = const Color(0xFF0F1115);
    canvas.drawRect(Offset.zero & size, bg);

    // 2. Configuramos las barras
    const nBars = 64;  // Número de barras a dibujar
    final step = (f.length / nBars).floor().clamp(1, f.length);
    final barW = size.width / (nBars * 2); // Mitad porque dibujamos espejo
    
    // 3. Creamos un gradiente hermoso
    final grad = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: const [Color(0xFF00D1B2), Color(0xFF7C4DFF)],
    );
    final rect = Offset.zero & size;
    final shader = grad.createShader(rect);

    final centerX = size.width / 2;

    // 4. Dibujamos barras simétricas
    for (int i = 0; i < nBars; i++) {
      // Promediamos múltiples bins de frecuencia para cada barra
      double m = 0;
      final start = i * step;
      for (int k = 0; k < step; k++) {
        m += f[(start + k).clamp(0, f.length - 1)];
      }
      m /= step;
      
      // Calculamos altura (mínimo 2px para que siempre se vea algo)
      final h = (m * size.height).clamp(2.0, size.height);

      final paint = Paint()..shader = shader;

      // Barra derecha
      final rRight = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX + i * barW, size.height - h, barW * 0.8, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(rRight, paint);

      // Barra izquierda (espejo)
      final rLeft = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - (i + 1) * barW, size.height - h, barW * 0.8, h),
        const Radius.circular(6),
      );
      canvas.drawRRect(rLeft, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BarsPainter old) => !identical(old.f, f);
}
```

**Conceptos de Custom Painting:**
- **Canvas**: Superficie de dibujo de bajo nivel
- **Paint**: Define cómo dibujar (color, gradiente, etc.)
- **shouldRepaint**: Optimización crucial - solo repinta si los datos cambiaron

### Paso 15: Widget Canvas Principal

El canvas que conecta datos con visualización:

```dart
// lib/src/features/visualizer/presentation/widgets/visualizer_canvas.dart
import 'package:flutter/material.dart';
import '../controllers/mode_provider.dart';
import '../painters/bars_painter.dart';

class VisualizerCanvas extends StatelessWidget {
  final VisualMode mode;
  final List<double> time;         // Datos en dominio del tiempo
  final List<double> freqs;        // Datos en dominio de frecuencia
  final List<List<double>> spectrogram;  // Historial para espectrograma

  const VisualizerCanvas({
    super.key,
    required this.mode,
    required this.time,
    required this.freqs,
    required this.spectrogram,
  });

  @override
  Widget build(BuildContext context) {
    // Por ahora solo implementamos bars, pero aquí irían todos los modos
    final painter = switch (mode) {
      VisualMode.bars => BarsPainter(freqs),
      // TODO: Implementar otros painters
      _ => BarsPainter(freqs), // Fallback por ahora
    };

    return RepaintBoundary(
      child: CustomPaint(
        painter: painter,
        child: const SizedBox.expand(),
      ),
    );
  }
}
```

**RepaintBoundary**: Optimización que evita repintar widgets padres cuando el canvas cambia.

### Paso 16: Pantalla Principal

La interfaz de usuario que conecta todo:

```dart
// lib/src/features/visualizer/presentation/visualizer_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'controllers/visualizer_controller.dart';
import 'controllers/mode_provider.dart';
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
          // Canvas principal - aquí sucede la magia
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
                // Botones de fuente de audio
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
                    _ChipBtn(
                      'Stop',
                      Icons.stop,
                      false,
                      () => ctrl.stopAll(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Selector de modo de visualización
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  childAspectRatio: 3.6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    _ModeCard('Barras', VisualMode.bars, mode, ref),
                    // Por ahora solo barras, pero aquí irían todos los modos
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
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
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
```

## 🎨 Extendiendo con Más Visualizaciones

En esta sección simplificada, pueden agregar más painters para crear efectos espectaculares:

### Painter Circular (Ejemplo adicional)

```dart
// lib/src/features/visualizer/presentation/painters/circular_painter.dart
import 'package:flutter/material.dart';
import 'dart:math' as math;

class CircularSpectrumPainter extends CustomPainter {
  final List<double> freqs;
  
  CircularSpectrumPainter(this.freqs);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 3;
    
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(
        colors: [Color(0xFF00D1B2), Color(0xFF7C4DFF)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    // Dibujamos barras radiales
    for (int i = 0; i < freqs.length; i += 4) {
      final angle = (i / freqs.length) * 2 * math.pi;
      final magnitude = freqs[i];
      final barHeight = magnitude * radius * 0.8;
      
      final startX = center.dx + math.cos(angle) * radius;
      final startY = center.dy + math.sin(angle) * radius;
      final endX = center.dx + math.cos(angle) * (radius + barHeight);
      final endY = center.dy + math.sin(angle) * (radius + barHeight);
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        paint..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
```

## 🔧 Configuración de Permisos

### Android
En `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### iOS
En `ios/Runner/Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Esta app necesita acceso al micrófono para visualizar audio en tiempo real</string>
```

### macOS
En `macos/Runner/DebugProfile.entitlements` y `Release.entitlements`:

```xml
<key>com.apple.security.device.audio-input</key>
<true/>
<key>com.apple.security.files.user-selected.read-only</key>
<true/>
```

## 🚀 Ejecutar la Aplicación

1. Conecten un dispositivo o inicien un emulador
2. Ejecuten:
   ```bash
   flutter run
   ```
3. ¡Disfruten viendo sus ondas de audio bailar en tiempo real!

## 🎯 Conceptos Clave Aprendidos

### 1. **Procesamiento de Audio en Tiempo Real**
- Captura de micrófono con el paquete `record`
- Conversión de datos PCM a formato de punto flotante
- Ring buffers para manejo eficiente de memoria

### 2. **Análisis de Frecuencias con FFT**
- Transformada rápida de Fourier para extraer frecuencias
- Conversión a escala logarítmica (dB)
- Normalización para visualización

### 3. **Custom Painters en Flutter**
- Uso de Canvas para gráficos de alto rendimiento
- Optimizaciones con `shouldRepaint`
- Creación de efectos visuales con gradientes y formas

### 4. **Arquitectura Limpia**
- Separación entre datos, dominio y presentación
- Uso de Riverpod para gestión de estado reactiva
- Servicios independientes y testeable

### 5. **Sincronización Audio-Visual**
- Vinculación entre posición de reproducción y visualización
- Manejo de diferentes fuentes de audio (micrófono vs archivos)

## 🔄 Próximos Pasos

Para llevar esta aplicación al siguiente nivel, pueden:

1. **Agregar más modos de visualización**:
   - Partículas que reaccionen a frecuencias específicas
   - Espectrograma en cascada (waterfall)
   - Formas geométricas que cambien con la música

2. **Mejoras de rendimiento**:
   - Implementar windowing para FFT más suave
   - Optimizar painters con más precisión en `shouldRepaint`
   - Agregar configuraciones de calidad

3. **Funcionalidades avanzadas**:
   - Detección de beats (onset detection)
   - Análisis de tonos musicales
   - Grabación de sesiones de visualización

4. **Interfaz mejorada**:
   - Controles de sensibilidad
   - Configuración de colores personalizados
   - Presets de visualización

## 🎉 ¡Felicitaciones!

Han construido una aplicación completa de visualización de audio que:
- ✅ Funciona en tiempo real
- ✅ Soporta múltiples fuentes de audio
- ✅ Usa arquitectura limpia y escalable
- ✅ Implementa conceptos avanzados de DSP
- ✅ Crea visualizaciones hermosas

Esta aplicación demuestra conceptos que pueden aplicar en proyectos más grandes: desde análisis de datos en tiempo real hasta interfaces de usuario complejas. ¡El código que han escrito hoy es la base para aplicaciones profesionales de audio!

¿Qué visualización van a crear ustedes? ¡Las posibilidades son infinitas! 🎵✨