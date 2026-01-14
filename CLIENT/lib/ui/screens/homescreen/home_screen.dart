import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../shared_widgets/app_bottom_nav.dart';

import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';
import '../../../data/repos/cars/cars_repository_impl.dart';

import '../../controllers/home_controllers/home_hero_controller.dart';
import '../../controllers/home_controllers/home_content_controller.dart';
import '../../controllers/home_controllers/home_category_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return HomeDataCubit(carsRepository: CarsRepositoryImpl())
          ..loadAllCategories();
      },
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatelessWidget {
  const _HomeScreenContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: BlocBuilder<HomeDataCubit, HomeDataState>(
          builder: (context, state) {
            final cubit = context.read<HomeDataCubit>();

            return Column(
              children: [
                // Hero Section with Car Image and Search Bar
                HomeHeroController.buildHeroSection(context),

                // Category Filter is rendered above the refreshable content
                HomeCategoryController.buildCategorySection(cubit, state),
                // Content Sections with pull-to-refresh
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => cubit.loadAllCategories(),
                    color: theme.colorScheme.primary,
                    child: Builder(builder: (context) {
                      final content = HomeContentController.buildContent(
                          context, cubit, state);
                      if (content is ScrollView) return content;
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height,
                          child: content,
                        ),
                      );
                    }),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
    );
  }
}
