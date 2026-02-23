---
# 🛒 TUGAS PERTEMUAN 4 - PART 5  
## MINI SHOPPING CART APP  
### Mata Kuliah: Pemrograman Aplikasi Bergerak
---

### 👤 **Nama:** Muhammad Ilyasa' Izzuddin  
### 🎓 **Kelas:** A 2024 - Sistem Informasi  
### 🆔 **NIM:** 2409116033  

---

## 📱 Deskripsi Aplikasi

Mini Shopping Cart App adalah aplikasi **Mini E-Commerce sederhana berbasis Flutter** menggunakan **State Management Provider (ChangeNotifier)**.

Aplikasi ini memungkinkan pengguna untuk:

- Melihat daftar produk
- Mencari produk
- Filter kategori
- Melihat detail produk
- Menambahkan produk ke keranjang
- Mengatur jumlah item
- Menghapus item
- Menggunakan kupon diskon
- Checkout

---

---

## 🧠 Konsep yang Digunakan

### 1. Flutter
Flutter digunakan untuk membuat aplikasi mobile menggunakan bahasa pemrograman **Dart**.

---

### 2. Provider (State Management)

Aplikasi menggunakan **Provider + ChangeNotifier** untuk mengatur data keranjang belanja.

CartModel menggunakan:

```
notifyListeners();
```

Agar tampilan aplikasi otomatis diperbarui ketika data berubah.

Contoh penggunaan Provider:

```
context.read<CartModel>().addItem(product);
```

Menampilkan data cart:

```
Consumer<CartModel>
```
---

### 3. Struktur Data Cart

Keranjang belanja menggunakan struktur data:

```
Map<String, CartItem>
```

Keuntungan:

- Pencarian data cepat
- Mudah update quantity
- Efisien

---

# 📂 Struktur Project

```bash
lib/
 ├── models/
 │    ├── product.dart
 │    ├── cart_item.dart
 │    └── cart_model.dart
 │
 ├── pages/
 │    ├── product_list_page.dart
 │    └── cart_page.dart
 │    └── product_list_page.dart
 └── main.dart
```

---

# 💻 SOURCE CODE

---

## 🧱 1️⃣ Product Model

📁 `lib/models/product.dart`

```dart
// lib/models/product.dart
class Product {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final String category;
  final String description;
  
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.description,
  });
}

```

> ✨ File ini berisi **model data produk**.

Class Product digunakan untuk menyimpan data produk seperti:

- id produk
- nama produk
- harga produk
- gambar produk
- kategori produk
- deskripsi produk

---

## 🛒 2️⃣ Cart Item Model
---
> ✨ Berisi model item keranjang yang menyimpan produk dan jumlah produk.
---

📁 `lib/models/cart_item.dart`

```dart
// lib/models/cart_item.dart
import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  
  CartItem({
    required this.product,
    this.quantity = 1,
  });
  
  // Calculated property
  double get totalPrice => product.price * quantity;
}
```
---

## 🧠 3️⃣ Cart Model (State Management)
---
> 💡 Mengatur data keranjang belanja seperti tambah produk, hapus produk, ubah jumlah, dan menghitung total harga.
---

📁 `lib/models/cart_model.dart`

