// dart:io n'est importé que pour les plateformes natives.
export 'audio_path_stub.dart'
    if (dart.library.io) 'audio_path_io.dart';
