import 'package:flutter/material.dart';
import 'package:AMT_app/state/app_state.dart';
import 'package:AMT_app/Scan/tracking_page.dart';

class ScanResultPage extends StatefulWidget {
  final Map<String, dynamic>? product;
  final Map<String, dynamic>? company;
  final List<dynamic>? certs;
  final List<dynamic>? photos;
  final String? tagLabel;
  final String? tagUid;

  const ScanResultPage({
    super.key,
    this.product,
    this.company,
    this.certs,
    this.photos,
    this.tagLabel,
    this.tagUid,
  });

  @override
  State<ScanResultPage> createState() => _ScanResultPageState();
}

class _ScanResultPageState extends State<ScanResultPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _descExpanded = false;
  static const Color brandYellow = Color(0xFFFFC107);
  static const Color brandYellowDeep = Color(0xFFF59E0B);
  static const Color ink = Color(0xFF111827);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showAuthenticationDialog();
    });
  }

  void _showAuthenticationDialog() {
    showDialog(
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
                    color: brandYellow.withOpacity(0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AUTHENTIC',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This product is verified as authentic.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandYellow,
                      foregroundColor: ink,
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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final role = app.role;
    final dealerName = app.dealerName;
    final p = widget.product ?? const {};
    final detail = (p['detail'] ?? '')?.toString() ?? '';
    final description = (p['description'] ?? '')?.toString() ?? '';
    final manufactured = (p['manufactured'] ?? '')?.toString() ?? '';
    final category = (p['category'] ?? '')?.toString() ?? '';
    final subcategory = (p['subcategory'] ?? '')?.toString() ?? '';
    final sku = (p['sku'] ?? '')?.toString() ?? '';

    final photos = widget.photos ?? const [];
    final hasPhotos = photos.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFDF5),
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'ASSET DETAIL',
          style: TextStyle(color: ink, fontWeight: FontWeight.bold),
        ),
        backgroundColor: brandYellow,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo slider
            SizedBox(
              height: 260,
              width: double.infinity,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemCount: hasPhotos ? photos.length : 1,
                    itemBuilder: (context, index) {
                      final url = hasPhotos
                          ? _photoUrlFrom(photos[index])
                          : null;
                      if (url == null || url.isEmpty) {
                        return Container(
                          color: Colors.black12,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.black38,
                          ),
                        );
                      }
                      return GestureDetector(
                        onTap: () => _openPhoto(url, index),
                        child: Hero(
                          tag: 'photo_$index',
                          child: Image.network(
                            url,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                            (progress.expectedTotalBytes!)
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stack) => Container(
                              color: Colors.black12,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.broken_image,
                                size: 64,
                                color: Colors.black38,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  // Gradient overlay for readability
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withOpacity(0.25),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Dots indicator
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(hasPhotos ? photos.length : 1, (
                        i,
                      ) {
                        final active = i == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 14 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: active ? brandYellowDeep : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              if (active)
                                const BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),

            // Product title bar (Grey background)
            Container(
              width: double.infinity,
              color: const Color(0xFFFFF8E1),
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 24.0,
              ),
              child: Text(
                [detail].where((s) => s.isNotEmpty).join(' ').toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: ink,
                  height: 1.1,
                ),
              ),
            ),

            // Product Details List
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (role == UserRole.dealer && dealerName != null) ...[
                    Text(
                      'Logged in as Dealer: $dealerName',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const Divider(),
                  ],

                  _kv('FARMER', manufactured),
                  _kv('Category', category),
                  _kv('Subcategory', subcategory),
                  _kv('SKU', sku),

                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.black87,
                        height: 1.4,
                      ),
                      maxLines: _descExpanded ? null : 4,
                      overflow: _descExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _descExpanded = !_descExpanded),
                        child: Text(
                          _descExpanded ? 'Show less' : 'Show more',
                          style: const TextStyle(color: Color(0xFFB45309)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brandYellow,
                    foregroundColor: ink,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _showDetailsMenu,
                  icon: const Icon(Icons.list),
                  label: const Text('MORE DETAILS'),
                ),
              ),
              if (role == UserRole.dealer) const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }

  String? _photoUrlFrom(dynamic item) {
    if (item == null) return null;
    if (item is String) return item;
    if (item is Map) {
      final url =
          item['url'] ??
          item['path'] ??
          item['image'] ??
          item['photo'] ??
          item['src'];
      return url?.toString();
    }
    return null;
  }

  Widget _kv(String k, String v) {
    if (v.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                k.toUpperCase(),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                v,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Colors.black12),
      ],
    );
  }

  void _showManufacturerSheet() {
    final c = widget.company ?? const {};
    final role = (c['role'] ?? '')?.toString() ?? '';
    final phone = (c['phone'] ?? '')?.toString() ?? '';
    final fax = (c['fax'] ?? '')?.toString() ?? '';
    final email = (c['email'] ?? '')?.toString() ?? '';
    final website = (c['website'] ?? '')?.toString() ?? '';

    // Extract farmer-related details from product data
    final p = widget.product ?? const {};
    final origin = (p['origin'] ?? 'Balik Pulau, Penang').toString();
    final farmerName = (p['farmer_name'] ?? 'Mr. Chong').toString();
    final farmerBackground =
        (p['farmer_background'] ??
                'Expert in Musang King cultivation with over 15 years of experience.')
            .toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'FARMER',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            Future.delayed(
                              const Duration(milliseconds: 100),
                              () {
                                if (mounted) _showDetailsMenu();
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Using a simple list style instead of Card to match example image 1
                    _kv('Status', role), // Assuming role is status
                    _kv('Name', farmerName),
                    // _kv('Name', name.isNotEmpty ? name : farmerName),
                    // _kv('Address', address.isNotEmpty ? address : farmLocation),
                    _kv('Place of Origin', origin),
                    _kv('Farmer Background', farmerBackground),
                    _kv('Phone', phone),
                    _kv('Fax', fax),
                    _kv('Email', email),
                    _kv('Website', website),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDetailsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // Allow it to grow if needed
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Details',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _menuItem(
                        'Product',
                        onTap: () {
                          Navigator.pop(context);
                          _showProductSheet();
                        },
                      ),
                      _menuItem(
                        'Farmer',
                        onTap: () {
                          Navigator.pop(context);
                          _showManufacturerSheet();
                        },
                      ),
                      _menuItem(
                        'Certifications',
                        onTap: () {
                          Navigator.pop(context);
                          _showCertsSheet();
                        },
                      ),
                      // _menuItem('Recognitions', onTap: () {}), // Placeholder
                      _menuItem(
                        'Tracking',
                        onTap: () {
                          Navigator.pop(context);
                          _showTrackingPage();
                        },
                      ),
                      // _menuItem('Feedback', onTap: () {}), // Placeholder
                      // _menuItem(
                      //   'Report',
                      //   isDestructive: true,
                      //   onTap: () {},
                      //   showDivider:
                      //       false, // No divider for the last item in this group
                      // ), // Placeholder
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _menuItem(
    String title, {
    required VoidCallback onTap,
    bool isDestructive = false,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            child: Text(
              title,
              style: TextStyle(
                color: isDestructive ? const Color(0xFFC00000) : ink,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            indent: 0,
            endIndent: 0,
            color: Colors.black12,
          ),
      ],
    );
  }

  void _showProductSheet() {
    final p = widget.product ?? const {};
    final name = (p['detail'] ?? '')?.toString() ?? '';
    final category = (p['category'] ?? '')?.toString() ?? '';
    final brand = (p['brand'] ?? 'AMT')
        .toString(); // Default to AMT as per example
    final sku = (p['sku'] ?? '')?.toString() ?? '';
    final description = (p['description'] ?? '')?.toString() ?? '';
    final harvestDate = (p['harvest_date'] ?? '15 JAN 2026').toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Product',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.cancel_outlined,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                            Future.delayed(
                              const Duration(milliseconds: 100),
                              () {
                                if (mounted) _showDetailsMenu();
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _kv('Category', category),
                    _kv('Brand', brand),
                    _kv('Name', name),
                    _kv('SKU', sku),
                    _kv('Harvest Date', harvestDate),
                    _kv(
                      'Specification/Ingredient',
                      'Specification/Ingredient',
                    ), // Placeholder
                    _kv('Description', description.isEmpty ? '-' : description),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showTrackingPage() {
    // Dummy data matching the example image for demo purposes
    // In real app, this would come from API or widget.product
    final exampleTracking = [
      {'title': 'Durian Plantation', 'date': '22 DEC 25'},
      {'title': 'Nursery, Johor', 'date': '22 DEC 25'},
      {'title': 'Manufacturing Factory', 'date': '23 DEC 25'},
      {'title': 'Distributor A', 'date': '24 DEC 25'},
      {'title': 'Malaysia Port', 'date': '27 DEC 25'},
      {'title': 'China Port', 'date': '10 JAN 26'},
      {'title': 'Warehouse A', 'date': '12 JAN 26'},
      {'title': 'Distributor B', 'date': '13 JAN 26'},
      {'title': 'Hypermarket', 'date': '15 JAN 26'},
    ];

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrackingPage(trackingData: exampleTracking),
      ),
    );
  }

  void _showCertsSheet() {
    // Create the static cert object
    final staticCert = {
      'cert': 'Geographical Indications of Malaysia',
      'body': 'Perbadanan Harta Intelek Malaysia (MyIPO)',
      'refno': 'D192',
      'expiry': '',
      'status': '',
      'logo': 'assets/images/myori.png',
      'images': ['assets/images/myori.png'],
      'description':
          'Pengeluar durian Malaysia digesa untuk mendaftarkan varieti durian mereka di dalam dan luar negara bagi melindungi hasil usaha serta kepakaran tempatan dengan lebih berkesan.\n\nSeruan itu dibuat oleh Perbadanan Harta Intelek Malaysia (MyIPO) dan seorang peguam harta inteleK.',
    };

    // Combine widget.certs with the static cert
    final list = [...(widget.certs ?? []), staticCert];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Certifications',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.cancel_outlined,
                          color: Colors.red,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Future.delayed(const Duration(milliseconds: 100), () {
                            if (mounted) _showDetailsMenu();
                          });
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      final cert = (item is Map && item['cert'] != null)
                          ? item['cert'].toString()
                          : '';
                      final body = (item is Map && item['body'] != null)
                          ? item['body'].toString()
                          : '';
                      final refno = (item is Map && item['refno'] != null)
                          ? item['refno'].toString()
                          : '';
                      final expiry = (item is Map && item['expiry'] != null)
                          ? item['expiry'].toString()
                          : '';
                      final status = (item is Map && item['status'] != null)
                          ? item['status'].toString()
                          : '';
                      final logo = (item is Map && item['logo'] != null)
                          ? item['logo'].toString()
                          : '';
                      final description =
                          (item is Map && item['description'] != null)
                          ? item['description'].toString()
                          : '';
                      final images = _extractCertImages(item);

                      return InkWell(
                        onTap: images.isNotEmpty
                            ? () => _showCertImagesSlider(images)
                            : null,
                        child: Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 4,
                          shadowColor: Colors.black26,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _certLogo(logo),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              cert.isNotEmpty
                                                  ? cert
                                                  : 'Certification',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          if (images.isNotEmpty) Row(),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      if (body.isNotEmpty) ...[
                                        Text(
                                          body,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        const Divider(height: 1),
                                        const SizedBox(height: 8),
                                      ],
                                      _kv('Ref No', refno),
                                      _kv('Expiry', expiry),
                                      _kv('Status', status),
                                      if (description.isNotEmpty) ...[
                                        Text(
                                          description,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black87,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _certLogo(String url) {
    // Check if it's a local asset
    final isAsset = url.startsWith('assets/');
    final isAbsolute = url.startsWith('http://') || url.startsWith('https://');

    Widget imageWidget;
    if (isAsset) {
      imageWidget = Image.asset(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.contain, // Changed to contain to show full logo
        errorBuilder: (context, error, stack) =>
            const Icon(Icons.verified, size: 40, color: Color(0xFFF59E0B)),
      );
    } else if (isAbsolute) {
      imageWidget = Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) =>
            const Icon(Icons.verified, size: 40, color: Color(0xFFF59E0B)),
      );
    } else {
      imageWidget = const Icon(
        Icons.verified,
        size: 40,
        color: Color(0xFFF59E0B),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 56,
        height: 56,
        color: Colors
            .white, // Changed to white background for better logo visibility
        alignment: Alignment.center,
        child: imageWidget,
      ),
    );
  }

  void _openPhoto(String url, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _FullImageView(url: url, tag: 'photo_$index'),
      ),
    );
  }

  List<dynamic> _extractCertImages(dynamic item) {
    if (item is! Map) return const [];
    final dynamic images =
        item['images'] ??
        item['photos'] ??
        item['gallery'] ??
        item['files'] ??
        item['imgs'];
    if (images == null) return const [];
    if (images is List) return images;
    if (images is String && images.isNotEmpty) return [images];
    return const [];
  }

  void _showCertImagesSlider(List<dynamic> images) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return _CertImagesViewer(images: images);
      },
    );
  }
}

