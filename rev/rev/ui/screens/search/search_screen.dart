import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';
import '../../../Bloc/search_cubit/search_cubit.dart';
import '../../../Bloc/search_cubit/search_state.dart';
import '../../../core/constants/constants.dart';
import '../../../data/datasources/local/database_service.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../controllers/home_controllers/home_car_card_controller.dart';
import 'widgets/search_input.dart';
import 'widgets/filters_section.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  void _syncControllerWithState(SearchState state) {
    if (_searchController.text != state.searchQuery) {
      _searchController.text = state.searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final dbService = DatabaseService();
            dbService.initialize();
            return HomeDataCubit(carRepository: dbService.cars)
              ..loadAllCategories();
          },
        ),
        BlocProvider(create: (context) => SearchCubit()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.pureBlack,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: AppColors.pureBlack,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.pureWhite,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.searchCarsTitle,
            style: TextStyle(
              color: AppColors.pureWhite,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            BlocBuilder<SearchCubit, SearchState>(
              builder: (context, searchState) {
                return IconButton(
                  icon: Icon(
                    searchState.showFilters
                        ? Icons.filter_list
                        : Icons.filter_list_outlined,
                    color: AppColors.pureWhite,
                  ),
                  onPressed: () {
                    context.read<SearchCubit>().toggleFilters();
                  },
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: Colors.white.withOpacity(0.12),
            ),
          ),
        ),
        body: BlocBuilder<HomeDataCubit, HomeDataState>(
          builder: (context, homeState) {
            if (homeState.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            if (homeState.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.failedToLoadCars,
                      style: TextStyle(
                        color: AppColors.pureWhite.withOpacity(0.8),
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<HomeDataCubit>().loadAllCategories(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: Text(l10n.retryAction),
                    ),
                  ],
                ),
              );
            }

            return BlocBuilder<SearchCubit, SearchState>(
              builder: (context, searchState) {
                final searchCubit = context.read<SearchCubit>();
                final filteredCars = searchCubit.getFilteredCars(homeState);

                return Column(
                  children: [
                    // Search Input Field
                    BlocBuilder<SearchCubit, SearchState>(
                      builder: (context, state) {
                        _syncControllerWithState(state);
                        return SearchInput(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: (value) {
                            searchCubit.updateSearchQuery(value);
                          },
                        );
                      },
                    ),

                    // Filters Section (collapsible)
                    if (searchState.showFilters)
                      Flexible(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: MediaQuery.of(context).size.height * 0.5,
                          ),
                          child: const FiltersSection(),
                        ),
                      ),

                    // Results Section
                    Expanded(
                      child: filteredCars.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 80,
                                    color: AppColors.pureWhite.withOpacity(0.3),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    l10n.noCarsFound,
                                    style: TextStyle(
                                      color: AppColors.pureWhite.withOpacity(0.6),
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.searchEmptyMessage,
                                    style: TextStyle(
                                      color: AppColors.pureWhite.withOpacity(0.4),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: filteredCars.length,
                              itemBuilder: (context, index) {
                                final car = filteredCars[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: HomeCarCardController.buildCarCard(
                                    context,
                                    car,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
