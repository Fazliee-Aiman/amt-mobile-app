import 'package:flutter/material.dart';
import 'package:AMT_app/state/app_state.dart';
import 'package:AMT_app/utils/nfc_utils.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/Dealer/dealer_portal.dart';

class DealerInstallationScanPage extends StatefulWidget {
  const DealerInstallationScanPage({super.key});

  @override
  State<DealerInstallationScanPage> createState() =>
      _DealerInstallationScanPageState();
}

class _DealerInstallationScanPageState
    extends State<DealerInstallationScanPage> {
  String? _masterBoxId;
  String? _masterUid;
  final List<Map<String, String>> _children = [];
  bool _scanningMaster = false;
  bool _scanningChild = false;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final dealer = app.dealerName ?? 'Dealer';
    final box = _masterBoxId == null ? null : app.boxById(_masterBoxId!);
    final assignedToDealer = box != null && box.assignedDealer == dealer;
    return Scaffold(
      appBar: const AppHeader(title: 'Scan for Installation'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 1.5,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Step 1: Scan master tag at kotak',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE60012),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: (_scanningMaster || _scanningChild)
                            ? null
                            : () async {
                                setState(() => _scanningMaster = true);
                                try {
                                  final res = await scanNfc(demo: false);
                                  if (!mounted) return;
                                  final text =
                                      (res.labelNo != null &&
                                          res.labelNo!.isNotEmpty)
                                      ? res.labelNo!
                                      : (res.ndefRecords.isNotEmpty
                                            ? res.ndefRecords.first
                                            : res.tagUid);
                                  setState(() {
                                    _masterBoxId = text;
                                    _masterUid = res.tagUid;
                                  });
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Master UID ${res.tagUid} scanned',
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('NFC error: $e')),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _scanningMaster = false);
                                  }
                                }
                              },
                        icon: _scanningMaster
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.nfc),
                        label: Text(
                          _scanningMaster ? 'Scanning...' : 'Scan master (NFC)',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _masterBoxId == null
                        ? const SizedBox.shrink()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _kv('Master box ID', _masterBoxId!),
                              if (_masterUid != null)
                                _kv('Master UID', _masterUid!),
                              _kv(
                                'Assigned to',
                                assignedToDealer
                                    ? dealer
                                    : (box?.assignedDealer ?? '-'),
                              ),
                              if (box != null)
                                _kv(
                                  'Capacity used',
                                  '${box.usedCount}/${box.capacity}',
                                ),
                              if (!assignedToDealer)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    'Kotak not assigned to $dealer',
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 1.5,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Step 2: Scan child tags for this installation',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE60012),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed:
                            (_masterBoxId == null ||
                                !assignedToDealer ||
                                _scanningMaster ||
                                _scanningChild)
                            ? null
                            : () async {
                                setState(() => _scanningChild = true);
                                try {
                                  final res = await scanNfc(demo: false);
                                  if (!mounted) return;
                                  final text =
                                      (res.labelNo != null &&
                                          res.labelNo!.isNotEmpty)
                                      ? res.labelNo!
                                      : (res.ndefRecords.isNotEmpty
                                            ? res.ndefRecords.first
                                            : res.tagUid);
                                  setState(() {
                                    _children.add({
                                      'uid': res.tagUid,
                                      'text': text,
                                    });
                                  });
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('NFC error: $e')),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _scanningChild = false);
                                  }
                                }
                              },
                        icon: _scanningChild
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.add),
                        label: Text(
                          _scanningChild ? 'Scanning...' : 'Scan child and add',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._children.asMap().entries.map(
                      (entry) => ListTile(
                        leading: const Icon(Icons.tag),
                        title: Text(entry.value['text'] ?? ''),
                        subtitle: Text('UID: ${entry.value['uid'] ?? ''}'),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.redAccent,
                          ),
                          tooltip: 'Remove',
                          onPressed: () {
                            setState(() {
                              _children.removeAt(entry.key);
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE60012),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: (_masterBoxId == null || !assignedToDealer)
                    ? null
                    : () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DealerPortalPage(
                              prefillProductName: _children.isNotEmpty
                                  ? _children.first['text']
                                  : null,
                              prefillSku: _children.isNotEmpty
                                  ? _children.first['uid']
                                  : null,
                              prefillBoxId: _masterBoxId,
                              prefillChildTagsText: _children
                                  .map((c) => c['text'] ?? '')
                                  .where((s) => s.isNotEmpty)
                                  .toList(),
                              prefillChildTagsUid: _children
                                  .map((c) => c['uid'] ?? '')
                                  .where((s) => s.isNotEmpty)
                                  .toList(),
                            ),
                          ),
                        );
                        if (!mounted) return;
                        if (result is Map && (result['success'] == true)) {
                          Navigator.of(context).pop(true);
                        }
                      },
                icon: const Icon(Icons.assignment_add),
                label: const Text('Proceed to installation form'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(k, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
