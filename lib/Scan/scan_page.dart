import 'dart:convert';
import 'package:flutter/material.dart';
import '../utils/nfc_utils.dart';
import '../utils/api_client.dart';
import 'scan_result_page.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  static const brandColor = Color(0xFFFFC107);
  static const Duration _minScanDuration = Duration.zero;
  bool _scanning = false;
  NfcScanResult? _result;
  bool _wasCancelled = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onDoubleTap: _onLogoDoubleTap,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/myori.png',
                  width: 130,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Press Scan & Check',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Color.fromARGB(255, 0, 0, 0),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 180,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  foregroundColor: const Color(0xFF111827),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 2,
                ),
                onPressed: _scanning ? _onCancelPressed : _onScanPressed,
                child: Text(
                  _scanning ? 'STOP' : 'SCAN & CHECK',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (_scanning) ...[
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: brandColor),
              const SizedBox(height: 8),
              const Text(
                'Scanning...',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showErrorDialog() async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.cancel, color: Colors.red, size: 64),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Unreadable/invalid tag',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandColor,
                      foregroundColor: const Color(0xFF111827),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _onScanPressed() async {
    final start = DateTime.now();
    setState(() {
      _scanning = true;
      _result = null;
      _wasCancelled = false;
    });
    try {
      final res = await scanNfc(demo: false);
      if (_wasCancelled) {
        return;
      }
      setState(() => _result = res);
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('NFC read complete. Submitting...')),
      // );

      // Submit the NFC scan result to the backend API.
      final submit = await ApiClient.submitNfcScan(res);
      if (submit.success) {
        try {
          final Map<String, dynamic> j =
              jsonDecode(submit.body) as Map<String, dynamic>;
          final dynamic data = j['data'];

          final String? apiMsg = j['msg'] as String?;
          if (data == null && apiMsg == 'Not SmartSecure Label') {
            final diff = DateTime.now().difference(start);
            if (diff < _minScanDuration) {
              await Future.delayed(_minScanDuration - diff);
            }
            if (mounted) {
              _showErrorDialog();
            }
          } else {
            final dynamic product = j['data'][0]['product'];
            final dynamic company = j['data'][0]['company'];
            final dynamic certs = j['data'][0]['certs'];
            final dynamic photos = j['data'][0]['photos'];

            // Navigate directly to result page
            if (mounted) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ScanResultPage(
                    product: (product is Map<String, dynamic>)
                        ? product
                        : (product as Map?)?.cast<String, dynamic>(),
                    company: (company is Map<String, dynamic>)
                        ? company
                        : (company as Map?)?.cast<String, dynamic>(),
                    certs: (certs is List) ? certs : null,
                    photos: (photos is List) ? photos : null,
                    tagLabel:
                        _result?.labelNo ??
                        ((_result?.ndefRecords.isNotEmpty ?? false)
                            ? _result!.ndefRecords.first
                            : _result?.tagUid),
                    tagUid: _result?.tagUid,
                  ),
                ),
              );
            }
          }
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Submitted to API (status ${submit.statusCode}).',
                ),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Submit failed (status ${submit.statusCode}).'),
            ),
          );
        }
      }
    } catch (e) {
      if (!_wasCancelled) {
        final diff = DateTime.now().difference(start);
        if (diff < _minScanDuration) {
          await Future.delayed(_minScanDuration - diff);
        }
        if (mounted) {
          _showErrorDialog();
        }
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _onCancelPressed() async {
    if (!_scanning) return;
    setState(() {
      _wasCancelled = true;
    });
    try {} catch (_) {}
    if (mounted) {
      setState(() {
        _scanning = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Scan cancelled')));
    }
  }

  Future<void> _onLogoDoubleTap() async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _result = null;
    });
    try {
      const tag = '53ed2ffe010001';
      const payload = 'MyOriSmartSecureDEMO00005306';
      final end = payload.length < 28 ? payload.length : 28;
      final labelNo = payload.substring(0, end);
      final encryptionNo = payload.substring(end);

      final demo = NfcScanResult(
        tagUid: tag,
        ndefRecords: const [payload],
        labelNo: labelNo,
        encryptionNo: encryptionNo.isEmpty ? null : encryptionNo,
      );

      final submit = await ApiClient.submitNfcScan(demo);
      if (submit.success) {
        try {
          final Map<String, dynamic> j =
              jsonDecode(submit.body) as Map<String, dynamic>;
          final dynamic data = j['data'];

          final String? apiMsg = j['msg'] as String?;
          if (data == null && apiMsg == 'Not SmartSecure Label') {
            if (mounted) {
              _showErrorDialog();
            }
          } else {
            final dynamic product = j['data'][0]['product'];
            final dynamic company = j['data'][0]['company'];
            final dynamic certs = j['data'][0]['certs'];
            final dynamic photos = j['data'][0]['photos'];

            if (mounted) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ScanResultPage(
                    product: (product is Map<String, dynamic>)
                        ? product
                        : (product as Map?)?.cast<String, dynamic>(),
                    company: (company is Map<String, dynamic>)
                        ? company
                        : (company as Map?)?.cast<String, dynamic>(),
                    certs: (certs is List) ? certs : null,
                    photos: (photos is List) ? photos : null,
                    tagLabel:
                        demo.labelNo ??
                        ((demo.ndefRecords.isNotEmpty)
                            ? demo.ndefRecords.first
                            : demo.tagUid),
                    tagUid: demo.tagUid,
                  ),
                ),
              );
            }
          }
        } catch (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Submitted to API (status ${submit.statusCode}).',
                ),
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Submit failed (status ${submit.statusCode}).'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Bypass error: $e')));
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }
}
