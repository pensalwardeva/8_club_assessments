import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:image_picker/image_picker.dart';
import '../constant/constants.dart';
import '../providers/experience_provider.dart';

class OnboardingQuestionScreen extends ConsumerStatefulWidget {
  const OnboardingQuestionScreen({super.key});

  @override
  ConsumerState<OnboardingQuestionScreen> createState() =>
      _OnboardingQuestionScreenState();
}

class _OnboardingQuestionScreenState
    extends ConsumerState<OnboardingQuestionScreen> {
  final TextEditingController _textController = TextEditingController();
  late final AudioRecorder _recorder;
  late final ImagePicker _picker;
  Timer? _waveTimer;
  Timer? _durationTimer;
  Stopwatch _stopwatch = Stopwatch();
  List<double> _amplitudes = [];
  bool _isRecording = false;
  String _duration = '00:00';
  String? _recordedDuration;
  String? _audioPath;

  @override
  void initState() {
    super.initState();
    _recorder = AudioRecorder();
    _picker = ImagePicker();
    _textController.addListener(() {
      ref.read(questionTextProvider.notifier).state = _textController.text;
    });
  }

  @override
  void dispose() {
    _recorder.dispose();
    _waveTimer?.cancel();
    _durationTimer?.cancel();
    _textController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    return '$twoDigitMinutes:$twoDigitSeconds';
  }

  Future<String> _getTempAudioPath() async {
    String path;
    if (Platform.isAndroid) {
      path = '/sdcard/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    } else if (Platform.isIOS) {
      path = '/tmp/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    } else {
      path = 'audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
    }
    return path;
  }

  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Microphone permission required")),
      );
      return;
    }
    try {
      final path = await _getTempAudioPath();
      _audioPath = path;
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
        path: path,
      );
      _stopwatch.start();
      setState(() {
        _isRecording = true;
        _amplitudes.clear();
        _recordedDuration = null;
      });
      _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || !_isRecording) return;
        setState(() {
          _duration = _formatDuration(_stopwatch.elapsed);
        });
      });
      _waveTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (!mounted) return;
        setState(() {
          _amplitudes.add(((timer.tick % 10) + 1) / 10);
          if (_amplitudes.length > 20) _amplitudes.removeAt(0);
        });
      });
    } catch (e) {
      debugPrint("Error starting recording: $e");
    }
  }

  Future<void> _stopRecording() async {
    try {
      final path = await _recorder.stop();
      if (path != null) {
        ref.read(audioPathProvider.notifier).state = path;
      }
    } catch (e) {
      debugPrint("Error stopping recording: $e");
    } finally {
      _stopwatch.stop();
      _waveTimer?.cancel();
      _durationTimer?.cancel();
      setState(() {
        _isRecording = false;
        _duration = _formatDuration(_stopwatch.elapsed);
        _recordedDuration = _duration;
      });
    }
  }

  Future<void> _cancelRecording() async {
    try {
      await _recorder.stop();
      _stopwatch.stop();
      if (_audioPath != null && File(_audioPath!).existsSync()) {
        File(_audioPath!).deleteSync();
      }
    } catch (_) {}
    _waveTimer?.cancel();
    _durationTimer?.cancel();
    setState(() {
      _isRecording = false;
      _amplitudes.clear();
      _duration = '00:00';
      _recordedDuration = null;
    });
  }

  Future<void> _recordVideo() async {
    try {
      final video = await _picker.pickVideo(source: ImageSource.camera);
      if (video != null) {
        ref.read(videoPathProvider.notifier).state = video.path;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Video recorded"),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error recording video: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionText = ref.watch(questionTextProvider);
    final audioPath = ref.watch(audioPathProvider);
    final videoPath = ref.watch(videoPathProvider);
    final canSubmit = questionText.trim().isNotEmpty ||
        audioPath != null ||
        videoPath != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            expandedHeight: 80,
            pinned: true,
            flexibleSpace: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.textWhite,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: CustomPaint(
                        painter: HalfColoredWavePainter(),
                        size: const Size(double.infinity, 18),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textWhite,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Why do you want to host with us?",
                    style: AppTextStyles.headingBold,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tell us about your intent and what motivates you to create experiences.",
                    style: AppTextStyles.captionRegular,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    maxLines: 6,
                    maxLength: 600,
                    decoration: InputDecoration(
                      hintText: "Start typing here...",
                      hintStyle: TextStyle(
                        color: AppColors.textWhite,
                      ),
                      filled: true,
                      fillColor: AppColors.cardFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.borderGray),
                      ),
                      counterText: "",
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 🔹 Icons and Next button row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          // 🎙️ Audio Icon
                          if (audioPath == null)
                            GestureDetector(
                              onTap: _isRecording
                                  ? _stopRecording
                                  : _startRecording,
                              child: Icon(
                                _isRecording ? Icons.stop : Icons.mic,
                                color: AppColors.primary,
                                size: 36,
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: () {
                                ref
                                    .read(audioPathProvider.notifier)
                                    .state = null;
                              },
                              child: const Icon(
                                Icons.delete_forever,
                                color: Colors.red,
                                size: 32,
                              ),
                            ),

                          const SizedBox(width: 20),

                          // 🎥 Video Icon
                          if (videoPath == null)
                            GestureDetector(
                              onTap: _recordVideo,
                              child: const Icon(
                                Icons.videocam,
                                color: AppColors.primary,
                                size: 36,
                              ),
                            )
                          else
                            GestureDetector(
                              onTap: () {
                                ref
                                    .read(videoPathProvider.notifier)
                                    .state = null;
                              },
                              child: const Icon(
                                Icons.delete_forever,
                                color: Colors.red,
                                size: 32,
                              ),
                            ),
                        ],
                      ),

                      // ✅ Next button
                      SizedBox(
                        width: 120,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: canSubmit
                                ? AppColors.primary
                                : AppColors.borderGray,
                            foregroundColor: AppColors.textWhite,
                            disabledBackgroundColor: AppColors.borderGray,
                            disabledForegroundColor:
                            AppColors.placeholderGray,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: canSubmit ? 2 : 0,
                          ),
                          onPressed: canSubmit
                              ? () {
                            debugPrint("Submit: $questionText");
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const OnboardingQuestionScreen(),
                                ),
                              );
                            }
                          }
                              : null,
                          child: Text(
                            "Submit",
                            style: AppTextStyles.buttonMedium.copyWith(
                              color: canSubmit
                                  ? AppColors.textWhite
                                  : AppColors.placeholderGray,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (_isRecording) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          _duration,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 80,
                          height: 24,
                          child: CustomPaint(
                            painter: WaveformPainter(_amplitudes),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _cancelRecording,
                          child: const Text(
                            "Cancel",
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ✅ Half wave header
class HalfColoredWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    path.moveTo(0, size.height / 2);
    const waveWidth = 14.0;
    const waveHeight = 3.0;
    for (double i = 0; i < size.width; i += waveWidth) {
      path.relativeQuadraticBezierTo(
        waveWidth / 4,
        -waveHeight,
        waveWidth / 2,
        0,
      );
      path.relativeQuadraticBezierTo(
        waveWidth / 4,
        waveHeight,
        waveWidth / 2,
        0,
      );
    }
    final paintPrimary = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final paintFaded = Paint()
      ..color = AppColors.borderGray
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final halfWidth = size.width / 2;
    final clipLeft = Path()..addRect(Rect.fromLTRB(0, 0, halfWidth, size.height));
    final clipRight =
    Path()..addRect(Rect.fromLTRB(halfWidth, 0, size.width, size.height));
    canvas.save();
    canvas.clipPath(clipLeft);
    canvas.drawPath(path, paintPrimary);
    canvas.restore();
    canvas.save();
    canvas.clipPath(clipRight);
    canvas.drawPath(path, paintFaded);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// ✅ Waveform painter
class WaveformPainter extends CustomPainter {
  final List<double> amplitudes;
  const WaveformPainter(this.amplitudes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2;
    final barWidth = size.width / (amplitudes.length.clamp(1, 20));
    for (int i = 0; i < amplitudes.length; i++) {
      final x = i * barWidth;
      final height = size.height * amplitudes[i];
      canvas.drawLine(
        Offset(x, size.height / 2 + height / 2),
        Offset(x, size.height / 2 - height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
