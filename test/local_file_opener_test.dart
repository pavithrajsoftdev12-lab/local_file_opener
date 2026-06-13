import 'package:flutter_test/flutter_test.dart';
import 'package:local_file_opener/local_file_opener.dart';
import 'package:local_file_opener/local_file_opener_platform_interface.dart';
import 'package:local_file_opener/local_file_opener_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockLocalFileOpenerPlatform
    with MockPlatformInterfaceMixin
    implements LocalFileOpenerPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<String?> pickFile({List<String> extensions = const []}) =>
      Future.value(null);

  @override
  Future<bool> openFile(String filePath) => Future.value(false);
}

void main() {
  final LocalFileOpenerPlatform initialPlatform =
      LocalFileOpenerPlatform.instance;

  test('$MethodChannelLocalFileOpener is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelLocalFileOpener>());
  });

  test('getPlatformVersion', () async {
    LocalFileOpener localFileOpenerPlugin = LocalFileOpener();
    MockLocalFileOpenerPlatform fakePlatform = MockLocalFileOpenerPlatform();
    LocalFileOpenerPlatform.instance = fakePlatform;

    expect(await localFileOpenerPlugin.getPlatformVersion(), '42');
  });
}
