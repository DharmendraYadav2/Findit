import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class PinataService {
  static const String _apiKey = "f8d9860bc578f348e7db";
  static const String _secretApiKey =
      "cbc9e2cf088f4aac641477b9d261fa7e830634fdf0a1e49bfcb762c8e6af9a56";

  // UPLOAD IMAGE TO PINATA
  Future<String?> uploadImage(String filePath) async {
    final url = Uri.parse("https://api.pinata.cloud/pinning/pinFileToIPFS");
    final request = http.MultipartRequest("POST", url)
      ..headers.addAll({
        "pinata_api_key": _apiKey,
        "pinata_secret_api_key": _secretApiKey,
      })
      ..files.add(await http.MultipartFile.fromPath("file", filePath));

    try {
      final response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseBody);
        return jsonResponse["IpfsHash"];
      } else {
        print("Failed to upload: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error uploading image: $e");
      return null;
    }
  }

  // Fetch an image from pinata and display in GUI
  Future<void> fetchImage(String cid, String savePath) async {
    final url = Uri.parse("https://gateway.pinata.cloud/ipfs/$cid");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final file = File(savePath);
        await file.writeAsBytes(response.bodyBytes);
        print("Image saved at $savePath");
      } else {
        print("Failed to fetch image: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching image: $e");
    }
  }
}

