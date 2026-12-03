import 'dart:io';

String temporaryAudioPath() =>
    '${Directory.systemTemp.path}/question_emsi_'
    '${DateTime.now().microsecondsSinceEpoch}.m4a';
