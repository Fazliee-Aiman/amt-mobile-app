import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/state/app_state.dart';

class DealerPortalPage extends StatefulWidget {
  final String? prefillProductName;
  final String? prefillSku;
  final String? prefillBoxId;
  final List<String>? prefillChildTagsText;
  final List<String>? prefillChildTagsUid;
  const DealerPortalPage({
    super.key,
    this.prefillProductName,
    this.prefillSku,
    this.prefillBoxId,
    this.prefillChildTagsText,
    this.prefillChildTagsUid,
  });

  @override
  State<DealerPortalPage> createState() => _DealerPortalPageState();
}

class _DealerPortalPageState extends State<DealerPortalPage> {
  final _formKey = GlobalKey<FormState>();
  String _vehicleModel = 'Perodua Alza';
  final TextEditingController _plateCtrl = TextEditingController();
  final TextEditingController _installerCtrl = TextEditingController();
  final TextEditingController _productCtrl = TextEditingController();
  final TextEditingController _customerNameCtrl = TextEditingController();
  final TextEditingController _customerPhoneCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  String? _selectedBoxId;
  List<String> _childTagsText = const [];

  @override
  void initState() {
    super.initState();
    if (widget.prefillProductName != null &&
        widget.prefillProductName!.isNotEmpty) {
      _productCtrl.text = widget.prefillProductName!;
    }
    if (widget.prefillBoxId != null && widget.prefillBoxId!.isNotEmpty) {
      _selectedBoxId = widget.prefillBoxId;
    }
    if (widget.prefillChildTagsText != null &&
        widget.prefillChildTagsText!.isNotEmpty) {
      _childTagsText = List<String>.from(widget.prefillChildTagsText!);
      if (_productCtrl.text.isEmpty) {
        _productCtrl.text = _childTagsText.first;
      }
    }
  }

  @override
  void dispose() {
    _plateCtrl.dispose();
    _installerCtrl.dispose();
    _productCtrl.dispose();
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final dealer = app.dealerName ?? 'Dealer';
    final dealerBoxes = app.boxesForDealer(dealer);
    final installsCount = app.records
        .where((r) => r.dealerName == dealer)
        .length;
    final totalCapacity = dealerBoxes.fold<int>(0, (s, b) => s + b.capacity);
    final totalUsed = dealerBoxes.fold<int>(0, (s, b) => s + b.usedCount);
    final boxItems = dealerBoxes
        .map(
          (b) => DropdownMenuItem<String>(
            value: b.id,
            child: Text('${b.id} (${b.remaining} left)'),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppHeader(title: 'Dealer: $dealer'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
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
                  child: Row(
                    children: [
                      Expanded(child: Text('Installs: $installsCount')),
                      Expanded(child: Text('Boxes: $totalUsed/$totalCapacity')),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedBoxId,
                items: boxItems,
                isExpanded: true,
                selectedItemBuilder: (context) => dealerBoxes
                    .map(
                      (b) => Text(
                        '${b.id} (${b.remaining} left)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    )
                    .toList(),
                decoration: const InputDecoration(
                  labelText: 'From which kotak (box ID)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (widget.prefillBoxId != null)
                    ? null
                    : (v) => setState(() => _selectedBoxId = v),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Choose a box' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _vehicleModel,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: 'Perodua Alza',
                    child: Text('Perodua Alza'),
                  ),
                  DropdownMenuItem(
                    value: 'Perodua Myvi',
                    child: Text('Perodua Myvi'),
                  ),
                  DropdownMenuItem(
                    value: 'Proton X70',
                    child: Text('Proton X70'),
                  ),
                ],
                decoration: const InputDecoration(
                  labelText: 'Vehicle model',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) =>
                    setState(() => _vehicleModel = v ?? _vehicleModel),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _plateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Plate number',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter plate number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: dealer,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Dealer's name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _installerCtrl,
                decoration: const InputDecoration(
                  labelText: "Installer's name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter installer name' : null,
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Installation date',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('${_date.day}-${_date.month}-${_date.year}'),
                    ),
                    IconButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setState(() => _date = picked);
                      },
                      icon: const Icon(Icons.date_range),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (_childTagsText.isNotEmpty)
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
                        const Text('Scanned product tags'),
                        const SizedBox(height: 8),
                        ..._childTagsText.map(
                          (t) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.tag,
                                  size: 18,
                                  color: Color(0xFFE60012),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(t)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _productCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product information / series',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter product series' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _customerNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Customer name (warranty activation)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter customer name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _customerPhoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Customer phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter phone' : null,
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
                    final valid = _formKey.currentState?.validate() ?? false;
                    if (!valid) return;
                    final boxId = _selectedBoxId!;
                    final box = app.boxById(boxId);
                    final needed = _childTagsText.isNotEmpty
                        ? _childTagsText.length
                        : 1;
                    if (box == null || box.remaining < needed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Box limit reached')),
                      );
                      return;
                    }
                    final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Confirm installation'),
                            content: const Text(
                              'Save this installation record?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Confirm'),
                              ),
                            ],
                          ),
                        ) ??
                        false;
                    if (!confirmed) return;
                    try {
                      app.recordInstallation(
                        InstallationRecord(
                          vehicleModel: _vehicleModel,
                          plateNumber: _plateCtrl.text.trim(),
                          dealerName: dealer,
                          installerName: _installerCtrl.text.trim(),
                          installationDate: _date,
                          productSeries: _productCtrl.text.trim(),
                          productSku: widget.prefillSku,
                          productTags: _childTagsText,
                          productUids: widget.prefillChildTagsUid,
                          customerName: _customerNameCtrl.text.trim(),
                          customerPhone: _customerPhoneCtrl.text.trim(),
                          boxId: boxId,
                        ),
                      );
                      Navigator.of(context).pop({'success': true});
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(e.toString())));
                    }
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Record installation'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