```dart
// lib/models/cart_model.dart
import 'package:flutter/foundation.dart';
import 'product.dart';
import 'cart_item.dart';

class CartModel extends ChangeNotifier {
  // Private state - Map for O(1) lookup
  final Map<String, CartItem> _items = {};
  
  // Discount state
  String? _appliedCoupon;
  double _discountPercent = 0.0;
  
  // Getters
  Map<String, CartItem> get items => _items;
  
  List<CartItem> get itemsList => _items.values.toList();
  
  int get itemCount => _items.length;
  
  int get totalQuantity {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }
  
  double get subtotal {
    return _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
  
  double get discountAmount {
    return subtotal * (_discountPercent / 100);
  }
  
  double get totalPrice {
    return subtotal - discountAmount;
  }
  
  String? get appliedCoupon => _appliedCoupon;
  double get discountPercent => _discountPercent;
  
  bool get isEmpty => _items.isEmpty;
  
  // Available coupons
  static const Map<String, double> availableCoupons = {
    'DISCOUNT10': 10.0,
    'DISCOUNT20': 20.0,
    'PROMO15': 15.0,
    'WELCOME': 5.0,
  };
  
  // Methods
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      // Product already in cart, increase quantity
      _items[product.id]!.quantity++;
    } else {
      // New product, add to cart
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners(); // ← Notify UI!
  }
  
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }
  
  void increaseQuantity(String productId) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
      notifyListeners();
    }
  }
  
  void decreaseQuantity(String productId) {
    if (!_items.containsKey(productId)) return;
    
    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity--;
    } else {
      // If quantity becomes 0, remove item
      _items.remove(productId);
    }
    notifyListeners();
  }
  
  bool applyCoupon(String couponCode) {
    final upperCode = couponCode.toUpperCase();
    if (availableCoupons.containsKey(upperCode)) {
      _appliedCoupon = upperCode;
      _discountPercent = availableCoupons[upperCode]!;
      notifyListeners();
      return true;
    }
    return false;
  }
  
  void removeCoupon() {
    _appliedCoupon = null;
    _discountPercent = 0.0;
    notifyListeners();
  }
  
  void clear() {
    _items.clear();
    _appliedCoupon = null;
    _discountPercent = 0.0;
    notifyListeners();
  }
}

```
---

## 🚀 4️⃣ Main (Provider Setup)
---
> ✨ File utama aplikasi yang digunakan untuk menjalankan aplikasi dan mengatur Provider.
---

📁 `main.dart`

```dart
// main.dart
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'models/cart_model.dart';
import 'pages/product_list_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping Cart',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const ProductListPage(),
    );
  }
}
```


---

## 🛍️ 5️⃣ Product List Page
---
> ✨ Halaman utama yang menampilkan daftar produk, fitur pencarian, dan filter kategori.
---

📁 `lib/pages/product_list_page.dart`

Menampilkan daftar produk menggunakan `GridView` dan tombol **Add to Cart**.

```dart
// lib/pages/product_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/cart_model.dart';
import 'cart_page.dart';
import 'product_detail_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  String _searchQuery = '';
  String? _selectedCategory;

  // Dummy products with descriptions
  final List<Product> _products = [
    Product(
      id: '1',
      name: 'Laptop Gaming',
      price: 15000000,
      imageUrl: 'https://picsum.photos/seed/laptop/400',
      category: 'Electronics',
      description: 'High-performance gaming laptop with RGB keyboard, 144Hz display, and powerful graphics card for ultimate gaming experience.',
    ),
    Product(
      id: '2',
      name: 'Smartphone Pro', 
      price: 8000000,
      imageUrl: 'https://picsum.photos/seed/phone/300',
      category: 'Electronics',
      description: 'Latest flagship smartphone with AMOLED display, professional camera system, and all-day battery life.',
    ),
    Product(
      id: '3',
      name: 'Wireless Headphones',
      price: 1500000,
      imageUrl: 'https://picsum.photos/seed/headphone/300',
      category: 'Audio',
      description: 'Premium noise-cancelling wireless headphones with 30-hour battery life and premium sound quality.',
    ),
    Product(
      id: '4',
      name: 'Smart Watch',
      price: 3000000,
      imageUrl: 'https://picsum.photos/seed/watch/300',
      category: 'Wearables',
      description: 'Fitness tracker with heart rate monitor, GPS, and water resistance. Perfect for active lifestyle.',
    ),
    Product(
      id: '5',
      name: 'Camera DSLR',
      price: 12000000,
      imageUrl: 'https://picsum.photos/seed/camera/300',
      category: 'Photography',
      description: 'Professional DSLR camera with 24MP sensor, 4K video recording, and versatile lens compatibility.',
    ),
    Product(
      id: '6',
      name: 'Tablet Pro',
      price: 7000000,
      imageUrl: 'https://picsum.photos/seed/tablet/300',
      category: 'Electronics',
      description: 'Powerful tablet with large display, perfect for creative work, entertainment, and productivity.',
    ),
  ];

  List<String> get _categories {
    return ['All', ..._products.map((p) => p.category).toSet().toList()];
  }

  List<Product> get _filteredProducts {
    return _products.where((product) {
      final matchesSearch = _searchQuery.isEmpty || 
          product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == null || 
          _selectedCategory == 'All' || 
          product.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          // Cart badge
          Consumer<CartModel>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartPage(),
                        ),
                      );
                    },
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          // Category filter chips
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = (_selectedCategory == null && category == 'All') ||
                    _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category == 'All' ? null : category;
                      });
                    },
                    selectedColor: Colors.blue[100],
                    checkmarkColor: Colors.blue,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Product grid
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailPage(product: product),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Image.network(
                                  product.imageUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image, size: 50),
                                    );
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rp ${product.price.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          // Add to cart using Provider!
                                          context.read<CartModel>().addItem(product);
                                          
                                          // Show feedback
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('${product.name} ditambahkan ke cart!'),
                                              duration: const Duration(seconds: 1),
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.add_shopping_cart, size: 16),
                                        label: const Text('Add', style: TextStyle(fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

```
---

