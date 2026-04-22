import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/state/app_state.dart';
import 'package:AMT_app/Admin/admin_portal.dart';
import 'package:AMT_app/Homepage/homepage.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final boxes = app.boxes;
    final records = app.records;
    final assigned = boxes.where((b) => b.assignedDealer != null).length;
    final unassigned = boxes.length - assigned;
    final totalCapacity = boxes.fold<int>(0, (s, b) => s + b.capacity);
    final totalUsed = boxes.fold<int>(0, (s, b) => s + b.usedCount);
    final uniqueDealers = boxes
        .map((b) => b.assignedDealer)
        .whereType<String>()
        .toSet();

    return Scaffold(
      appBar: AppHeader(
        title: 'Admin Dashboard',
        leading: IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
          onPressed: () {
            app.logout();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const Homepage()),
              (route) => false,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: _statCard('Boxes', boxes.length.toString())),
                const SizedBox(width: 8),
                Expanded(child: _statCard('Assigned', assigned.toString())),
                const SizedBox(width: 8),
                Expanded(child: _statCard('Unassigned', unassigned.toString())),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _statCard('Installations', records.length.toString()),
                ),
                const SizedBox(width: 8),
                Expanded(child: _statCard('Used', totalUsed.toString())),
                const SizedBox(width: 8),
                Expanded(
                  child: _statCard('Capacity', totalCapacity.toString()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionTitle('Quick Actions'),
            const SizedBox(height: 12),
            GridView(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 150,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _actionCard(
                  icon: Icons.verified_user,
                  title: 'Activate Authentic Control',
                  subtitle: 'Enable product checks',
                  onTap: () => _showActivateControl(context),
                ),
                _actionCard(
                  icon: Icons.inventory,
                  title: 'Manage Inventory',
                  subtitle: 'Stock overview',
                  onTap: () => _showInventory(context, boxes),
                ),
                _actionCard(
                  icon: Icons.group,
                  title: 'Manage Dealers',
                  subtitle: '${uniqueDealers.length} dealers',
                  onTap: () =>
                      _showDealers(context, uniqueDealers.toList(), boxes),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE60012),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminPortalPage()),
                  );
                },
                icon: const Icon(Icons.add_box),
                label: const Text('Create / Assign Box'),
              ),
            ),
          ],
        ),
      ),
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

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 1.5,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFFE60012), size: 22),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActivateControl(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Authentic Control',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text('Configure authenticity checks for products and labels.'),
            ],
          ),
        );
      },
    );
  }

  void _showInventory(BuildContext context, List<DealerBox> boxes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onVerticalDragEnd: (details) {
                        if (details.primaryVelocity != null &&
                            details.primaryVelocity! > 0) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.inventory, color: Color(0xFFE60012)),
                        SizedBox(width: 8),
                        Text(
                          'Inventory',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...boxes.map(
                      (b) => Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 1.5,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text('Box ${b.id}'),
                          subtitle: Text('Dealer: ${b.assignedDealer ?? '-'}'),
                          trailing: Text('${b.usedCount}/${b.capacity}'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDealers(
    BuildContext context,
    List<String> dealers,
    List<DealerBox> boxes,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onVerticalDragEnd: (details) {
                        if (details.primaryVelocity != null &&
                            details.primaryVelocity! > 0) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.group, color: Color(0xFFE60012)),
                        SizedBox(width: 8),
                        Text(
                          'Manage Dealers',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (dealers.isEmpty)
                      const Text(
                        'No dealers yet',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ...dealers.map((name) {
                      final count = boxes
                          .where((b) => b.assignedDealer == name)
                          .length;
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 1.5,
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: const Icon(
                            Icons.store,
                            color: Color(0xFFE60012),
                          ),
                          title: Text(name),
                          subtitle: Text('Boxes: $count'),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