class _FullImageView extends StatelessWidget {
  final String url;
  final String tag;

  const _FullImageView({required this.url, required this.tag});

  @override
  Widget build(BuildContext context) {
    final isAsset = url.startsWith('assets/');

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Center(
                child: Hero(
                  tag: tag,
                  child: InteractiveViewer(
                    child: isAsset
                        ? Image.asset(
                            url,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) => const Icon(
                              Icons.broken_image,
                              size: 80,
                              color: Colors.white70,
                            ),
                          )
                        : Image.network(
                            url,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value: progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                            (progress.expectedTotalBytes!)
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stack) => const Icon(
                              Icons.broken_image,
                              size: 80,
                              color: Colors.white70,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 12,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CertImagesViewer extends StatefulWidget {
  final List<dynamic> images;
  const _CertImagesViewer({required this.images});

  @override
  State<_CertImagesViewer> createState() => _CertImagesViewerState();
}

class _CertImagesViewerState extends State<_CertImagesViewer> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Local helper to safely resolve image URL from common keys
  String? _photoUrlFrom(dynamic item) {
    if (item == null) return null;
    if (item is String) return item;
    if (item is Map) {
      final url =
          item['url'] ??
          item['path'] ??
          item['image'] ??
          item['photo'] ??
          item['src'];
      return url?.toString();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.images;
    return SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (i) => setState(() => _index = i),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final url = _photoUrlFrom(items[i]);
                if (url == null || url.isEmpty) {
                  return Center(
                    child: Container(
                      color: Colors.black,
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 64,
                        color: Colors.white70,
                      ),
                    ),
                  );
                }
                final isAsset = url.startsWith('assets/');
                return InteractiveViewer(
                  child: isAsset
                      ? Image.asset(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.broken_image,
                            size: 80,
                            color: Colors.white70,
                          ),
                        )
                      : Image.network(
                          url,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: progress.expectedTotalBytes != null
                                    ? progress.cumulativeBytesLoaded /
                                          (progress.expectedTotalBytes!)
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.broken_image,
                            size: 80,
                            color: Colors.white70,
                          ),
                        ),
                );
              },
            ),
          ),
          Positioned(
            top: 40,
            right: 12,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(items.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 14 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? Colors.white : Colors.white54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