## 🧾 6️⃣ Cart Page
---
> ✨ Halaman keranjang yang menampilkan produk yang dipilih serta total harga dan checkout.
---

📁 `lib/pages/cart_page.dart`

```dart
// lib/pages/cart_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/cart_model.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _couponController = TextEditingController();
  bool _isOrderExpanded = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon(BuildContext context) {
    final couponCode = _couponController.text.trim();
    if (couponCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a coupon code')),
      );
      return;
    }

    final cart = context.read<CartModel>();
    if (cart.applyCoupon(couponCode)) {
      _couponController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon applied! You get ${cart.discountPercent}% discount'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid coupon code'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        actions: [
          // Clear cart button
          Consumer<CartModel>(
            builder: (context, cart, child) {
              return cart.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        // Show confirmation dialog
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Clear Cart?'),
                            content: const Text('Remove all items from cart?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.read<CartModel>().clear();
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Clear'),
                              ),
                            ],
                          ),
                        );
                      },
                    );
            },
          ),
        ],
      ),
      body: Consumer<CartModel>(
        builder: (context, cart, child) {
          if (cart.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cart.itemsList.length,
                  itemBuilder: (context, index) {
                    final cartItem = cart.itemsList[index];
                    final product = cartItem.product;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            // Product image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                product.imageUrl,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.image),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Product info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rp ${product.price.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Quantity controls
                                  Row(
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          cart.decreaseQuantity(product.id);
                                        },
                                        icon: const Icon(Icons.remove_circle_outline),
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          '${cartItem.quantity}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          cart.increaseQuantity(product.id);
                                        },
                                        icon: const Icon(Icons.add_circle_outline),
                                        constraints: const BoxConstraints(),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Remove button & subtotal
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    cart.removeItem(product.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${product.name} removed'),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                ),
                                Text(
                                  'Rp ${cartItem.totalPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Bottom section with coupon and total
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Coupon input
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponController,
                              decoration: InputDecoration(
                                hintText: 'Enter coupon code',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _applyCoupon(context),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                      // Show applied coupon
                      if (cart.appliedCoupon != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, 
                                color: Colors.green[700], 
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${cart.appliedCoupon} - ${cart.discountPercent}% OFF',
                                style: TextStyle(
                                  color: Colors.green[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => cart.removeCoupon(),
                                child: Icon(
                                  Icons.close, 
                                  color: Colors.green[700], 
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      // Order summary toggle
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isOrderExpanded = !_isOrderExpanded;
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Order Summary',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Icon(
                              _isOrderExpanded 
                                  ? Icons.expand_less 
                                  : Icons.expand_more,
                            ),
                          ],
                        ),
                      ),
                      // Order details
                      if (_isOrderExpanded) ...[
                        const SizedBox(height: 12),
                        _buildSummaryRow('Subtotal', cart.subtotal),
                        if (cart.discountPercent > 0)
                          _buildSummaryRow(
                            'Discount (${cart.discountPercent}%)', 
                            -cart.discountAmount,
                            isDiscount: true,
                          ),
                        _buildSummaryRow(
                          'Shipping', 
                          0.0, 
                          isFree: true,
                        ),
                        const Divider(),
                        _buildSummaryRow(
                          'Total', 
                          cart.totalPrice, 
                          isTotal: true,
                        ),
                      ] else ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal'),
                            Text('Rp ${cart.subtotal.toStringAsFixed(0)}'),
                          ],
                        ),
                        if (cart.discountPercent > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Discount (${cart.discountPercent}%)',
                                style: const TextStyle(color: Colors.green),
                              ),
                              Text(
                                '-Rp ${cart.discountAmount.toStringAsFixed(0)}',
                                style: const TextStyle(color: Colors.green),
                              ),
                            ],
                          ),
                        ],
                      ],
                      const SizedBox(height: 16),
                      // Checkout button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Total',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Rp ${cart.totalPrice.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () {
                              // Checkout action
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Checkout'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Items: ${cart.totalQuantity}',
                                      ),
                                      Text(
                                        'Subtotal: Rp ${cart.subtotal.toStringAsFixed(0)}',
                                      ),
                                      if (cart.discountPercent > 0) ...[
                                        Text(
                                          'Discount: -Rp ${cart.discountAmount.toStringAsFixed(0)}',
                                          style: const TextStyle(color: Colors.green),
                                        ),
                                      ],
                                      const Divider(),
                                      Text(
                                        'Total: Rp ${cart.totalPrice.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Cancel'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        cart.clear();
                                        Navigator.pop(ctx);
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Order placed successfully!'),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                                      child: const Text('Confirm'),
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 16,
                              ),
                            ),
                            child: const Text(
                              'Checkout',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {
    bool isDiscount = false,
    bool isFree = false,
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isDiscount ? Colors.green : (isFree ? Colors.green : null),
            ),
          ),
          Text(
            isFree 
                ? 'FREE' 
                : '${isDiscount ? '-' : ''}Rp ${amount.abs().toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 18 : 14,
              color: isDiscount 
                  ? Colors.green 
                  : (isFree ? Colors.green : (isTotal ? Colors.blue : null)),
            ),
          ),
        ],
      ),
    );
  }
}

```
---

