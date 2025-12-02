import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import 'dart:math';
import '../../../../core/constants/constants.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../../../domain/entities/rental.dart';
import '../../../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0; // bottom nav index
  String _selectedCategory = 'all'; // all | events | family | vacation

  List<Map<String, dynamic>> _cars = [];

  @override
  void initState() {
    super.initState();
    _loadCars();
  }

  Future<void> _loadCars() async {
    try {
      final String raw = await rootBundle
          .loadString('lib/data/datasources/local/data_sample.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;
      setState(() {
        _cars = list.cast<Map<String, dynamic>>();
      });
    } catch (_) {
      // keep empty on failure
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureBlack,
      body: SafeArea(
        child: Column(
          children: [
            // Hero Section with Car Image and Search Bar
            _buildHeroSection(),

            // Category Filter Section
            _buildCategorySection(),

            // Content Sections
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._buildSectionsForSelected(),
                    const SizedBox(height: 80), // Space for navbar
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      children: [
        // Car Image Background
        Container(
          height: 250,
          width: double.infinity,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('lib/assets/images/car.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Search Bar Overlay
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.navbarBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets.only(left: 16, top: 14, bottom: 14),
                    child: Text(
                      'search anywhere',
                      style: TextStyle(
                        color: AppColors.pureWhite.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.search,
                            color: AppColors.pureWhite, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Container(
      height: 60,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        itemCount: 4,
        itemBuilder: (context, index) {
          final cat = ['all', 'events', 'family', 'vacation'][index];
          final isSelected = _selectedCategory == cat;
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedCategory = cat;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.pureWhite : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.directions_car,
                        color: isSelected
                            ? AppColors.pureBlack
                            : AppColors.pureWhite,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cat,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.pureBlack
                              : AppColors.pureWhite,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildSectionsForSelected() {
    if (_selectedCategory == 'all') {
      return [
        _buildCarSection(
            title: 'Marriages / Events', categoryKey: 'marriages/events'),
        const SizedBox(height: 12),
        _buildCarSection(title: 'Family', categoryKey: 'family'),
        const SizedBox(height: 12),
        _buildCarSection(title: 'Vacation', categoryKey: 'vacation'),
      ];
    }
    String key =
        _selectedCategory == 'events' ? 'marriages/events' : _selectedCategory;
    String title = _selectedCategory == 'events'
        ? 'Marriages / Events'
        : (_selectedCategory[0].toUpperCase() + _selectedCategory.substring(1));
    return [
      _buildCarSection(title: title, categoryKey: key),
    ];
  }

  Widget _buildCarSection(
      {required String title, required String categoryKey}) {
    final List<Map<String, dynamic>> cars = _cars
        .where((c) =>
            (c['category_type'] as String).toLowerCase() ==
            categoryKey.toLowerCase())
        .toList();
    if (cars.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cars.length,
            itemBuilder: (context, index) {
              final car = cars[index];
              return _buildCarCard(car);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCarCard(Map<String, dynamic> car) {
    return InkWell(
      onTap: () => _openDetails(car),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.pureBlack,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.navbarBackground.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Car Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                car['image_url'] as String,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 140,
                  color: AppColors.navbarBackground,
                  alignment: Alignment.center,
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.white54),
                ),
              ),
            ),
            // Car Details
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${car['car_make']} ${car['car_model']} ${car['car_year']}',
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatRandomPrice(car['pricing'] as List<dynamic>),
                    style: TextStyle(
                      color: AppColors.pureWhite.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        (car['reviews'] as num).toString(),
                        style: const TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.star,
                        color: AppColors.primary,
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRandomPrice(List<dynamic> pricing) {
    if (pricing.isEmpty) return '';
    final choice =
        pricing[Random().nextInt(pricing.length)] as Map<String, dynamic>;
    final int days = choice['days'] as int;
    final num price = choice['price'] as num;
    return '${price.toStringAsFixed(0)}.000 DA for ${days}days';
  }

  void _openDetails(Map<String, dynamic> car) {
    final rental = Rental(
      id: '${car['car_make']}-${car['car_model']}-${car['car_year']}',
      title: '${car['car_make']} ${car['car_model']} ${car['car_year']}',
      status: RentalStatus.active,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 3)),
      pickupLocation: 'Downtown',
      dropoffLocation: 'Airport',
      price: (car['pricing'] as List<dynamic>).isNotEmpty
          ? ((car['pricing'] as List<dynamic>)[
                      Random().nextInt((car['pricing'] as List).length)]
                  as Map<String, dynamic>)['price'] *
              1000.0
          : 0.0,
      imageAsset: car['image_url'] as String,
      provider: car['agency_name'] as String? ?? 'Provider',
      rating: (car['reviews'] as num).toDouble(),
    );
    Navigator.of(context).pushNamed(AppRoutes.carDetails, arguments: rental);
  }

  // bottom nav moved to shared widget

  // data now loaded from JSON; sample removed
}
