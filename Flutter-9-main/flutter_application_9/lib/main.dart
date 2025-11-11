import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProductUpdateApp());
}

class ProductUpdateApp extends StatelessWidget {
  const ProductUpdateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Product Update using Firestore',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ProductUpdateScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProductUpdateScreen extends StatefulWidget {
  const ProductUpdateScreen({super.key});

  @override
  State<ProductUpdateScreen> createState() => _ProductUpdateScreenState();
}

class _ProductUpdateScreenState extends State<ProductUpdateScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  DocumentSnapshot? currentProduct;
  bool productNotFound = false;
  bool isLoading = false;

  // 🔍 Search for product by name
  Future<void> searchProduct() async {
    final query = searchController.text.trim();

    if (query.isEmpty) return;

    setState(() {
      isLoading = true;
      productNotFound = false;
      currentProduct = null;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('name', isEqualTo: query)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          currentProduct = snapshot.docs.first;
          final data = currentProduct!.data() as Map<String, dynamic>;
          quantityController.text = data['quantity'].toString();
          priceController.text = data['price'].toString();
        });
      } else {
        setState(() {
          productNotFound = true;
        });
      }
    } catch (e) {
      setState(() {
        productNotFound = true;
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  // ✏️ Update Firestore document
  Future<void> updateProduct() async {
    if (currentProduct == null) return;

    final newQuantity = int.tryParse(quantityController.text.trim()) ?? 0;
    final newPrice = double.tryParse(priceController.text.trim()) ?? 0.0;

    try {
      await FirebaseFirestore.instance
          .collection('products')
          .doc(currentProduct!.id)
          .update({
        'quantity': newQuantity,
        'price': newPrice,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product updated successfully!')),
      );

      // Refresh displayed data
      setState(() {
        (currentProduct!.data() as Map<String, dynamic>)['quantity'] =
            newQuantity;
        (currentProduct!.data() as Map<String, dynamic>)['price'] = newPrice;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating product: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Update using Firestore')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Product Name Search
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                labelText: 'Enter Product Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: searchProduct,
                  child: const Text('Search'),
                ),
                ElevatedButton(
                  onPressed: updateProduct,
                  child: const Text('Update'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Loading indicator
            if (isLoading) const CircularProgressIndicator(),

            // Product not found message
            if (productNotFound && !isLoading)
              const Text(
                "Product not found",
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),

            // Product details
            if (currentProduct != null)
              Card(
                elevation: 4,
                margin: const EdgeInsets.all(8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Name: ${(currentProduct!.data() as Map<String, dynamic>)['name']}",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                        ),
                      ),
                      TextField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Price (₹)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (int.tryParse(quantityController.text) != null &&
                          int.parse(quantityController.text) < 5)
                        const Text(
                          "Low Stock!",
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
