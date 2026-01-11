import 'dart:io';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:collection';

class Carousel extends StatefulWidget {
  const Carousel({super.key});

  @override
  State<Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<Carousel> {
  final ValueNotifier<int> _pageNotifier = ValueNotifier<int>(0);
  final String _localFallback = '/mnt/data/Screenshot 2025-12-03 125454.png';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 10),

        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('Cyberliniobanners').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return SizedBox(
                height: 211,
                child: Center(
                  child: CircularProgressIndicator(color: Theme.of(context).primaryColor),
                ),
              );
            }

            if (snapshot.hasError) {
              debugPrint('Firestore stream error: ${snapshot.error}');
              return _emptyBanner('Error loading banners');
            }

            final docs = snapshot.data?.docs ?? [];

            // debug: print once per snapshot what docs are present
            debugPrint('Firestore returned ${docs.length} banner docs');
            for (final d in docs) {
              debugPrint('Banner doc: id=${d.id} data=${d.data()}');
            }

            final LinkedHashSet<String> urlSet = LinkedHashSet<String>();
            for (final d in docs) {
              final data = d.data() as Map<String, dynamic>? ?? {};
              final raw = (data['image'] ?? '').toString().trim();
              if (raw.isNotEmpty) urlSet.add(raw);
            }

            final images = urlSet.toList(growable: false);

            debugPrint('Computed banner image list (unique): ${images.length}');
            for (var i = 0; i < images.length; i++) debugPrint('  [$i] ${images[i]}');

            if (images.isEmpty) {
              debugPrint('No banner URLs found in Cyberliniobanners');
              final fallbackExists = File(_localFallback).existsSync();
              final fallbackList = fallbackExists ? [_localFallback] : <String>[];
              if (fallbackList.isEmpty) {
                return _emptyBanner('No banners found');
              } else {
                return _buildCarousel(fallbackList);
              }
            }

            return _buildCarousel(images);
          },
        ),

        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildCarousel(List<String> images) {


    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: images.length,
          itemBuilder: (context, index, realIndex) {
            final url = images[index];

            // local file path
            if (url.startsWith('/') || url.startsWith('file://')) {
              final path = url.startsWith('file://') ? url.replaceFirst('file://', '') : url;
              final file = File(path);
              if (file.existsSync()) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(file, fit: BoxFit.cover, width: double.infinity, height: 211),
                );
              } else {
                debugPrint('Local fallback file not found at $path');
                return _brokenImageBox();
              }
            }

            // network image
            return ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                width: double.infinity,
                height: 211,
                gaplessPlayback: true ,
                loadingBuilder: (ctx, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (ctx, error, stack) {
                  debugPrint('Image.network error for url: $url -> $error');
                  return _brokenImageBox();
                },
              ),
            );
          },
          options: CarouselOptions(
            height: 211,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 3),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            viewportFraction: 1,
            enableInfiniteScroll: true,
            onPageChanged: (index, reason) {
              _pageNotifier.value = index;            },
            ),
        ),

        const SizedBox(height: 10),

        ValueListenableBuilder<int>(
          valueListenable: _pageNotifier,
          builder: (context, activeIndex, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                    (i) {
                  final isActive = activeIndex == i;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: isActive ? 10 : 8,
                    height: isActive ? 10 : 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive ? Colors.blueAccent : Colors.grey,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _brokenImageBox() {
    return Container(
      height: 211,
      color: Colors.grey.shade200,
      child: const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey)),
    );
  }

  Widget _emptyBanner(String message) {
    return Container(
      height: 211,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [Color(0xFF8A2BE2), Color(0xFF6A0DAD)]),
      ),
      child: Center(child: Text(message, style: const TextStyle(color: Colors.white70))),
    );
  }
}
