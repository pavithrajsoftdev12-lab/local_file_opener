import Flutter
import UIKit
import UniformTypeIdentifiers

public class LocalFileOpenerPlugin: NSObject, FlutterPlugin, UIDocumentPickerDelegate, UIDocumentInteractionControllerDelegate {
    
    private var pendingResult: FlutterResult?
    private var documentInteractionController: UIDocumentInteractionController?
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "local_file_opener", binaryMessenger: registrar.messenger())
        let instance = LocalFileOpenerPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getPlatformVersion":
            result("iOS " + UIDevice.current.systemVersion)
            
        case "pickFile":
            let args = call.arguments as? [String: Any]
            let allowedExtensions = args?["allowedExtensions"] as? [String]
            pickFile(allowedExtensions: allowedExtensions, result: result)
            
        case "openFile":
            guard let args = call.arguments as? [String: Any],
                  let path = args["path"] as? String else {
                result(FlutterError(code: "INVALID_PATH", message: "Path cannot be null or empty", details: nil))
                return
            }
            openFile(path: path, result: result)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - File Picker Logic
    private func pickFile(allowedExtensions: [String]?, result: @escaping FlutterResult) {
        self.pendingResult = result
        
        var contentTypes: [UTType] = [.item] // Default to any file type
        
        if let extensions = allowedExtensions, !extensions.isEmpty {
            contentTypes = extensions.compactMap { UTType(filenameExtension: $0.lowercased()) }
            if contentTypes.isEmpty {
                contentTypes = [.item]
            }
        }
        
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: contentTypes, asCopy: true)
        documentPicker.delegate = self
        documentPicker.allowsMultipleSelection = false
        
        if let rootViewController = UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController {
            rootViewController.present(documentPicker, animated: true, completion: nil)
        } else {
            result(FlutterError(code: "NO_ACTIVITY", message: "ViewController is not attached", details: nil))
            self.pendingResult = nil
        }
    }
    
    // MARK: - UIDocumentPickerDelegate
    public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let pickedURL = urls.first else {
            pendingResult?(nil)
            pendingResult = nil
            return
        }
        
        // iOS handles copying files to the app's secure cache/tmp directory when using 'asCopy: true'
        // We ensure we can read the file securely via security-scoped URLs
        let shouldStopAccessing = pickedURL.startAccessingSecurityScopedResource()
        defer {
            if shouldStopAccessing {
                pickedURL.stopAccessingSecurityScopedResource()
            }
        }
        
        // Return the absolute path string back to Flutter
        pendingResult?(pickedURL.path)
        pendingResult = nil
    }
    
    public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        pendingResult?(nil)
        pendingResult = nil
    }
    
    // MARK: - File Opener Logic
    private func openFile(path: String, result: @escaping FlutterResult) {
        let fileURL = URL(fileURLWithPath: path)
        
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            result(FlutterError(code: "FILE_NOT_FOUND", message: path, details: nil))
            return
        }
        
        DispatchQueue.main.async {
            self.documentInteractionController = UIDocumentInteractionController(url: fileURL)
            self.documentInteractionController?.delegate = self
            
            if let rootViewController = UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController {
                // This presents the standard iOS "Open In / Options" sheets directly over your layout
                let view = rootViewController.view
                let bound = view?.bounds ?? CGRect.zero
                
                let success = self.documentInteractionController?.presentOpenInMenu(from: bound, in: view!, animated: true) ?? false
                
                if success {
                    result(true)
                } else {
                    // Fallback: If no custom apps can open it, try showing the built-in system preview modal instead
                    let previewSuccess = self.documentInteractionController?.presentPreview(animated: true) ?? false
                    if previewSuccess {
                        result(true)
                    } else {
                        result(FlutterError(code: "OPEN_ERROR", message: "No application available to open this file", details: nil))
                    }
                }
            } else {
                result(FlutterError(code: "OPEN_ERROR", message: "Could not find root view controller", details: nil))
            }
        }
    }
    
    // MARK: - UIDocumentInteractionControllerDelegate
    public func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController ?? UIViewController()
    }
}