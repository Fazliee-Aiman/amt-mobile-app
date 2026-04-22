import 'package:flutter/material.dart';
import 'package:AMT_app/Components/app_header.dart';
import 'package:AMT_app/Scan/scan_page.dart';

class InfoPage extends StatefulWidget {
  const InfoPage({super.key});

  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  final PageController _testimonials = PageController();
  int _index = 0;

  @override
  void dispose() {
    _testimonials.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brand = const Color(0xFFE60012);
    return Scaffold(
      appBar: const AppHeader(title: 'Explore 3M Pro Shop'),
      backgroundColor: Colors.white,
      extendBody: true,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _hero(brand),
            _products(brand),
            _warranty(brand),
            _appointment(brand),
            _testimonialsSection(brand),
            _about(brand),
          ],
        ),
      ),
    );
  }

  Widget _hero(Color brand) {
    return Container(
      height: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/myori.png'),
          fit: BoxFit.contain,
          alignment: Alignment.centerRight,
        ),
        gradient: LinearGradient(
          colors: [Colors.black, Colors.black.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '3M Pro Shop in Malaysia',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Expert Car Protection & Window Tinting',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _products(Color brand) {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Explore Our Premium AMT Tag Solutions',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Discover vehicle protection with 3M products: paint protection films and advanced window films.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _infoCard(
                  '3M Paint Protection Film (PPF)',
                  'Shields paint from chips, scratches, and stains while preserving finish.',
                  brand,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _infoCard(
                  'AMT Tag Window Films',
                  'Superior heat, glare, and UV protection up to 99.9%.',
                  brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Explore',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Learn More',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _warranty(Color brand) {
    return Container(
      color: brand,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Why Choose 3M Pro Shop',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Certified 3M Authorised Dealer Installer. Genuine products with nationwide warranty.',
            style: TextStyle(color: Colors.white),
          ),
          SizedBox(height: 16),
          Text(
            'Peace of Mind with the 3M Warranty.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Your investment is secure with comprehensive warranty honoured globally.',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _appointment(Color brand) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Book Your Appointment Today',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Schedule an appointment or request a personalised quote.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: brand,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Schedule Appointment'),
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: brand),
                  foregroundColor: brand,
                ),
                child: const Text('WhatsApp Us'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _testimonialsSection(Color brand) {
    final items = [
      'Excellent workmanship and care for EV owners.',
      'High-end result with great heat rejection.',
      'Helpful staff and professional installation.',
    ];
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Text(
            '#1 Rated Shop in Malaysia',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: PageView.builder(
              controller: _testimonials,
              onPageChanged: (i) => setState(() => _index = i),
              itemCount: items.length,
              itemBuilder: (context, i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Text(items[i]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              items.length,
              (i) => Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _index == i ? Colors.white : Colors.white24,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _about(Color brand) {
    return Container(
      color: brand,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Beyond the Surface: Our Story & Why We\'re Different',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Certified professionals dedicated to 3M-approved excellence from window tinting to PPF installation.',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String title, String body, Color brand) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
