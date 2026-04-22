import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/state/app_state.dart';

class DealerBoxDetailPage extends StatelessWidget {
  final String boxId;
  const DealerBoxDetailPage({super.key, required this.boxId});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final box = app.boxById(boxId);
    final installs = app.records.where((r) => r.boxId == boxId).toList();
    final dealer = box?.assignedDealer ?? '-';
    final used = box?.usedCount ?? 0;
    final capacity = box?.capacity ?? 0;
    final remaining = (box == null) ? 0 : box.remaining;
    return Scaffold(
      appBar: const AppHeader(title: 'Box Details'),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kv('Box ID', _stripPrefix(boxId)),
                    _kv('Dealer', dealer),
                    _kv('Capacity used', '$used/$capacity'),
                    _kv('Remaining', remaining.toString()),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Child tags in this box',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (installs.isEmpty)
                      const Text(
                        'No child tags recorded for this box',
                        style: TextStyle(color: Colors.black54),
                      )
                    else
                      ...installs.map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _kv(
                                'Date',
                                '${r.installationDate.day}-${r.installationDate.month}-${r.installationDate.year}',
                              ),
                              _kv('Installer', r.installerName),
                              _kv('Customer', r.customerName),
                              _kv(
                                'Product ID',
                                r.productTags.map(_stripPrefix).join(',\n'),
                              ),
                              if ((r.productUids ?? const []).isNotEmpty)
                                _kv('UIDs', r.productUids!.join(',\n')),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    if (v.isEmpty) return const SizedBox.shrink();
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

  String _stripPrefix(String v) {
    const p = 'MyOriSmartSecure';
    return v.startsWith(p) ? v.substring(p.length) : v;
  }
}
