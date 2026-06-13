# local_file_opener

A Flutter plugin for picking and opening local files using native Android & IOS file picker and file viewer applications.

## Features

* Pick any file from device storage.
* Filter file selection by extensions.
* Open files with installed applications.
* Supports documents, images, videos, audio files, and more.
* Returns the selected file path for further processing.

## Getting Started

### Installation

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  local_file_opener: ^1.0.0
```

Then run:

```bash
flutter pub get
```

## Usage

Import the package:

```dart
import 'package:local_file_opener/local_file_opener.dart';
```

Create an instance:

```dart
final localFileOpener = LocalFileOpener();
```

### Pick Any File

```dart
String? path = await localFileOpener.pickFile();

if (path != null) {
  print(path);
}
```

### Pick File With Extensions

Allow only specific file types:

```dart
String? path = await localFileOpener.pickFile(
  extensions: ["pdf", "mp4", "jpg"],
);

if (path != null) {
  print(path);
}
```

### Open a File

```dart
await localFileOpener.openFile(path);
```

## Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:local_file_opener/local_file_opener.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _localFileOpener = LocalFileOpener();
  String? _selectedFilePath;

  Future<void> _pickFile() async {
    final path = await _localFileOpener.pickFile();

    if (path != null) {
      setState(() {
        _selectedFilePath = path;
      });
    }
  }

  Future<void> _openFile() async {
    if (_selectedFilePath != null) {
      await _localFileOpener.openFile(
        _selectedFilePath!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Local File Opener'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Text(
                _selectedFilePath ?? 'No file selected',
              ),
              ElevatedButton(
                onPressed: _pickFile,
                child: const Text('Pick File'),
              ),
              ElevatedButton(
                onPressed: _openFile,
                child: const Text('Open File'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## API

### pickFile

Opens the native file picker.

```dart
Future<String?> pickFile({
  List<String>? extensions,
})
```

Parameters:

| Parameter  | Type          | Description                               |
| ---------- | ------------- | ----------------------------------------- |
| extensions | List<String>? | Optional list of allowed file extensions. |

Example:

```dart
await localFileOpener.pickFile(
  extensions: ["pdf", "jpg"],
);
```

### openFile

Opens the selected file using an installed application.

```dart
Future<void> openFile(String path)
```

Example:

```dart
await localFileOpener.openFile(path);
```

## Supported File Types

The plugin can open any file type supported by installed applications on the device, including:

* PDF
* DOC / DOCX
* XLS / XLSX
* PPT / PPTX
* TXT
* JPG / JPEG / PNG
* MP4 / AVI / MKV
* MP3 / WAV
* ZIP

## Platform Support

| Platform | Supported |
| -------- | --------- |
| Android  | ✅         |
| iOS      | ✅         |
| Web      | ❌         |
| Windows  | ❌         |
| macOS    | ❌         |
| Linux    | ❌         |

## Notes

* File opening depends on applications installed on the device.
* Extension filtering is applied through Android & IOS file picker MIME types.
* Some file manager applications may still display unsupported files. Validation should be performed after selection if strict filtering is required.

## License

MIT License
