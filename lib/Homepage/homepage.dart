import 'package:AMT_app/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:AMT_app/Scan/scan_page.dart';
import 'package:AMT_app/state/app_state.dart';
import 'package:AMT_app/Components/bottom_nav.dart';
import 'package:AMT_app/Homepage/detailpage.dart';

class Homepage extends StatefulWidget {
  final int initialIndex;
  const Homepage({super.key, this.initialIndex = 0});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _selectedIndex = 0;
  StreamSubscription<NFCTag>? _nfcSub;
  double _titleOpacity = 0.0;
  static const Color brandYellow = Color(0xFFFFC107);
  static const Color brandYellowDeep = Color(0xFFF59E0B);
  static const Color ink = Color(0xFF111827);

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    // Listen to NFC tag events (Android only for tagStream)
    _nfcSub = FlutterNfcKit.tagStream.listen((tag) {
      if (!mounted) return;
      // If not on Scan tab, show guidance popup
      if (_selectedIndex != 1) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please press scan to verify on scan page'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _nfcSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final isDealer = app.role == UserRole.dealer;
    final dealerName = app.dealerName;
    Widget body;
    if (_selectedIndex == 0) {
      body = NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          final offset = notification.metrics.pixels;
          final show = offset > 40;
          final newOpacity = show ? 1.0 : 0.0;
          if (newOpacity != _titleOpacity) {
            setState(() => _titleOpacity = newOpacity);
          }
          return false;
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: brandYellow,
              pinned: true,
              expandedHeight: 180,
              centerTitle: true,
              title: AnimatedOpacity(
                opacity: _titleOpacity,
                duration: const Duration(milliseconds: 200),
                child: const Text(
                  'HOME',
                  style: TextStyle(color: ink, fontWeight: FontWeight.bold),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFFD54F), Color(0xFFF59E0B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Welcome to AMT Tag',
                        style: TextStyle(
                          color: ink,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Peneraju Pemasaran Agromakanan',
                        style: TextStyle(color: const Color(0xFF374151)),
                      ),
                      if (isDealer && dealerName != null) ...[
                        SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Dealer logged in: $dealerName',
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: brandYellowDeep,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.info_outline,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'About AMT',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Visi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Peneraju Utama Perkhidmatan Pemasaran Agromakanan Negara',
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Misi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'The Federal Agricultural Marketing Authority (AMT) is a statutory body under the Ministry of Agriculture and Food Industries.',
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Responsibility: To improve the marketing of agro food products such as vegetables, fruits and agro-based industry products.',
                            style: TextStyle(
                              color: Color(0xFF4B5563),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const DetailPage(),
                                ),
                              );
                            },
                            child: Row(
                              children: const [
                                Text(
                                  'Visit www.AMT.gov.my',
                                  style: TextStyle(
                                    color: Color(0xFFB45309),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.open_in_new,
                                  size: 16,
                                  color: Color(0xFFB45309),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'AMT News',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _newsCard(
                      imageUrl:
                          'https://images.unsplash.com/photo-1488459716781-31db52582fe9?w=1200&q=80&auto=format&fit=crop',
                      title: 'Program Jualan Terus Dari Ladang',
                      body:
                          'Dapatkan produk segar terus dari ladang dengan harga yang berpatutan di lokasi terpilih seluruh negara.',
                    ),
                    _newsCard(
                      imageUrl:
                          'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=1200&q=80&auto=format&fit=crop',
                      title: 'Agrobazaar Online: Segar & Mudah',
                      body:
                          'Nikmati kemudahan membeli barangan keperluan harian secara dalam talian melalui portal Agrobazaar.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    } else if (_selectedIndex == 1) {
      body = const ScanPage();
    } else {
      body = const ProfilePage();
    }

    return Scaffold(
      appBar: _selectedIndex == 1
          ? AppBar(
              backgroundColor: brandYellow,
              foregroundColor: ink,
              centerTitle: true,
              title: const Text(
                'SCAN & CHECK',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : _selectedIndex == 2
          ? AppBar(
              backgroundColor: brandYellow,
              foregroundColor: ink,
              centerTitle: true,
              title: const Text(
                'PROFILE',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: body,
      bottomNavigationBar: BrandBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _newsCard({
    required String imageUrl,
    required String title,
    required String body,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Image.network(
                  imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(body),
        ],
      ),
    );
  }
}
