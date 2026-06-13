import 'local_file_opener_platform_interface.dart';

class LocalFileOpener {
  Future<String?> getPlatformVersion() {
    return LocalFileOpenerPlatform.instance.getPlatformVersion();
  }

  /// Returns the file path as a String if successful, null otherwise.
  Future<String?> pickFile({List<String> extensions = const []}) {
    return LocalFileOpenerPlatform.instance.pickFile(extensions: extensions);
  }

  /// Opens the file at the given path using the native default viewer.
  /// Returns true if the file was opened successfully, false otherwise.
  Future<bool> openFile(String filePath) {
    return LocalFileOpenerPlatform.instance.openFile(filePath);
  }
}
