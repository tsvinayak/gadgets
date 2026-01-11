import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gadgets/screens/productpage.dart';

import '../utill/carousel.dart';
import '../utill/recentlyviewed.dart';

class Home extends StatefulWidget {
  Future<void> addToRecentlyViewed(Map<String, dynamic> product) async {
    final user = FirebaseAuth.instance.currentUser;

    debugPrint("CURRENT USER: ${user?.uid}");

    if (user == null) {
      debugPrint("❌ USER IS NULL — NOT SAVING");
      return;
    }

    debugPrint("✅ SAVING RECENTLY VIEWED: ${product['name']}");

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('recentlyViewed')
        .doc(product['name']) // temp ID
        .set({
      'name': product['name'],
      'price': product['price'],
      'image': product['image'],
      'category': product['category'],
      'viewedAt': FieldValue.serverTimestamp(),
    });
  }


  const Home({super.key});


  @override
  State<Home> createState() => _HomeState();
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: SingleChildScrollView(
      child: Column(
        children: [
          // Other sections...
          // sectionHeader("Top Deals"),
          // buildProductList("Top Deals"),

          // Recently Viewed section
        ],
      ),
    ),
  );
}

class _HomeState extends State<Home> {
  String selectedCategory = "Technology"; // default highlighted

  List<String> bannerImages = [];
  int currentIndex = 0;

  // Stream<QuerySnapshot> getProducts(String category) {
  //   return FirebaseFirestore.instance
  //       .collection('Cyberlinioproducts')
  //       .where('category', isEqualTo: category)
  //       .snapshots();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child:
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12),


                TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: "Search products",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                ),

                Carousel(),
                SizedBox(height: 15),

                // 🔹 Categories (unchanged)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      categoryButton("Technology"),
                      categoryButton("Fashion"),
                      categoryButton("Sports"),
                      categoryButton("Supermarket"),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                sectionHeader("Hot sales"),
                buildProductList("Hot sales"),

                RecentlyViewedSection(category: ''),

                sectionHeader("Offers"),
                buildProductList1("Offers")
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget categoryButton(String title) {
    final bool isSelected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        height: 50,
        width: 125,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: isSelected ? Colors.black : Colors.transparent,
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }


  sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Icon(Icons.more_horiz),
        ],
      ),
    );
  }

  Widget buildProductList(String category) {
    return SizedBox(
      height: 250,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Cyberlinioproducts')
            .where('category', isEqualTo: selectedCategory)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data!.docs;
          return productListView(products);
        },
      ),
    );
  }

  Widget productListView(List<QueryDocumentSnapshot> products) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: products.length,
      itemBuilder: (context, index) {
        final data = products[index].data() as Map<String, dynamic>;

        return GestureDetector(
          onTap: () async {
            await addToRecentlyViewed(data); // 🔥 THIS WAS MISSING
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductPage(product: data),
              ),
            );
          },

          child: Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🖼 Image
                Container(
                  height: 120,
                  clipBehavior: Clip.hardEdge,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Image.network(
                    data['image'],
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                ),

                // 🏷 Name
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    data['name'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // 💰 Price
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    "\$${data['price']}",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    "Free shipping",
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> addToRecentlyViewed(Map<String, dynamic> data) async {}

}

Widget buildProductList1(String category) {
  return SizedBox(
      height: 250,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Cyberliniobanners')
        // Optional filter if your Firestore has a `category` field

            .where('category', isEqualTo: category)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No products found"),
            );
          }

          final products = snapshot.data!.docs;

          // Scrollable horizontal list
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 5),
            itemBuilder: (context, index) {
              final product = products[index];
              final imageUrl = product['image'] ?? '';
              final name = product['name'] ?? 'Unknown Product';
              final price = product['price'] ?? '0';
              final bgColor = index.isEven
                  ? const Color(0xFFFFF0F0) // soft pink
                  : const Color(0xFFFFF9E6); // soft cream

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.42,
                  height: 230,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.favorite_border,
                            color: Colors.orange,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 🖼️ Product Image
                      Container(
                        height: 90,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: imageUrl.isNotEmpty
                              ? DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.contain,
                          )
                              : null,
                        ),
                        child: imageUrl.isEmpty
                            ? const Icon(Icons.image_not_supported,
                            color: Colors.grey)
                            : null,
                      ),

                       SizedBox(height: 12),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                       SizedBox(height: 6),
                      Text(
                        "\$ $price",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
  );
}