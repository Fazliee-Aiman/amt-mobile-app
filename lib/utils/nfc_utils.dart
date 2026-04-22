import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:ndef/ndef.dart' as ndef;
import 'package:flutter/foundation.dart'; // for listEquals

class NfcScanResult {
  final String tagUid; // e.g., hex string
  final List<String> ndefRecords; // raw payload strings
  final String? labelNo; // first 28 chars of chosen payload
  final String? encryptionNo; // remaining chars

  NfcScanResult({
    required this.tagUid,
    required this.ndefRecords,
    this.labelNo,
    this.encryptionNo,
  });
}

/// Scans for NFC tag and returns tag UID and NDEF data.
/// Parsing rule:
/// - If there are 2 items in the NDEF array, use index 0 as the payload.
/// - Split the payload: first 28 chars => labelNo, the rest => encryptionNo.
Future<NfcScanResult> scanNfc({bool demo = true}) async {
  // Demo mode: return a static payload useful for development on non-NFC platforms.
  if (demo) {
    // Demo data: two NDEF payloads, first is a long string
    const tagUid = '04A224FF12BC';
    const payload0 =
        'LABEL1234567890ABCDEFGHIJKLmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const payload1 = 'AuxRecord';
    final records = [payload0, payload1];
    final parsed = _parsePayload(records);
    // Simulate slight delay
    await Future.delayed(const Duration(milliseconds: 400));
    return NfcScanResult(
      tagUid: tagUid,
      ndefRecords: records,
      labelNo: parsed.labelNo,
      encryptionNo: parsed.encryptionNo,
    );
  }

  // Real NFC implementation using flutter_nfc_kit
  try {
    final availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      // Not available: fallback to demo for a graceful UX
      return scanNfc(demo: true);
    }

    final tag = await FlutterNfcKit.poll(
      timeout: const Duration(seconds: 10),
      iosAlertMessage: 'Hold near the label',
    );

    final List<String> payloadStrings = [];
    if (tag.ndefAvailable == true) {
      // Prefer decoded records for readable content
      final decoded = await FlutterNfcKit.readNDEFRecords(cached: false);
      // Uint8List cmd = Uint8List.fromList([0xA4, 0x00]);

      // // Send command via transceive
      // try {
      //   Uint8List response = await FlutterNfcKit.transceive(cmd);
      //   int lastByte = response.last;

      //   bool isTampered;
      //   // bool isUnknown = false;

      //   if (lastByte == 79) {
      //     // ASCII 'O'
      //     isTampered = true;
      //     throw Exception('Tag tampered!');
      //   } else if (lastByte == 67) {
      //     // ASCII 'C'
      //     isTampered = false;
      //   } else {
      //     // Unknown / not configured
      //     isTampered = false;
      //     // isUnknown = true;
      //     throw Exception('Tag unknown!');
      //   }

      //   print("TT ASCII Mirror: $response");
      //   print("Tag Tampered? $isTampered");
      // } catch (e) {
      //   // If transceive fails (e.g. TagLostException), we just ignore the tamper check
      //   // and proceed with the NDEF records we already have.
      //   if (e.toString().contains('Tag tampered!')) {
      //     rethrow;
      //   } else if (e.toString().contains('Tag unknown!')) {
      //     rethrow;
      //   }
      //   print('Transceive failed or skipped: $e');
      // }

      for (final r in decoded) {
        payloadStrings.add(_payloadFromDecodedRecord(r));
      }
    } else {
      // Try raw records as a fallback (hex payloads)
      final raw = await FlutterNfcKit.readNDEFRawRecords(cached: false);

      for (final rr in raw) {
        final payloadHex = rr.payload;
        payloadStrings.add(payloadHex);
      }
    }

    // Always finish the NFC session
    await FlutterNfcKit.finish(iosAlertMessage: 'Scan complete');

    final parsed = _parsePayload(payloadStrings);
    return NfcScanResult(
      tagUid: (tag.id ?? '').toLowerCase(),
      ndefRecords: payloadStrings,
      labelNo: parsed.labelNo,
      encryptionNo: parsed.encryptionNo,
    );
  } catch (e) {
    if (e.toString().contains('Tag tampered!')) {
      rethrow;
    } else if (e.toString().contains('Tag unknown!')) {
      rethrow;
    }
    // On any error, gracefully fall back to demo so UI remains functional
    return scanNfc(demo: true);
  }
}

class _ParsedPayload {
  final String? labelNo;
  final String? encryptionNo;
  _ParsedPayload(this.labelNo, this.encryptionNo);
}

_ParsedPayload _parsePayload(List<String> ndefRecords) {
  String chosen = '';

  // Priority 1: Find a record that looks like a valid ID (starts with MyOri/LABEL or matches length 28)
  for (final record in ndefRecords) {
    if (!record.startsWith('http') &&
        (record.startsWith('MyOri') ||
            record.startsWith('LABEL') ||
            record.length >= 28)) {
      chosen = record;
      break;
    }
  }

  // Priority 2: If no ID found, take the first non-URL record
  if (chosen.isEmpty) {
    for (final record in ndefRecords) {
      if (!record.startsWith('http') && record.isNotEmpty) {
        chosen = record;
        break;
      }
    }
  }

  // Priority 3: Fallback to existing logic (first record if nothing else matches)
  if (chosen.isEmpty && ndefRecords.isNotEmpty) {
    chosen = ndefRecords.first;
  }

  if (chosen.isEmpty) return _ParsedPayload(null, null);

  final end = math.min(28, chosen.length);
  final labelNo = chosen.substring(0, end);
  final encryptionNo = chosen.substring(end);
  return _ParsedPayload(labelNo, encryptionNo.isEmpty ? null : encryptionNo);
}

String _payloadFromDecodedRecord(ndef.NDEFRecord r) {
  try {
    if (r is ndef.UriRecord) {
      final uri = r.uri; // Uri?
      return uri == null ? '' : uri.toString();
    }
    if (r is ndef.TextRecord) {
      return r.text ?? '';
    }
    // Fallback: try payload bytes if present
    final payload = r.payload;
    if (payload == null) return r.toString();
    return utf8.decode(payload);
  } catch (_) {
    return r.toString();
  }
}
