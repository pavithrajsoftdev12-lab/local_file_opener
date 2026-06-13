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
  final _localFileOpenerPlugin = LocalFileOpener();
  String? _selectedFilePath;

  void _pickAndSetFile() async {
    String? path = await _localFileOpenerPlugin.pickFile();
    if (path != null) {
      setState(() {
        _selectedFilePath = path;
      });
    } else {
      debugPrint("no file selected");
    }
  }

  void _pickAndSetFileWithExtension() async {
    String? path = await _localFileOpenerPlugin.pickFile(extensions: ["pdf"]);
    if (path != null) {
      setState(() {
        _selectedFilePath = path;
      });
    } else {
      debugPrint("no file selected");
    }
  }

  void _openSelectedFile() async {
    if (_selectedFilePath != null) {
      await _localFileOpenerPlugin.openFile(_selectedFilePath!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Local File Opener')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Selected: ${_selectedFilePath ?? "None"}'),
              ElevatedButton(
                onPressed: _pickAndSetFile,
                child: Text('Pick File'),
              ),
              ElevatedButton(
                onPressed: _pickAndSetFileWithExtension,
                child: Text('Pick File With Extentions'),
              ),
              ElevatedButton(
                onPressed: _openSelectedFile,
                child: Text('Open File'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