## 🧾 6️⃣ Product List Page

---
Halaman utama yang menampilkan daftar produk, fitur pencarian, dan filter kategori.
---

📁 `lib/pages/product_list_page.dart`

```dart
// lib/pages/product_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../models/cart_model.dart';
import 'cart_page.dart';
import 'product_detail_page.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  String _searchQuery = '';
  String? _selectedCategory;

  // Dummy products with descriptions
  final List<Product> _products = [
    Product(
      id: '1',
      name: 'Laptop Gaming',
      price: 15000000,
      imageUrl: 'https://picsum.photos/seed/laptop/400',
      category: 'Electronics',
      description: 'High-performance gaming laptop with RGB keyboard, 144Hz display, and powerful graphics card for ultimate gaming experience.',
    ),
    Product(
      id: '2',
      name: 'Smartphone Pro', 
      price: 8000000,
      imageUrl: 'https://picsum.photos/seed/phone/300',
      category: 'Electronics',
      description: 'Latest flagship smartphone with AMOLED display, professional camera system, and all-day battery life.',
    ),
    Product(
      id: '3',
      name: 'Wireless Headphones',
      price: 1500000,
      imageUrl: 'https://picsum.photos/seed/headphone/300',
      category: 'Audio',
      description: 'Premium noise-cancelling wireless headphones with 30-hour battery life and premium sound quality.',
    ),
    Product(
      id: '4',
      name: 'Smart Watch',
      price: 3000000,
      imageUrl: 'https://picsum.photos/seed/watch/300',
      category: 'Wearables',
      description: 'Fitness tracker with heart rate monitor, GPS, and water resistance. Perfect for active lifestyle.',
    ),
    Product(
      id: '5',
      name: 'Camera DSLR',
      price: 12000000,
      imageUrl: 'https://picsum.photos/seed/camera/300',
      category: 'Photography',
      description: 'Professional DSLR camera with 24MP sensor, 4K video recording, and versatile lens compatibility.',
    ),
    Product(
      id: '6',
      name: 'Tablet Pro',
      price: 7000000,
      imageUrl: 'https://picsum.photos/seed/tablet/300',
      category: 'Electronics',
      description: 'Powerful tablet with large display, perfect for creative work, entertainment, and productivity.',
    ),
  ];

  List<String> get _categories {
    return ['All', ..._products.map((p) => p.category).toSet().toList()];
  }

  List<Product> get _filteredProducts {
    return _products.where((product) {
      final matchesSearch = _searchQuery.isEmpty || 
          product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == null || 
          _selectedCategory == 'All' || 
          product.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          // Cart badge
          Consumer<CartModel>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartPage(),
                        ),
                      );
                    },
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          // Category filter chips
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = (_selectedCategory == null && category == 'All') ||
                    _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category == 'All' ? null : category;
                      });
                    },
                    selectedColor: Colors.blue[100],
                    checkmarkColor: Colors.blue,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Product grid
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetailPage(product: product),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Image.network(
                                  product.imageUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image, size: 50),
                                    );
                                  },
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Rp ${product.price.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          // Add to cart using Provider!
                                          context.read<CartModel>().addItem(product);
                                          
                                          // Show feedback
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('${product.name} ditambahkan ke cart!'),
                                              duration: const Duration(seconds: 1),
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.add_shopping_cart, size: 16),
                                        label: const Text('Add', style: TextStyle(fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(vertical: 8),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

```
---

