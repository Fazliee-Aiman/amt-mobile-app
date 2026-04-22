import 'package:flutter/material.dart';

class TrackingPage extends StatelessWidget {
  final List<Map<String, dynamic>> trackingData;

  const TrackingPage({super.key, this.trackingData = const []});

  static const Color brandYellow = Color(0xFFFFC107);
  static const Color ink = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    // If no data, show empty state
    if (trackingData.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: ink),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            'TRACKING HISTORY',
            style: TextStyle(color: ink, fontWeight: FontWeight.bold),
          ),
          backgroundColor: brandYellow,
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: brandYellow.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.route, color: ink, size: 44),
              ),
              const SizedBox(height: 16),
              Text(
                'No trackings yet.',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Sort by date if needed, or assume sorted.
    // The example image shows chronological order (oldest at top).
    // Last item is the "current" status (Green dot).

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'TRACKING HISTORY',
          style: TextStyle(color: ink, fontWeight: FontWeight.bold),
        ),
        backgroundColor: brandYellow,
        centerTitle: true,
      ),
      body: Container(
        color: const Color(0xFFFFF8E1),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          itemCount: trackingData.length,
          itemBuilder: (context, index) {
            final item = trackingData[index];
            final isLast = index == trackingData.length - 1;

            // In the example, the last item (bottom) is Green. Others are Grey.
            final isCurrent = isLast;

            final title = item['title'] ?? item['status'] ?? '';
            final date = item['date'] ?? '';

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 40,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        if (!isLast)
                          Positioned(
                            top: 18,
                            bottom: -16,
                            child: Container(
                              width: 2,
                              color: const Color(0xFFFDE68A),
                            ),
                          ),
                        Container(
                          margin: const EdgeInsets.only(top: 18),
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFD1D5DB),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCurrent
                                  ? Colors.white
                                  : const Color(0xFFFFF8E1),
                              width: 2,
                            ),
                            boxShadow: [
                              if (isCurrent)
                                const BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCurrent
                                ? const Color(0xFFFDE68A)
                                : const Color(0xFFE5E7EB),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isCurrent
                                      ? FontWeight.w900
                                      : FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ),
                            if (date.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF8E1),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(0xFFFDE68A),
                                  ),
                                ),
                                child: Text(
                                  date,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
