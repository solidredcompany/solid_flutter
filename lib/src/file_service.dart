import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:solid_flutter/solid_flutter.dart';
import 'package:universal_html/html.dart' as html;

part 'file_service.g.dart';

class PhotoAccessDeniedException implements Exception {
  @override
  String toString() {
    return 'PhotoAccessDeniedException: The user did not grant permission to access the gallery';
  }
}

class ImageConversionException implements Exception {
  @override
  String toString() {
    return 'ImageConversionException: The image could not be converted';
  }
}

class PickedFileResult {
  Uint8List bytes;
  String name;

  /// The mime type of the file.
  String contentType;

  PickedFileResult({
    required this.bytes,
    required this.name,
    required this.contentType,
  });
}

@Riverpod(keepAlive: true)
CacheRepository cacheRepository(Ref ref) {
  return CacheRepository(DefaultCacheManager());
}

/// Repository for caching files.
class CacheRepository {
  CacheRepository(this._cacheManager);

  final CacheManager _cacheManager;

  Future<File> getSingleFile(String url) async => await _cacheManager.getSingleFile(url);
}

@Riverpod(keepAlive: true)
ImagePicker imagePicker(Ref ref) {
  return ImagePicker();
}

abstract class FileServiceBase {
  FileServiceBase({
    required this.cacheRepository,
    required this.imagePicker,
  });

  final CacheRepository cacheRepository;
  final ImagePicker imagePicker;

  static final _log = getLogger('FileServiceBase');

  /// Open a URL using the platform's default method, usually a browser or
  /// another app.
  void openFileExternally(String url);

  /// Open a PDF file from a local path.
  ///
  /// The file should preferably be opened in the app.
  /// This method is called by [openFileFromUrl] when the file is a PDF and
  /// the app isn't running on the web.
  void openPdf(String fileName, String filePath);

  /// Open an image from a local path.
  ///
  /// The image should be opened in the app.
  /// This method is called by [openFileFromUrl] when the file is an image and
  /// the app isn't running on the web.
  void openImage(String fileName, String filePath);

  /// Show an error to the user that a file could not be opened.
  void onFileOpenFailed();

  /// Method called when a file download fails.
  void onDownloadFailed(DioException e);

  /// Opens a file from [url].
  ///
  /// Depending on the file type and platform, it is opened either in the app
  /// or externally. The file will be downloaded (and cached) before being opened.
  Future<void> openFileFromUrl(String contentType, String fileName, String url) async {
    if (kIsWeb) {
      openFileExternally(url);
      return;
    }

    final path = (await cacheRepository.getSingleFile(url)).path;

    if (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android) {
      if (contentType == 'application/pdf') {
        openPdf(fileName, path);
        return;
      }
      if (contentType.split('/').first == 'image') {
        openImage(fileName, path);
        return;
      }
    }

    final opened = await OpenFile.open(path);

    if (opened.type != ResultType.done) {
      onFileOpenFailed();
    }
  }

  /// Open a file from a local path.
  Future<void> openFileFromPath(String path) async {
    final opened = await OpenFile.open(path);

    if (opened.type != ResultType.done) {
      onFileOpenFailed();
    }
  }

  /// Download a file from [url] and save it to a location accessible by the user.
  ///
  /// Returns the path of the downloaded file on success.
  Future<String?> downloadFileFromUrl(
    String fileName,
    String url, {
    void Function(int value, int total)? onDownloadProgress,
  }) async {
    if (kIsWeb) {
      final anchor = html.document.createElement('a') as html.AnchorElement
        ..href = url
        ..target = '_blank'
        ..style.display = 'none'
        ..download = fileName;

      html.document.body!.children.add(anchor);

      anchor.click();

      html.document.body!.children.remove(anchor);
      html.Url.revokeObjectUrl(url);

      return null;
    }

    String directory;

    if (defaultTargetPlatform == TargetPlatform.android) {
      directory = '/storage/emulated/0/Download';
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      directory = (await getApplicationDocumentsDirectory()).path;
    } else {
      directory = (await getDownloadsDirectory())!.path;
    }

    return await _downloadFileFromUrl(fileName, url, directory, onDownloadProgress);
  }

  /// Download a file from a url and return the path of the file.
  Future<String> _downloadFileFromUrl(
    String fileName,
    String url,
    String directory,
    void Function(int value, int total)? onDownloadProgress,
  ) async {
    var suffixNumber = 1;

    // Increment suffix number until a filename that does not exist yet is found.
    while (await File('$directory/$fileName').exists()) {
      final ending = extension(fileName);
      final base = fileName.replaceAll(RegExp(r'( \(\d\))?' '$ending' r'$'), '');

      fileName = '$base (${suffixNumber++})$ending';
    }

    try {
      await Dio().download(
        url,
        '$directory/$fileName',
        onReceiveProgress: onDownloadProgress,
      );
    } on DioException catch (e) {
      onDownloadFailed(e);
    }

    return '$directory/$fileName';
  }

