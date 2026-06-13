import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'local_file_opener_method_channel.dart';

abstract class LocalFileOpenerPlatform extends PlatformInterface {
  /// Constructs a LocalFileOpenerPlatform.
  LocalFileOpenerPlatform() : super(token: _token);

  static final Object _token = Object();

  static LocalFileOpenerPlatform _instance = MethodChannelLocalFileOpener();

  /// The default instance of [LocalFileOpenerPlatform] to use.
  ///
  /// Defaults to [MethodChannelLocalFileOpener].
  static LocalFileOpenerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [LocalFileOpenerPlatform] when
  /// they register themselves.
  static set instance(LocalFileOpenerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  /// Returns the file path as a String if successful, null otherwise.
  Future<String?> pickFile({List<String> extensions = const []}) {
    throw UnimplementedError('pickFile() has not been implemented.');
  }

  /// Opens the file at the given path using the native default viewer.
  /// Returns true if the file was opened successfully, false otherwise.
  Future<bool> openFile(String filePath) {
    throw UnimplementedError('openFile() has not been implemented.');
  }
}
