import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../generated/l10n/app_localizations.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';
import '../../../Bloc/search_cubit/search_cubit.dart';
import '../../../Bloc/search_cubit/search_state.dart';
import '../../../data/repos/cars/cars_repository_impl.dart';
import '../../controllers/home_controllers/home_car_card_controller.dart';
import 'widgets/search_input.dart';
import 'widgets/filters_section.dart';

class SearchScreen extends StatefulWidget {
  final String? initialAgency;

  const SearchScreen({super.key, this.initialAgency});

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
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            return HomeDataCubit(carsRepository: CarsRepositoryImpl())
              ..loadAllCategories();
          },
        ),
        BlocProvider(
          create: (context) {
            final cubit = SearchCubit();
            // Apply initial agency filter if provided
            if (widget.initialAgency != null) {
              print(
                  '🏢 SearchScreen: Initial agency = "${widget.initialAgency}"');
              print(
                  '🏢 SearchScreen: Cubit state BEFORE updateAgency = "${cubit.state.selectedAgency}"');
              cubit.updateAgency(widget.initialAgency);
              print(
                  '🏢 SearchScreen: Cubit state AFTER updateAgency = "${cubit.state.selectedAgency}"');
            }
            return cubit;
          },
        ),
      ],
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          return Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            appBar: AppBar(
              elevation: 0,
              backgroundColor: Colors.transparent,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: theme.colorScheme.onSurface,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
              title: Text(
                AppLocalizations.of(context)!.searchCars,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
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
                        color: theme.colorScheme.onSurface,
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
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
                ),
              ),
            ),
            body: BlocBuilder<HomeDataCubit, HomeDataState>(
              builder: (context, homeState) {
                if (homeState.isLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: theme.colorScheme.primary,
                    ),
                  );
                }

                if (homeState.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.error,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)!.failedToLoadCars,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.8),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<HomeDataCubit>().loadAllCategories(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                          ),
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  );
                }

                return BlocBuilder<SearchCubit, SearchState>(
                  builder: (context, searchState) {
                    final searchCubit = context.read<SearchCubit>();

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

                        // Agency Filter Title (when filtering by agency)
                        if (searchState.selectedAgency != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.business,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(context)!
                                        .carsFromAgency(
                                            searchState.selectedAgency!),
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Filters Section (collapsible)
                        if (searchState.showFilters)
                          Flexible(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.of(context).size.height * 0.5,
                              ),
                              child: const FiltersSection(),
                            ),
                          ),

                        // Results Section - Use backend search with filters
                        Expanded(
                          child: FutureBuilder<List<dynamic>>(
                            key: ValueKey(
                                searchState), // Rebuild when state changes
                            future: searchCubit.searchCarsWithFilters(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    color: theme.colorScheme.primary,
                                  ),
                                );
                              }

                              if (snapshot.hasError) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        color: theme.colorScheme.error,
                                        size: 64,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Error: ${snapshot.error}',
                                        style: TextStyle(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.8),
                                          fontSize: 16,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final filteredCars = snapshot.data ?? [];

                              if (filteredCars.isEmpty) {
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 80,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.24),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        AppLocalizations.of(context)!
                                            .noCarsFound,
                                        style: TextStyle(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.6),
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Try adjusting your search or filters',
                                        style: TextStyle(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.4),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              return ListView.builder(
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
          );
        },
      ),
    );
  }
}
