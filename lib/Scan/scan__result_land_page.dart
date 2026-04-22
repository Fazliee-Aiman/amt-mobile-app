// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'scan_result_page.dart';
// import 'package:AMT_app/Homepage/homepage.dart';

// class ScanResultLandPage extends StatefulWidget {
//   final bool success;
//   final Map<String, dynamic>? product;
//   final Map<String, dynamic>? company;
//   final List<dynamic>? certs;
//   final List<dynamic>? photos;
//   final String? tagLabel;
//   final String? tagUid;

//   const ScanResultLandPage({
//     super.key,
//     required this.success,
//     this.product,
//     this.company,
//     this.certs,
//     this.photos,
//     this.tagLabel,
//     this.tagUid,
//   });

//   static const Color brandColor = Color(0xFF395598);

//   @override
//   State<ScanResultLandPage> createState() => _ScanResultLandPageState();
// }

// class _ScanResultLandPageState extends State<ScanResultLandPage>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//   late final Animation<double> _scale;
//   late final Key _gifKey;

//   @override
//   void initState() {
//     super.initState();
//     _gifKey = UniqueKey();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 500),
//     )..forward();
//     _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
//     Timer(const Duration(seconds: 2), () {
//       if (!mounted) return;
//       if (widget.success) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(
//             builder: (_) => ScanResultPage(
//               product: widget.product,
//               company: widget.company,
//               certs: widget.certs,
//               photos: widget.photos,
//               tagLabel: widget.tagLabel,
//               tagUid: widget.tagUid,
//             ),
//           ),
//         );
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final text = widget.success
//         ? " Authentic's Product"
//         : "Unreadable/invalid tag";
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Authentic'),
//         backgroundColor: ScanResultLandPage.brandColor,
//       ),
//       body: Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ScaleTransition(
//               scale: _scale,
//               child: widget.success
//                   ? _gifOrIcon()
//                   : const Icon(
//                       Icons.cancel,
//                       color: Colors.redAccent,
//                       size: 120,
//                     ),
//             ),
//             const SizedBox(height: 16),
//             Text(
//               text,
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
//             ),
//             if (!widget.success) ...[
//               const SizedBox(height: 12),
//               SizedBox(
//                 width: 200,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: ScanResultLandPage.brandColor,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                   onPressed: () {
//                     Navigator.of(context).pushReplacement(
//                       MaterialPageRoute(
//                         builder: (_) => const Homepage(initialIndex: 1),
//                       ),
//                     );
//                   },
//                   child: const Text('Back to scan'),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _gifOrIcon() {
//     return Image.asset(
//       key: _gifKey,
//       'assets/gif/correct.gif',
//       height: 180,
//       errorBuilder: (_, __, ___) =>
//           const Icon(Icons.check_circle, color: Colors.green, size: 120),
//     );
//   }
// }
