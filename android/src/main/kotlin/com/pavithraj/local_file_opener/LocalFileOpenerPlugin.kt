package com.pavithraj.local_file_opener

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import android.provider.OpenableColumns

class LocalFileOpenerPlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    ActivityAware,
    PluginRegistry.ActivityResultListener {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var pendingResult: Result? = null

    private val PICK_FILE_REQUEST_CODE = 1001

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext

        channel = MethodChannel(
            binding.binaryMessenger,
            "local_file_opener"
        )

        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {

            "getPlatformVersion" -> {
                result.success("Android ${android.os.Build.VERSION.RELEASE}")
            }

            "pickFile" -> {
                pickFile(result, call)
            }

            "openFile" -> {
                val path = call.argument<String>("path")

                if (path.isNullOrEmpty()) {
                    result.error(
                        "INVALID_PATH",
                        "Path cannot be null or empty",
                        null
                    )
                    return
                }

                openFile(path, result)
            }

            else -> result.notImplemented()
        }
    }

    private fun extensionsToMimeTypes(
        extensions: List<String>
    ): Array<String> {

        val mimeTypes = mutableListOf<String>()

        for (extension in extensions) {

            val mimeType = MimeTypeMap
                .getSingleton()
                .getMimeTypeFromExtension(
                    extension.lowercase()
                )

            if (mimeType != null) {
                mimeTypes.add(mimeType)
            }
        }

        return mimeTypes.toTypedArray()
    }

    private fun pickFile(result: Result, call: MethodCall) {
        val currentActivity = activity

        if (currentActivity == null) {
            result.error(
                "NO_ACTIVITY",
                "Activity is not attached",
                null
            )
            return
        }

        pendingResult = result

        val extensions =
            call.argument<List<String>>("allowedExtensions")

        val mimeTypes =
            if (extensions.isNullOrEmpty()) {
                emptyArray()
            } else {
                extensionsToMimeTypes(extensions)
        }

        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
            type = "*/*"
            if (mimeTypes.isNotEmpty()) {
                putExtra(
                    Intent.EXTRA_MIME_TYPES,
                    mimeTypes
                )
            }

            addCategory(Intent.CATEGORY_OPENABLE)
        }

        currentActivity.startActivityForResult(
            Intent.createChooser(intent, "Select File"),
            PICK_FILE_REQUEST_CODE
        )
    }

    private fun openFile(path: String, result: Result) {
        try {

            val uri: Uri =
                if (path.startsWith("content://")) {
                    Uri.parse(path)
                } else {
                    var file = File(path)

                    if (!file.exists()) {
                        result.error(
                            "FILE_NOT_FOUND",
                            path,
                            null
                        )
                        return
                    }

                    FileProvider.getUriForFile(
                        context,
                        "${context.packageName}.fileprovider",
                        file
                    )
                }

            val mimeType = getMimeType(path)

            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, mimeType)

                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }

            context.startActivity(
                Intent.createChooser(intent, "Open with")
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
            result.success(true)

        } catch (e: Exception) {

            Log.e(
                "LocalFileOpener",
                "Open file error",
                e
            )

            result.error(
                "OPEN_ERROR",
                e.message,
                null
            )
        }
    }

    private fun getFileName(context: Context, uri: Uri): String {
    var fileName = "unknown_file"

    context.contentResolver.query(
        uri,
        arrayOf(OpenableColumns.DISPLAY_NAME),
        null,
        null,
        null
    )?.use { cursor ->

        val nameIndex =
            cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)

        if (nameIndex >= 0 && cursor.moveToFirst()) {
            fileName = cursor.getString(nameIndex)
        }
    }

    return fileName
}

    private fun copyToInternalStorage(
        context: Context,
        uri: Uri
    ): String {

        val originalName = getFileName(context, uri)

        val file = File(
            context.filesDir,
            originalName
        )

        context.contentResolver.openInputStream(uri)?.use { input ->
            file.outputStream().use { output ->
                input.copyTo(output)
            }
        }

        return file.absolutePath
    }

    private fun getMimeType(path: String): String {

        return try {

            if (path.startsWith("content://")) {

                context.contentResolver.getType(
                    Uri.parse(path)
                ) ?: "*/*"

            } 
            val extension =
                File(path).extension.lowercase()

            return MimeTypeMap.getSingleton()
                .getMimeTypeFromExtension(extension)
                ?: "*/*"

        } catch (_: Exception) {
            "*/*"
        }
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ): Boolean {

        if (requestCode != PICK_FILE_REQUEST_CODE) {
            return false
        }

        val result = pendingResult
        pendingResult = null

        if (result == null) {
            return true
        }

        if (resultCode != Activity.RESULT_OK) {
            result.success(null)
            return true
        }

        val uri = data?.data

        if (uri == null) {
            result.success(null)
            return true
        }

        try {

            val localPath =
                copyToInternalStorage(
                    context,
                    uri
                )

            result.success(localPath)

        } catch (e: Exception) {

            result.error(
                "COPY_ERROR",
                e.message,
                null
            )
        }

        return true
    }

    // ActivityAware

    override fun onAttachedToActivity(
        binding: ActivityPluginBinding
    ) {
        activity = binding.activity
        activityBinding = binding

        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(
        binding: ActivityPluginBinding
    ) {
        activity = binding.activity
        activityBinding = binding

        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }
}