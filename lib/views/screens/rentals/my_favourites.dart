import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rev/generated/l10n/app_localizations.dart';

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
  bool _isLoadingMore = false;
  // ignore: unused_field
  bool _isRefreshing = false;

  final List<Map<String, dynamic>> _carDatabase = [
    {
      'title': 'Ford Explorer 2021',
      'imageAsset': 'assets/images/ford_explorer.png',
      'price': 50000,
      'days': 3,
      'rating': 5.0,
    },
    {
      'title': 'BMW M4 Competition',
      'imageAsset': 'assets/images/bmw_m4.png',
      'price': 65000,
      'days': 5,
      'rating': 4.9,
    },
    {
      'title': 'Mercedes-Benz G-Class',
      'imageAsset': 'assets/images/mercedes_g_class.png',
      'price': 85000,
      'days': 7,
      'rating': 4.8,
    },
    {
      'title': 'Audi RS6 Avant',
      'imageAsset': 'assets/images/audi_rs6.png',
      'price': 72000,
      'days': 4,
      'rating': 4.9,
    },
    {
      'title': 'Porsche 911 Turbo S',
      'imageAsset': 'assets/images/porsche_911.png',
      'price': 95000,
      'days': 2,
      'rating': 5.0,
    },
    {
      'title': 'Range Rover Sport',
      'imageAsset': 'assets/images/range_rover.png',
      'price': 68000,
      'days': 6,
      'rating': 4.7,
    },
    {
      'title': 'Lamborghini Urus',
      'imageAsset': 'assets/images/lamborghini_urus.png',
      'price': 120000,
      'days': 3,
      'rating': 5.0,
    },
    {
      'title': 'Tesla Model S Plaid',
      'imageAsset': 'assets/images/tesla_model_s.png',
      'price': 55000,
      'days': 5,
      'rating': 4.8,
    },
    {
      'title': 'Bentley Continental GT',
      'imageAsset': 'assets/images/bentley_continental.png',
      'price': 110000,
      'days': 4,
      'rating': 4.9,
    },
    {
      'title': 'Aston Martin DB11',
      'imageAsset': 'assets/images/aston_martin_db11.png',
      'price': 98000,
      'days': 3,
      'rating': 4.9,
    },
  ];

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

  void _loadInitialData() {
    for (int i = 0; i < 10; i++) {
      final carData = _carDatabase[i % _carDatabase.length];
      _favourites.add(
        FavouriteCar(
          id: '${DateTime.now().millisecondsSinceEpoch}_$i',
          title: carData['title'],
          imageAsset: carData['imageAsset'],
          price: carData['price'],
          days: carData['days'],
          rating: carData['rating'],
        ),
      );
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore) {
      _loadMoreData();
    }
  }

  Future<void> _loadMoreData() async {
    if (_isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        final startIndex = _favourites.length;
        for (int i = 0; i < 5; i++) {
          final carData = _carDatabase[(startIndex + i) % _carDatabase.length];
          _favourites.add(
            FavouriteCar(
              id: '${DateTime.now().millisecondsSinceEpoch}_${startIndex + i}',
              title: carData['title'],
              imageAsset: carData['imageAsset'],
              price: carData['price'],
              days: carData['days'],
              rating: carData['rating'],
            ),
          );
        }
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      setState(() {
        _favourites.clear();
        _loadInitialData();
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
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20 * scale),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.myFavorites,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        backgroundColor: const Color(0xFF121216),
        color: const Color(0xFF7A3BE6),
        child: _favourites.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 80 * scale,
                      color: Colors.white24,
                    ),
                    SizedBox(height: 16 * scale),
                    Text(
                      l10n.noFavouritesYet,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 18 * scale,
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.all(20 * scale),
                itemCount: _favourites.length + 1,
                itemBuilder: (context, index) {
                  if (index == _favourites.length) {
                    return _isLoadingMore
                        ? Container(
                            padding: EdgeInsets.symmetric(vertical: 20 * scale),
                            child: const Center(
                              child: SizedBox(
                                height: 32,
                                width: 32,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFF7A3BE6),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : SizedBox(height: 20 * scale);
                  }

                  final car = _favourites[index];
                  return _FavouriteCarCard(
                    car: car,
                    onFavouriteTap: () => _toggleFavourite(car),
                    l10n: l10n,
                  );
                },
              ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF121216),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BottomNavIcon(
                  icon: Icons.search,
                  label: l10n.search,
                  isActive: false,
                  onTap: () {},
                ),
                _BottomNavIcon(
                  icon: Icons.home_outlined,
                  label: l10n.home,
                  isActive: false,
                  onTap: () {},
                ),
                _BottomNavIcon(
                  icon: Icons.directions_car,
                  label: l10n.myRentals,
                  isActive: false,
                  onTap: () {},
                ),
                _BottomNavIcon(
                  icon: Icons.person_outline,
                  label: l10n.profile,
                  isActive: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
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
    final double screenWidth = MediaQuery.of(context).size.width;
    final double scale = (screenWidth / 375).clamp(0.9, 1.2).toDouble();
    return Container(
      margin: EdgeInsets.only(bottom: 20 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF121216),
        borderRadius: BorderRadius.circular(18 * scale),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18 * scale)),
            child: Stack(
              children: [
                Hero(
                  tag: 'favourite-${car.id}',
                  child: Image.asset(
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
                            color: Colors.white24,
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
                        car.isFavourite ? Icons.favorite : Icons.favorite_border,
                        color: car.isFavourite
                            ? const Color(0xFF7A3BE6)
                            : Colors.white,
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
                    color: Colors.white,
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
                          l10n.priceForDays(NumberFormat('#,###').format(car.price), car.days),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8 * scale),
                        Row(
                          children: [
                            Text(
                              car.rating.toString(),
                              style: TextStyle(
                                color: Colors.white,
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

class _BottomNavIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavIcon({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? const Color(0xFF7A3BE6) : Colors.white54,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? const Color(0xFF7A3BE6) : Colors.white54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}