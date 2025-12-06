import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../../widgets/app_bottom_nav.dart';

class FavouriteCar {
  final String id;
  final String title;
  final String imageAsset;
  final double price;
  final int days;
  final double rating;
  bool isFavourite;

  FavouriteCar({
    required this.id,
    required this.title,
    required this.imageAsset,
    required this.price,
    required this.days,
    required this.rating,
    this.isFavourite = true,
  });
}

class MyFavouritesScreen extends StatefulWidget {
  const MyFavouritesScreen({super.key});

  @override
  State<MyFavouritesScreen> createState() => _MyFavouritesScreenState();
}

class _MyFavouritesScreenState extends State<MyFavouritesScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<FavouriteCar> _favourites = [];
  final List<Map<String, dynamic>> _carDatabase = []; // Stores all available data
  
  // ignore: unused_field
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      final String raw = await rootBundle
          .loadString('lib/data/datasources/local/data_sample.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;
      
      _carDatabase.clear();
      _carDatabase.addAll(list.cast<Map<String, dynamic>>());

      // Load the first batch (e.g., 10 items)
      _addItemsToView(0, 10);
      
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Error loading JSON data: $e");
    }
  }

  void _onScroll() {
    // Trigger loading when user is 500 pixels from the bottom
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {
      _loadMoreData();
    }
  }

  void _loadMoreData() {
    // If we are already displaying all available data, do nothing
    if (_favourites.length >= _carDatabase.length) return;

    // Load the next batch immediately (no delay, no loading bar)
    // We try to add the next 5 items
    int currentLength = _favourites.length;
    int itemsToAdd = 5;
    
    // Ensure we don't exceed database size
    if (currentLength + itemsToAdd > _carDatabase.length) {
      itemsToAdd = _carDatabase.length - currentLength;
    }

    if (itemsToAdd > 0) {
      setState(() {
        _addItemsToView(currentLength, itemsToAdd);
      });
    }
  }

  void _addItemsToView(int startIndex, int count) {
    for (int i = 0; i < count; i++) {
      int dbIndex = startIndex + i;
      if (dbIndex >= _carDatabase.length) break;

      final carData = _carDatabase[dbIndex];
      
      // Safety check for keys to prevent crashes if JSON format varies
      final price = carData['pricing'] is List && carData['pricing'].isNotEmpty
          ? (carData['pricing'][0]['price'] as num).toDouble() * 1000
          : (carData['price'] as num?)?.toDouble() ?? 0.0;
          
      final days = carData['pricing'] is List && carData['pricing'].isNotEmpty
          ? carData['pricing'][0]['days'] as int
          : (carData['days'] as int?) ?? 1;

      final rating = carData['reviews'] != null 
          ? (carData['reviews'] as num).toDouble()
          : (carData['rating'] as num?)?.toDouble() ?? 0.0;

      _favourites.add(
        FavouriteCar(
          // Create a unique ID or use ID from JSON if available
          id: carData['id']?.toString() ?? '${DateTime.now().millisecondsSinceEpoch}_$dbIndex',
          title: carData['title'] ?? '${carData['car_make']} ${carData['car_model']} ${carData['car_year']}',
          imageAsset: carData['image_url'] ?? carData['imageAsset'] ?? '', 
          price: price,
          days: days,
          rating: rating,
        ),
      );
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    // Keep a small delay only for the "pull to refresh" feel, or remove if preferred
    await Future.delayed(const Duration(milliseconds: 1000));

    if (mounted) {
      setState(() {
        _favourites.clear();
        // Reload fresh from the beginning
        _addItemsToView(0, 10);
        _isRefreshing = false;
      });

      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.favouritesRefreshed),
          backgroundColor: const Color(0xFF2ECC71),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _toggleFavourite(FavouriteCar car) {
    setState(() {
      car.isFavourite = !car.isFavourite;
    });

    if (!car.isFavourite) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.removedFromFavourites(car.title)),
          backgroundColor: const Color(0xFFFF3B30),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: l10n.undo,
            textColor: Colors.white,
            onPressed: () {
              setState(() {
                car.isFavourite = true;
              });
            },
          ),
        ),
      );

      // Remove from list after delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && !car.isFavourite) {
          setState(() {
            _favourites.remove(car);
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios,
              color: theme.colorScheme.onSurface, size: 20 * scale),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.myFavorites,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        backgroundColor: theme.colorScheme.surface,
        color: const Color(0xFF7A3BE6),
        child: _favourites.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80 * scale,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.24),
                    ),
                    SizedBox(height: 16 * scale),
                    Text(
                      l10n.noFavoritesYet, // CORRECTED TYPO HERE
                      style: TextStyle(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 18 * scale,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(20 * scale),
                itemCount: _favourites.length,
                itemBuilder: (context, index) {
                  final car = _favourites[index];
                  return _FavouriteCarCard(
                    car: car,
                    onFavouriteTap: () => _toggleFavourite(car),
                    l10n: l10n,
                  );
                },
              ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
    );
  }
}

class _FavouriteCarCard extends StatelessWidget {
  final FavouriteCar car;
  final VoidCallback onFavouriteTap;
  final AppLocalizations l10n;

  const _FavouriteCarCard({
    required this.car,
    required this.onFavouriteTap,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    return Container(
      margin: EdgeInsets.only(bottom: 20 * scale),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18 * scale),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(18 * scale)),
            child: Stack(
              children: [
                Hero(
                  tag: 'favourite-${car.id}',
                  child: Image.network(
                    car.imageAsset,
                    height: 240 * scale,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 240 * scale,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1A1A1D),
                              const Color(0xFF2D2D30),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.directions_car,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.24),
                            size: 64 * scale,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 12 * scale,
                  right: 12 * scale,
                  child: GestureDetector(
                    onTap: onFavouriteTap,
                    child: Container(
                      padding: EdgeInsets.all(8 * scale),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        car.isFavourite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: car.isFavourite
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                        size: 24 * scale,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  car.title,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 20 * scale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12 * scale),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.priceForDays(
                              NumberFormat('#,###').format(car.price),
                              car.days),
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: theme.colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 8 * scale),
                        Row(
                          children: [
                            Text(
                              car.rating.toString(),
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4 * scale),
                            Icon(
                              Icons.star,
                              color: const Color(0xFF7A3BE6),
                              size: 18 * scale,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}