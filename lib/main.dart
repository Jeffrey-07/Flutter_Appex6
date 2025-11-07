import 'package:flutter/material.dart';
import 'package:flutter_application_6/databasehelper.dart';
import 'package:sqflite/sqflite.dart';
import 'product.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _showAllProducts();
  }

  Future<void> _showAllProducts() async {
    final products = await DatabaseHelper.instance.readAllProducts();
    setState(() {
      _products = products;
    });
  }

  double getTotalStockValue() {
    return _products.fold(
      0,
      (sum, product) => sum + (product.quantity * product.price),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Product Inventory Tracker",
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.yellow,
        appBarTheme: const AppBarTheme(
          color: Color(0xFF2C3E50),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFF2F2F2),
          labelStyle: TextStyle(color: Color(0xFF2C3E50)),
          border: OutlineInputBorder(),
        ),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Product Inventory Tracker"),
          centerTitle: true,
        ),
        body: Container(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Product Name
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    labelText: "Enter product name",
                    prefixIcon: Icon(Icons.shopping_bag_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the product name";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Product Quantity
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Enter product quantity",
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the product quantity";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Product Price
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Enter product price",
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter the product price";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Add Button
                Builder(
                  builder: (context) {
                    return ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[300],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          String name = _nameController.text;
                          int quantity = int.parse(_quantityController.text);
                          double price =
                              double.parse(_priceController.text);

                          Product product = Product(
                            name: name,
                            quantity: quantity,
                            price: price,
                          );

                          await DatabaseHelper.instance.insertProduct(product);
                          await _showAllProducts();

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("✅ Product saved successfully!"),
                              backgroundColor: Color(0xFF27AE60),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );

                          _nameController.clear();
                          _quantityController.clear();
                          _priceController.clear();
                        }
                      },
                      icon: const Icon(Icons.add_box_outlined),
                      label: const Text("Add Product"),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Product List
                Expanded(
                  child: _products.isEmpty
                      ? const Center(
                          child: Text(
                            "No products found",
                            style: TextStyle(
                                fontSize: 16, color: Colors.black54),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final product = _products[index];
                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.symmetric(
                                  vertical: 6, horizontal: 4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: product.quantity < 5
                                      ? Colors.redAccent
                                      : Colors.blueAccent,
                                  child: Text(
                                    product.name[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        "Qty: ${product.quantity}, Price: ₹${product.price.toStringAsFixed(2)}"),
                                    if (product.quantity < 5)
                                      const Text(
                                        "⚠ Low Stock!",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),

                // Total Stock Value
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    "💰 Total Stock Value: ₹${getTotalStockValue().toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF2C3E50)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
