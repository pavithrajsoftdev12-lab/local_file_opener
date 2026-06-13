## 0.0.1

* Initial release of `local_file_opener`.
* Added Android implementation using `Intent.ACTION_GET_CONTENT` for file picking and `FileProvider` for opening files securely.
* Added iOS implementation using `UIDocumentPickerViewController` and `UIDocumentInteractionController`.
* Supports filtering file picker results by specific extensions.