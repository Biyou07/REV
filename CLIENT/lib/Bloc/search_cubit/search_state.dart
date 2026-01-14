import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SearchState extends Equatable {
  final String searchQuery;
  final String? selectedBrand;
  final String? selectedModel;
  final RangeValues yearRange;
  final String? selectedTransmission;
  final String? selectedFuelType;
  final String? selectedBodyType;
  final RangeValues seatsRange;
  final RangeValues priceRange;
  final String? selectedCategory;
  final String? selectedAgency;
  final bool showFilters;

  const SearchState({
    this.searchQuery = '',
    this.selectedBrand,
    this.selectedModel,
    required this.yearRange,
    this.selectedTransmission,
    this.selectedFuelType,
    this.selectedBodyType,
    required this.seatsRange,
    required this.priceRange,
    this.selectedCategory,
    this.selectedAgency,
    this.showFilters = false,
  });

  SearchState copyWith({
    String? searchQuery,
    String? selectedBrand,
    String? selectedModel,
    RangeValues? yearRange,
    String? selectedTransmission,
    String? selectedFuelType,
    String? selectedBodyType,
    RangeValues? seatsRange,
    RangeValues? priceRange,
    String? selectedCategory,
    String? selectedAgency,
    bool? showFilters,
  }) {
    return SearchState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedBrand: selectedBrand ?? this.selectedBrand,
      selectedModel: selectedModel ?? this.selectedModel,
      yearRange: yearRange ?? this.yearRange,
      selectedTransmission: selectedTransmission ?? this.selectedTransmission,
      selectedFuelType: selectedFuelType ?? this.selectedFuelType,
      selectedBodyType: selectedBodyType ?? this.selectedBodyType,
      seatsRange: seatsRange ?? this.seatsRange,
      priceRange: priceRange ?? this.priceRange,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedAgency: selectedAgency ?? this.selectedAgency,
      showFilters: showFilters ?? this.showFilters,
    );
  }

  factory SearchState.initial() {
    final currentYear = DateTime.now().year;
    return SearchState(
      searchQuery: '',
      selectedBrand: null,
      selectedModel: null,
      yearRange: RangeValues(1990, currentYear.toDouble()),
      selectedTransmission: null,
      selectedFuelType: null,
      selectedBodyType: null,
      seatsRange: const RangeValues(2, 9),
      priceRange: const RangeValues(0, 1000),
      selectedCategory: null,
      selectedAgency: null,
      showFilters: false,
    );
  }

  @override
  List<Object?> get props => [
        searchQuery,
        selectedBrand,
        selectedModel,
        yearRange,
        selectedTransmission,
        selectedFuelType,
        selectedBodyType,
        seatsRange,
        priceRange,
        selectedCategory,
        selectedAgency,
        showFilters,
      ];
}