  /// Share a file using the platforms sharing dialog.
  ///
  /// Downloads the file from [url] before sharing it.
  /// [sharePositionOrigin] is required on iPads.
  Future<ShareResult> shareFile(
    String url,
    Rect? sharePositionOrigin,
  ) async {
    final path = (await cacheRepository.getSingleFile(url)).path;

    return Share.shareXFiles(
      [XFile(path)],
      sharePositionOrigin: sharePositionOrigin,
    );
  }

  /// Pick one or more files.
  ///
  /// To pick images, prefer using [pickImage] to pick a compressed jpg instead.
  Future<List<PickedFileResult>?> pickFiles({
    FileType type = FileType.any,
    bool multiple = false,
    List<String>? allowedExtensions,
    double? maxImageWidth = 2000,
    double? maxImageHeight = 2000,
    int? imageQuality = 40,
  }) async {
    if (type == FileType.image && !multiple && allowedExtensions == null) {
      final image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        maxHeight: maxImageHeight,
        maxWidth: maxImageWidth,
        imageQuality: imageQuality,
      );

      if (image == null) return null;

      return [
        PickedFileResult(
          bytes: await image.readAsBytes(),
          name: image.name,
          contentType: image.mimeType ?? lookupMimeType(image.name) ?? 'image/*',
        )
      ];
    } else {
      final files = (await FilePicker.platform.pickFiles(
        type: type,
        allowMultiple: multiple,
        allowedExtensions: allowedExtensions,
        // `withdata` is required to get the bytes of the file. This might cause
        // issues on devices with limited memory. In that case I need to come up
        // with another solution (using the file path on supported platforms
        // for example)
        withData: true,
      ))
          ?.files;

      if (files == null) return null;

      return files
          .map((e) => PickedFileResult(
                bytes: e.bytes!,
                name: e.name,
                contentType: lookupMimeType(e.name) ?? 'application/octet-stream',
              ))
          .toList();
    }
  }

  /// Pick a folder.
  ///
  /// Returns a list of picked files grouped by relative path.
  Future<Map<String, List<PickedFileResult>>> pickFolder() async {
    var pickedFiles = <String, List<PickedFileResult>>{};

    if (kIsWeb) {
      pickedFiles = await _pickFolderOnWeb();
    } else {
      final path = await FilePicker.platform.getDirectoryPath();

      if (path == null) {
        return {};
      }

      // Remove the folder name, since we want that included in the relativePath
      // (see below), to match the functionality on web.
      final pathToFolder = path.replaceAll(RegExp(r'[^\/]+$'), '');

      // The files to itterate through should now be the path plus the folder name,
      // since the folder name has been separated from the path.
      await for (final file in Directory(path).list(recursive: true)) {
        // Ignore all sub-folders.
        if (file is File) {
          final fileName = file.uri.pathSegments.last;
          // Remove the part of the path that is the same for all folders
          // (except the name of the selected folder). Also remove the file name.
          final relativePath = file.path.replaceFirst(pathToFolder, '').replaceAll(RegExp(r'[^\/]+$'), '');

          pickedFiles[relativePath] ??= [];

          pickedFiles[relativePath]!.add(PickedFileResult(
            bytes: await file.readAsBytes(),
            name: fileName,
            contentType: lookupMimeType(fileName) ?? 'application/octet-stream',
          ));
        }
      }
    }
    return pickedFiles;
  }

  Future<Map<String, List<PickedFileResult>>> _pickFolderOnWeb() async {
    final pickedFiles = <String, List<PickedFileResult>>{};

    // The completer is required to be able to do async work inside the listen callback.
    final completer = Completer<Map<String, List<PickedFileResult>>>();

    final input = html.InputElement()
      ..type = 'file'
      ..directory = true;
    input.click();

    input.onChange.listen((event) async {
      final files = input.files;

      if (files == null) {
        completer.complete({});
        return;
      }

      for (final file in files) {
        final reader = html.FileReader();

        reader.readAsArrayBuffer(file);

        await reader.onLoad.first;

        // relativePath might be null in some browsers.
        // If this becomes a problem, we should consider adding an error message.
        if (file.relativePath == null) {
          completer.complete({});
          return;
        }

        // Remove the file name from the path (keeping the trailing slash).
        final relativePath = file.relativePath!.replaceAll(RegExp(r'[^\/]+$'), '');

        pickedFiles[relativePath] ??= [];

        pickedFiles[relativePath]!.add(PickedFileResult(
          bytes: reader.result as Uint8List,
          name: file.name,
          contentType: lookupMimeType(file.name) ?? 'application/octet-stream',
        ));
      }

      completer.complete(pickedFiles);
    });

    return completer.future;
  }

  /// Pick one or more images as compressed JPGs.
  ///
  /// [maxImageSize] is the maximum pixel size of the image.
  Future<List<XFile>> pickImage({
    bool multiple = false,
    double maxImageSize = 1000,
    int imageQuality = 75,
  }) async {
    late final List<XFile> images;

    if (multiple) {
      try {
        images = await imagePicker.pickMultiImage(maxWidth: maxImageSize, maxHeight: maxImageSize);
      } on PlatformException catch (e) {
        if (e.code == 'photo_access_denied') {
          _log.i('User did not grant permission to access the gallery.');

          throw PhotoAccessDeniedException();
        }
        rethrow;
      }
    } else {
      try {
        final image = await imagePicker.pickImage(
          source: ImageSource.gallery,
          maxWidth: maxImageSize,
          maxHeight: maxImageSize,
        );

        image == null ? images = [] : images = [image];
      } on PlatformException catch (e) {
        if (e.code == 'photo_access_denied') {
          _log.i('User did not grant permission to access the gallery.');

          throw PhotoAccessDeniedException();
        }
        rethrow;
      }
    }

    final results = await Future.wait(images.map((e) => imageToJpg(file: e, quality: imageQuality)));

    return results;
  }

  /// Converts an image of any format into a compressed jpg.
  Future<XFile> imageToJpg({
    required XFile file,
    int quality = 75,
  }) async {
    // Derive the output name from the source file so the name survives
    // XFile.fromData on Android (where XFile.name from fromData returns '').
    // Strip the original extension and replace with .jpg.
    final sourceName = file.name;
    final baseName = sourceName.isNotEmpty
        ? sourceName.contains('.')
            ? sourceName.substring(0, sourceName.lastIndexOf('.'))
            : sourceName
        : 'img_${Random().nextInt(10000)}';
    final imageName = '$baseName.jpg';

    final encodedImage = await FlutterImageCompress.compressWithList(
      await file.readAsBytes(),
      quality: quality,
    );

    // On web, paths aren't available so we must use XFile.fromData.
    // On native platforms XFile.fromData silently drops the name on Android,
    // so write to a real temp file instead — XFile(path) reliably exposes the name.
    if (kIsWeb) {
      return XFile.fromData(
        encodedImage,
        mimeType: 'image/jpeg',
        name: imageName,
      );
    }

    final tempDir = await getTemporaryDirectory();
    final tempFile = File('${tempDir.path}/$imageName');
    await tempFile.writeAsBytes(encodedImage);
    return XFile(tempFile.path, mimeType: 'image/jpeg', name: imageName);
  }

  /// Get an icon representing the file based on its mime type.
  IconData iconFromMimeType(String? mimeType) {
    final type = mimeType?.split('/').first;

    switch (type) {
      case 'image':
        return FontAwesomeIcons.thinFileImage;
      case 'audio':
        return FontAwesomeIcons.thinFileAudio;
      case 'video':
        return FontAwesomeIcons.thinFileVideo;
      case null:
      default:
        break;
    }

    switch (mimeType) {
      case null:
        return FontAwesomeIcons.thinFolder;
      case 'text/plain':
        return FontAwesomeIcons.thinFileLines;
      case 'application/pdf':
        return FontAwesomeIcons.thinFilePdf;
      case 'application/msword':
      case 'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
      case 'application/vnd.openxmlformats-officedocument.wordprocessingml.template':
      case 'application/vnd.ms-word.document.macroEnabled.12':
      case 'application/vnd.ms-word.template.macroEnabled.12':
      case 'application/vnd.ms-word':
      case 'application/vnd.oasis.opendocument.text':
      case 'application/vnd.openxmlformats-officedocument.wordprocessingml':
        return FontAwesomeIcons.thinFileWord;
      case 'application/vnd.ms-excel':
      case 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
      case 'application/vnd.openxmlformats-officedocument.spreadsheetml.template':
      case 'application/vnd.ms-excel.sheet.macroEnabled.12':
      case 'application/vnd.ms-excel.template.macroEnabled.12':
      case 'application/vnd.ms-excel.addin.macroEnabled.12':
      case 'application/vnd.ms-excel.sheet.binary.macroEnabled.12':
      case 'application/vnd.openxmlformats-officedocument.spreadsheetml':
      case 'application/vnd.oasis.opendocument.spreadsheet':
        return FontAwesomeIcons.thinFileExcel;
      case 'application/vnd.ms-powerpoint':
      case 'application/vnd.openxmlformats-officedocument.presentationml':
      case 'application/vnd.oasis.opendocument.presentation':
      case 'application/vnd.openxmlformats-officedocument.presentationml.presentation':
      case 'application/vnd.openxmlformats-officedocument.presentationml.template':
      case 'application/vnd.openxmlformats-officedocument.presentationml.slideshow':
      case 'application/vnd.ms-powerpoint.addin.macroEnabled.12':
      case 'application/vnd.ms-powerpoint.presentation.macroEnabled.12':
      case 'application/vnd.ms-powerpoint.template.macroEnabled.12':
      case 'application/vnd.ms-powerpoint.slideshow.macroEnabled.12':
        return FontAwesomeIcons.thinFilePowerpoint;
      case 'text/html':
      case 'text/css':
      case 'text/x-shellscript':
      case 'application/x-shellscript':
      case 'application/json':
        return FontAwesomeIcons.thinFileCode;
      case 'application/gzip':
      case 'application/zip':
      case 'application/x-tar':
        return FontAwesomeIcons.thinFileZipper;
      default:
        return FontAwesomeIcons.thinFile;
    }
  }
}
