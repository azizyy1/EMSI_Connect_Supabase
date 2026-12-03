import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../platform/audio_path.dart';

class MultimediaPage extends StatefulWidget {
  const MultimediaPage({super.key});

  @override
  State<MultimediaPage> createState() => _MultimediaPageState();
}

class _MultimediaPageState extends State<MultimediaPage>
    with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();
  // Création à la première utilisation ; dispose ne crée pas de plugin.
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  XFile? _image;
  Uint8List? _imageBytes;
  String? _audioPath;
  bool _recording = false;
  bool _busy = false;
  bool _permissionBlocked = false;
  final Stopwatch _watch = Stopwatch();
  Timer? _timer;

  bool get _mobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_recoverImage());
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Android peut détruire l'activité pendant l'ouverture de la caméra.
  Future<void> _recoverImage() async {
    setState(() => _busy = true);
    try {
      final response = await _picker.retrieveLostData();
      if (!mounted) return;
      if (response.files?.isNotEmpty == true) {
        await _displayImage(response.files!.first);
      } else if (response.exception != null) {
        _message('La récupération de la photo a échoué.');
      }
    } catch (_) {
      _message('La récupération de la photo est indisponible.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _displayImage(XFile selected) async {
    final bytes = await selected.readAsBytes();
    if (!mounted) return;
    setState(() {
      _image = selected;
      _imageBytes = bytes;
    });
  }

  Future<void> _chooseImage(ImageSource source) async {
    if (_busy || _recording) return;
    setState(() => _busy = true);
    try {
      final selected = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1600,
        maxHeight: 1600,
        requestFullMetadata: false,
      );
      if (!mounted) return;
      if (selected == null) {
        _message('Sélection annulée.');
      } else {
        // Image.memory fonctionne aussi sur Chrome, sans Image.file.
        await _displayImage(selected);
      }
    } catch (_) {
      _message(
        'Impossible de récupérer l’image. '
        'Vérifiez les autorisations et la disponibilité de la caméra.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startRecording() async {
    if (_busy || _recording) return;
    if (!_mobile) {
      _message('Enregistrement à tester sur Android ou iOS.');
      return;
    }
    setState(() {
      _busy = true;
      _permissionBlocked = false;
    });
    try {
      final status = await Permission.microphone.request();
      if (!mounted) return;
      if (!status.isGranted) {
        setState(() => _permissionBlocked = status.isPermanentlyDenied);
        _message(
          status.isPermanentlyDenied
              ? 'Microphone bloqué. Vous pouvez ouvrir les réglages.'
              : 'Microphone non autorisé.',
        );
        return;
      }
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) {
        _message('Autorisation microphone indisponible.');
        return;
      }
      if (!mounted) return;
      await _player?.stop();
      if (!mounted) return;
      await recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: temporaryAudioPath(),
      );
      // La page a pu être fermée pendant l'appel natif.
      if (!mounted) {
        await recorder.stop();
        return;
      }
      _watch
        ..reset()
        ..start();
      setState(() {
        _recording = true;
        _audioPath = null;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } catch (_) {
      _message('Enregistrement impossible. Vérifiez le microphone.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stopRecording() async {
    if (_busy || !_recording) return;
    setState(() => _busy = true);
    try {
      final path = await _recorder!.stop();
      if (!mounted) return;
      setState(() => _audioPath = path);
      _message(
        path == null
            ? 'Aucun fichier enregistré.'
            : 'Question vocale enregistrée.',
      );
    } catch (_) {
      // Tente de libérer le micro même après un échec de stop.
      try {
        await _recorder?.cancel();
      } catch (_) {
        // dispose libérera aussi les ressources à la fermeture de la page.
      }
      _message('Erreur lors de l’arrêt. Réessayez un enregistrement.');
    } finally {
      _watch.stop();
      _timer?.cancel();
      if (mounted) {
        setState(() {
          _recording = false;
          _busy = false;
        });
      }
    }
  }

  Future<void> _playAudio() async {
    if (_busy || _recording || _audioPath == null) return;
    setState(() => _busy = true);
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      if (!mounted) return;
      await player.play(DeviceFileSource(_audioPath!));
    } catch (_) {
      _message('Lecture impossible. Enregistrez à nouveau votre question.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openSettings() async {
    try {
      if (!await openAppSettings()) {
        _message('Impossible d’ouvrir les réglages.');
      }
    } catch (_) {
      _message('Ouvrez les autorisations depuis les réglages du téléphone.');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _recording && !_busy) {
      unawaited(_stopRecording());
    }
  }

  Future<void> _releaseResources() async {
    // dispose est synchrone ; les libérations asynchrones sont protégées.
    try {
      await _recorder?.dispose();
    } catch (_) {}
    try {
      await _player?.dispose();
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _watch.stop();
    unawaited(_releaseResources());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _busy || _recording;
    final elapsed = _watch.elapsed.inSeconds;
    final duration =
        '${(elapsed ~/ 60).toString().padLeft(2, '0')}:'
        '${(elapsed % 60).toString().padLeft(2, '0')}';
    return PopScope(
      canPop: !_busy && !_recording,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _message(
            _recording
                ? 'Arrêtez l’enregistrement avant de quitter la page.'
                : 'Veuillez attendre la fin de l’opération.',
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Espace multimédia')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Image',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: disabled
                        ? null
                        : () => _chooseImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Prendre une photo'),
                  ),
                  OutlinedButton.icon(
                    onPressed: disabled
                        ? null
                        : () => _chooseImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galerie'),
                  ),
                ],
              ),
              if (_imageBytes != null) ...[
                const SizedBox(height: 16),
                Image.memory(
                  _imageBytes!,
                  height: 190,
                  fit: BoxFit.contain,
                  errorBuilder: (_, error, stack) =>
                      const Text('Ce fichier ne peut pas être affiché.'),
                ),
                const SizedBox(height: 8),
                Text('Fichier : ${_image!.name}'),
                Text(
                  'Taille du fichier sélectionné : '
                  '${_imageBytes!.lengthInBytes} octets',
                ),
                TextButton.icon(
                  onPressed: disabled
                      ? null
                      : () => setState(() {
                          _image = null;
                          _imageBytes = null;
                        }),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Effacer l’image'),
                ),
              ],
              const Divider(height: 40),
              const Text(
                'Question vocale',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Le microphone est utilisé uniquement pour enregistrer '
                'votre question. Le fichier reste temporairement sur l’appareil.',
              ),
              if (!_mobile)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Le parcours audio de ce TP est prévu pour '
                    'Android/iOS. Sur Chrome, testez la sélection d’image.',
                  ),
                ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _busy
                    ? null
                    : (_recording ? _stopRecording : _startRecording),
                icon: Icon(_recording ? Icons.stop : Icons.mic),
                label: Text(_recording ? 'Arrêter' : 'Enregistrer'),
              ),
              if (_recording || _audioPath != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    '${_recording ? "Enregistrement" : "Durée"} : $duration',
                    semanticsLabel: 'Durée : $duration',
                  ),
                ),
              if (_audioPath != null)
                OutlinedButton.icon(
                  onPressed: disabled ? null : _playAudio,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Écouter l’enregistrement'),
                ),
              if (_permissionBlocked) ...[
                const SizedBox(height: 12),
                const Text(
                  'L’autorisation du microphone est bloquée. '
                  'Activez-la manuellement dans les réglages si vous le souhaitez.',
                ),
                OutlinedButton(
                  onPressed: _busy ? null : _openSettings,
                  child: const Text('Ouvrir les réglages'),
                ),
              ],
              if (_busy) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