# 📸 Tampilan Aplikasi

<div align="center">

| 🛍️ UI RESULT |
|------------------|
|<img width="960" height="540" alt="{DF38901E-4F13-4C92-812D-82804A294C8A}" src="https://github.com/user-attachments/assets/f2e2ee9e-1d29-4a88-af46-87b460f668bc" />|

---
| ➕ UI Fitur Tambahan|
|FITUR FILER|
|------------------|
|<img width="960" height="540" alt="{A8BAF3B6-E646-494F-A59F-D0E49AD73788}" src="https://github.com/user-attachments/assets/f68f5e59-391e-44e2-8bb5-db62637cd116" />|

|FITUR SEARCH BAR|
|------------------|
|<img width="960" height="540" alt="{5F0AC499-0C56-4D47-B10E-C06AE345A639}" src="https://github.com/user-attachments/assets/bc1a1ed4-ef54-411c-9776-b690d67b3557" />|

|FITUR UPDATE QUANTITY, TAMBAH PRODUK, HAPUS ITEM DARI KERANJANG, MENAMPILKAN HARGA TOTAL|
|------------------|
|<img width="960" height="540" alt="{2411AB29-F3EF-4BEC-9933-865995A54DD8}" src="https://github.com/user-attachments/assets/999f89dd-f91b-455f-b3a9-7091d35e1688" />|

</div>

---

# 🎯 Kesimpulan

Mini Shopping Cart App ini merupakan aplikasi sederhana berbasis Flutter yang menerapkan konsep dasar pemrograman aplikasi bergerak. Aplikasi ini mampu menampilkan daftar produk, menambahkan produk ke keranjang, serta menghapus produk dari keranjang belanja. Melalui pembuatan aplikasi ini, dipelajari penggunaan dasar Flutter seperti penggunaan widget, pengelolaan state sederhana, serta pembuatan tampilan antarmuka aplikasi.

Aplikasi ini masih tergolong sederhana, namun sudah memenuhi konsep dasar pembuatan aplikasi mobile menggunakan Flutter.

---



