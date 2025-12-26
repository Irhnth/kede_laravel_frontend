// lib/screens/product_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../main.dart'; 
import '../models/product.dart';
import '../services/api_service.dart'; // Import ApiService
import 'write_review_screen.dart'; 
import 'checkout_screen.dart'; 

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with TickerProviderStateMixin {
      
  final ApiService _apiService = ApiService(); // Inisialisasi API Service
  final PageController _imagePageController = PageController();
  late TabController _tabController;
  
  bool _isFavorited = false;
  bool _isAddingToCart = false; // State untuk loading tombol cart
  int _quantity = 1; // State untuk jumlah barang

  final List<String> _productImages = [
    'assets/images/tomatoes.jpg',
    'assets/images/avocado.jpg', 
    'assets/images/brocoli.jpg', 
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _isFavorited = widget.product.isFavorite;
    
    // Tambahkan gambar utama produk ke slider (jika belum ada di list dummy)
    // Cek agar tidak duplikat jika gambar utama sudah ada di list
    if (!_productImages.contains(widget.product.imagePath)) {
       _productImages.insert(0, widget.product.imagePath);
    }
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // Fungsi untuk Menangani Wishlist
  void _toggleWishlist() async {
    // Optimistic Update (Ubah UI dulu biar cepat)
    setState(() {
      _isFavorited = !_isFavorited;
    });

    // Panggil API di background
    bool success = await _apiService.toggleWishlist(widget.product.id!);
    
    if (!success) {
      // Jika gagal, kembalikan state UI
      setState(() {
        _isFavorited = !_isFavorited;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update wishlist')),
        );
      }
    } else {
      if (mounted) {
         String msg = _isFavorited ? 'Added to Wishlist' : 'Removed from Wishlist';
         ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), duration: const Duration(seconds: 1)),
         );
      }
    }
  }

  // Fungsi untuk Menangani Add to Cart
  void _addToCart() async {
    setState(() => _isAddingToCart = true);

    bool success = await _apiService.addToCart(widget.product.id!, _quantity);

    setState(() => _isAddingToCart = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully added to Cart!'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to add to cart'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSlider(context),
                _buildProductInfo(),
                const SizedBox(height: 24),
                _buildTabs(),
                const SizedBox(height: 120), // Spacer untuk bottom button
              ],
            ),
          ),
          
          _buildBottomActionButtons(),
        ],
      ),
    );
  }

  Widget _buildImageSlider(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          PageView.builder(
            controller: _imagePageController,
            itemCount: _productImages.length,
            itemBuilder: (context, index) {
              final imagePath = _productImages[index];
              // Logic cek URL vs Asset
              if (imagePath.startsWith('http')) {
                 return Image.network(
                    imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => _buildErrorImage(),
                 );
              } else {
                 return Image.asset(
                    imagePath,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) => _buildErrorImage(),
                 );
              }
            },
          ),
          
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTransparentButton(
                      Icons.arrow_back, () => Navigator.pop(context)),
                  _buildTransparentButton(Icons.share, () {}),
                ],
              ),
            ),
          ),
          
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: SmoothPageIndicator(
                controller: _imagePageController,
                count: _productImages.length,
                effect: const WormEffect(
                  dotColor: Colors.white54,
                  activeDotColor: Colors.white,
                  dotHeight: 8,
                  dotWidth: 8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorImage() {
     return Container(
        color: Colors.grey[200],
        child: const Icon(Icons.broken_image, color: Colors.grey, size: 50),
      );
  }

  Widget _buildTransparentButton(IconData icon, VoidCallback onPressed) {
    return CircleAvatar(
      backgroundColor: Colors.black.withOpacity(0.3),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildProductInfo() {
    // Hitung total harga berdasarkan quantity lokal
    double totalPrice = widget.product.price * _quantity;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FRESH FOOD', // Bisa diganti widget.product.category jika ada relasi
              style: TextStyle(color: kTextLightColor, fontSize: 16)),
          const SizedBox(height: 8),
          Text(
            widget.product.name,
            style: const TextStyle(
                color: kTextColor, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '\$${totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: kPrimaryColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),
              
              // Custom Quantity Stepper (Pengganti Widget Terpisah)
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        if (_quantity > 1) {
                          setState(() => _quantity--);
                        }
                      },
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, color: kPrimaryColor),
                      onPressed: () {
                         setState(() => _quantity++);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              const Text(
                '4.5',
                style: TextStyle(
                    color: kTextColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Text(
                '(128 reviews)',
                style: TextStyle(color: kTextLightColor, fontSize: 16),
              ),
              const Spacer(),
              _buildReviewerAvatars(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewerAvatars() {
    return SizedBox(
      width: 100,
      height: 40,
      child: Stack(
        children: [
          _buildAvatar('assets/images/images.jpg', left: 0),
          _buildAvatar('assets/images/images.jpg', left: 25),
          _buildAvatar('assets/images/images.jpg', left: 50),
        ],
      ),
    );
  }
  
  Widget _buildAvatar(String imagePath, {double left = 0}) {
    Widget child = Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          Container(color: Colors.grey[300]),
    );

    return Positioned(
      left: left,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: ClipOval(child: child),
      ),
    );
  }

  Widget _buildTabs() {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: kPrimaryColor,
          unselectedLabelColor: kTextLightColor,
          indicatorColor: kPrimaryColor,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 16),
          tabs: const [
            Tab(text: 'Description'),
            Tab(text: 'Review'),
            Tab(text: 'Discussion'),
          ],
        ),
        
        const Divider(height: 1, color: Colors.black12),
        
        SizedBox(
          height: 200, 
          child: TabBarView(
            controller: _tabController,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  widget.product.description ?? 'No description available for this product.',
                  style: const TextStyle(color: kTextLightColor, fontSize: 16, height: 1.5),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('No reviews yet. Be the first to review!'),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WriteReviewScreen(
                              product: widget.product,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit, color: Colors.white),
                      label: const Text('WRITE A REVIEW'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const Center(child: Text('Discussion will be shown here')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionButtons() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(20.0).copyWith(
          bottom: 30.0,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Row(
          children: [
            // TOMBOL WISHLIST
            GestureDetector(
              onTap: _toggleWishlist,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _isFavorited ? Colors.pink.withOpacity(0.1) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _isFavorited ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorited ? Colors.pink : kTextColor,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // TOMBOL ADD TO CART
            Expanded(
              child: ElevatedButton(
                onPressed: _isAddingToCart ? null : _addToCart,
                style: ElevatedButton.styleFrom(
                   backgroundColor: kPrimaryColor,
                   padding: const EdgeInsets.symmetric(vertical: 16),
                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isAddingToCart 
                  ? const SizedBox(
                      width: 24, height: 24, 
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                    )
                  : const Text('ADD TO CART', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}