import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'local_file_opener_platform_interface.dart';

/// An implementation of [LocalFileOpenerPlatform] that uses method channels.
class MethodChannelLocalFileOpener extends LocalFileOpenerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('local_file_opener');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  @override
  Future<String?> pickFile({List<String> extensions = const []}) async {
    final String? filePath = await methodChannel.invokeMethod('pickFile', {
      'allowedExtensions': extensions,
    });
    return filePath;
  }

  /// Opens the file at the given path using the native default viewer.
  @override
  Future<bool> openFile(String filePath) async {
    final bool result = await methodChannel.invokeMethod('openFile', {
      'path': filePath,
    });
    return result;
  }
}
