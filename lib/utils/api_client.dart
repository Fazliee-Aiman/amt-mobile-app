import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import 'nfc_utils.dart';

class ApiSubmitResult {
  final bool success;
  final int statusCode;
  final String body;

  ApiSubmitResult({
    required this.success,
    required this.statusCode,
    required this.body,
  });
}

class ApiClient {
  static const String _baseUrl = 'https://smartsecure.myori.my/api/v3';
  // Endpoint can be adjusted if the backend expects a specific path.
  static const String _nfcScanPath = '/product/info';

  static const String apiKey = '18|o0dYIHIczH3xdkhopNTEKQ7t0hruVnznDqPnvnBw';

  static Uri _uriFor(String path) => Uri.parse('$_baseUrl$path');

  /// Sends a scanned NFC payload to the backend.
  /// The payload includes UID, label_no, encryption_no, and raw NDEF records.
  static Future<ApiSubmitResult> submitNfcScan(NfcScanResult result) async {
    final payload = {
      'tag': result.tagUid,
      'lbl': result.labelNo,
      'enc': result.encryptionNo,
      'device': [],
    };

    try {
      final resp = await http.post(
        _uriFor(_nfcScanPath),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode(payload),
      );

      return ApiSubmitResult(
        success: resp.statusCode >= 200 && resp.statusCode < 300,
        statusCode: resp.statusCode,
        body: resp.body,
      );
    } catch (e) {
      return ApiSubmitResult(
        success: false,
        statusCode: -1,
        body: e.toString(),
      );
    }
  }
}
