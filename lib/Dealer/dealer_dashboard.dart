import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/state/app_state.dart';
// import 'package:AMT_app/Dealer/dealer_portal.dart';
import 'package:AMT_app/Dealer/dealer_installation_scan.dart';
import 'package:AMT_app/Dealer/dealer_box_detail_page.dart';

class DealerDashboardPage extends StatelessWidget {
  const DealerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final dealer = app.dealerName ?? 'Dealer';
    final boxes = app.boxesForDealer(dealer);
    final installs = app.records.where((r) => r.dealerName == dealer).toList();
    final totalCapacity = boxes.fold<int>(0, (s, b) => s + b.capacity);
    final totalUsed = boxes.fold<int>(0, (s, b) => s + b.usedCount);
    final remaining = totalCapacity - totalUsed;

    return Scaffold(
      appBar: AppHeader(title: 'Dealer Dashboard'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: _headline('Welcome, $dealer')),
                TextButton.icon(
                  onPressed: () {
                    app.logout();
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('Logged out')));
                  },
                  icon: const Icon(Icons.logout, color: Color(0xFFE60012)),
                  label: const Text(
                    'Logout',
                    style: TextStyle(color: Color(0xFFE60012)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statCard('Installs', installs.length.toString()),
                ),
                const SizedBox(width: 8),
                Expanded(child: _statCard('Used', totalUsed.toString())),
                const SizedBox(width: 8),
                Expanded(child: _statCard('Remaining', remaining.toString())),
              ],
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
                onPressed: () async {
                  final ok = await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DealerInstallationScanPage(),
                    ),
                  );
                  if (ok == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Installation successfully saved'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.assignment_add),
                label: const Text('Create installation'),
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Your Boxes'),
            ...boxes.map(
              (b) => Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('Box ${_stripPrefix(b.id)}'),
                  subtitle: Text('Dealer: ${b.assignedDealer ?? '-'}'),
                  trailing: Text('${b.usedCount}/${b.capacity}'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DealerBoxDetailPage(boxId: b.id),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Recent Installations'),
            ...installs
                .take(10)
                .map(
                  (r) => Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 1.5,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv('Dealer', r.dealerName),
                          _kv('Installer', r.installerName),
                          _kv(
                            'Date',
                            '${r.installationDate.day}-${r.installationDate.month}-${r.installationDate.year}',
                          ),
                          _kv('Customer', r.customerName),
                          _kv('Phone', r.customerPhone),
                          _kv('Plate', r.plateNumber),
                          _kv('Box ID', _stripPrefix(r.boxId)),
                          _kv(
                            'Installs Tag',
                            (r.productTags.isNotEmpty)
                                ? r.productTags.map(_stripPrefix).join(',\n')
                                : r.productSeries,
                          ),
                          _kv(
                            'Warranty until',
                            '${r.installationDate.day}-${r.installationDate.month}-${r.installationDate.year + 1}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _headline(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        const Icon(Icons.dashboard, color: Color(0xFFE60012)),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value) {
    return SizedBox(
      height: 100,
      child: Card(
        color: const Color(0xFFFFF2F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 1.5,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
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
            width: 110,
            child: Text(k, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            child: Text(
              v,
              softWrap: true,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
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
