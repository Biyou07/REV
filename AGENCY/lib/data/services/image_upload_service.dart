import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:rev/data/services/session_service.dart';
import 'package:rev/core/constants.dart';

class ImageUploadService {
  final String baseUrl;

  ImageUploadService({this.baseUrl = AppConstants.agencyApiBaseUrl});

  Future<List<Map<String, dynamic>>> uploadCarImages(
    String carId,
    List<File> newImages,
    List<String> existingImages,
  ) async {
    final url = Uri.parse('$baseUrl/cars/$carId/images');
    final token = SessionService.getToken();

    if (token == null) {
      throw Exception('Not authenticated');
    }

    final request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    // Add existing images list as JSON field
    if (existingImages.isNotEmpty) {
      // Create a JSON string of the list like ["url1", "url2"]
      final jsonString = existingImages.map((e) => '"$e"').toList().toString();
      request.fields['existingImages'] = jsonString; 
    }

    for (var i = 0; i < newImages.length; i++) {
      final file = newImages[i];
      final mimeType = lookupMimeType(file.path);
      final mediaType = mimeType != null
          ? MediaType.parse(mimeType)
          : MediaType('image', 'jpeg');

      request.files.add(
        await http.MultipartFile.fromPath(
          'images',
          file.path,
          contentType: mediaType,
        ),
      );
    }

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Parse response... actually we might just return success
        // The endpoint returns { success: true, message: "...", images: [...] }
        return []; // We can parse the images if needed, but repository handles data
      } else {
        throw Exception('Failed to upload images: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error uploading images: $e');
    }
  }
}
