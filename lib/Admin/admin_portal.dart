import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/state/app_state.dart';
import 'package:AMT_app/utils/nfc_utils.dart';

class AdminPortalPage extends StatefulWidget {
  const AdminPortalPage({super.key});

  @override
  State<AdminPortalPage> createState() => _AdminPortalPageState();
}

class _AdminPortalPageState extends State<AdminPortalPage> {
  final TextEditingController _boxIdCtrl = TextEditingController();
  String? _selectedDealer;
  final List<String> _dealerEmails = const ['dealer@myori.my'];
  bool _scanning = false;
  bool _filledAnim = false;

  String _nameFromEmail(String email) {
    final e = email.trim().toLowerCase();
    if (e == 'dealer@myori.my') return 'Dealer MyORI';
    final local = e.split('@').first;
    if (local.isEmpty) return 'Dealer MyORI';
    return local[0].toUpperCase() + local.substring(1);
  }

  @override
  void dispose() {
    _boxIdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final boxes = app.boxes;
    return Scaffold(
      appBar: const AppHeader(title: 'Admin Portal'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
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
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE60012),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: _scanning
                            ? null
                            : () async {
                                setState(() {
                                  _scanning = true;
                                  _filledAnim = false;
                                });
                                try {
                                  final res = await scanNfc(demo: false);
                                  if (!mounted) return;
                                  final payload =
                                      (res.labelNo != null &&
                                          res.labelNo!.isNotEmpty)
                                      ? res.labelNo!
                                      : (res.ndefRecords.isNotEmpty
                                            ? res.ndefRecords.first
                                            : res.tagUid);
                                  _boxIdCtrl.text = payload;
                                  setState(() {
                                    _filledAnim = true;
                                  });
                                } catch (_) {
                                  if (!mounted) return;
                                  setState(() {
                                    _filledAnim = false;
                                  });
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _scanning = false;
                                    });
                                  }
                                }
                              },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: _scanning
                              ? Row(
                                  key: const ValueKey('scan_loading'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Text('Scanning...'),
                                  ],
                                )
                              : Row(
                                  key: const ValueKey('scan_idle'),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.nfc),
                                    SizedBox(width: 8),
                                    Text('Scan master tag (NFC)'),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOut,
                      decoration: BoxDecoration(
                        color: _filledAnim
                            ? const Color(0xFFFFF2F2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        controller: _boxIdCtrl,
                        readOnly: true,
                        enableInteractiveSelection: false,
                        decoration: InputDecoration(
                          labelText: 'New box ID',
                          border: const OutlineInputBorder(),
                          hintText: 'Scan to fill',
                          suffixIcon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: _scanning
                                ? const Padding(
                                    padding: EdgeInsets.all(10),
                                    child: SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : (_boxIdCtrl.text.isNotEmpty
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: Colors.green,
                                        )
                                      : const Icon(
                                          Icons.do_not_disturb_on,
                                          color: Colors.black26,
                                        )),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _selectedDealer ?? 'No dealer',
                      isExpanded: true,
                      menuMaxHeight: 260,
                      items: [
                        const DropdownMenuItem(
                          value: 'No dealer',
                          child: Text('No dealer'),
                        ),
                        ..._dealerEmails.map(
                          (e) => DropdownMenuItem<String>(
                            value: _nameFromEmail(e),
                            child: Text(_nameFromEmail(e)),
                          ),
                        ),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Assign to dealer',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) => setState(
                        () => _selectedDealer = (v == 'No dealer') ? null : v,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE60012),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () {
                          final id = _boxIdCtrl.text.trim();
                          if (id.isEmpty) {
                            return;
                          }
                          try {
                            app.createBox(
                              id,
                              assignedDealer:
                                  (_selectedDealer == null ||
                                      _selectedDealer!.isEmpty)
                                  ? null
                                  : _selectedDealer,
                            );
                            _boxIdCtrl.clear();
                            setState(() => _selectedDealer = null);
                          } catch (e) {
                            setState(() {});
                          }
                        },
                        child: const Text('Create box (capacity 12)'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...boxes.map(
              (b) => Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 1.5,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('Box ${b.id}'),
                  subtitle: Text('Dealer: ${b.assignedDealer ?? '-'}'),
                  trailing: Text('${b.usedCount}/${b.capacity}'),
                  onTap: () => _openEditBoxDialog(context, b),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditBoxDialog(BuildContext context, DealerBox box) async {
    final app = AppStateScope.of(context);
    String selection = box.assignedDealer ?? 'No dealer';
    final names = ['No dealer', ..._dealerEmails.map(_nameFromEmail)];
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Box ${box.id}'),
          content: StatefulBuilder(
            builder: (context, setStateDialog) {
              return DropdownButtonFormField<String>(
                value: selection,
                items: names
                    .map(
                      (n) => DropdownMenuItem<String>(value: n, child: Text(n)),
                    )
                    .toList(),
                decoration: const InputDecoration(
                  labelText: 'Assign to dealer',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) =>
                    setStateDialog(() => selection = v ?? selection),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE60012),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onPressed: () {
                final dealerName = selection == 'No dealer' ? null : selection;
                try {
                  app.updateBox(box.id, assignedDealer: dealerName);
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(
                    this.context,
                  ).showSnackBar(const SnackBar(content: Text('Box updated')));
                } catch (e) {
                  ScaffoldMessenger.of(
                    this.context,
                  ).showSnackBar(SnackBar(content: Text(e.toString())));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}
