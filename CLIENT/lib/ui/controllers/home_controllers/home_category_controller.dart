import 'package:flutter/material.dart';
import '../../../Bloc/home_state/home_data_cubit.dart';
import '../../../Bloc/home_state/home_data_state.dart';

class HomeCategoryController {
  static Widget buildCategorySection(HomeDataCubit cubit, HomeDataState state) {
    return HomeCategorySection(cubit: cubit, state: state);
  }
}

class HomeCategorySection extends StatefulWidget {
  final HomeDataCubit cubit;
  final HomeDataState state;

  const HomeCategorySection({required this.cubit, required this.state});

  @override
  State<HomeCategorySection> createState() => _HomeCategorySectionState();
}

class _HomeCategorySectionState extends State<HomeCategorySection> {
  late final ScrollController _controller;
  late final GlobalKey _listKey;
  late final List<Map<String, String>> _categories;
  late final List<GlobalKey> _itemKeys;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    _listKey = GlobalKey();

    final categoryTitleMap = {
      'event': 'Event',
      'family': 'Family',
      'vacation': 'Vacation',
      'business': 'Business',
      'airport transfer': 'Airport Transfer',
      'adventure / off-road': 'Adventure / Off-road',
      'luxury / vip': 'Luxury / VIP',
      'daily commute': 'Daily Commute',
    };

    _categories = [
      {'key': 'all', 'title': 'All'},
      ...categoryTitleMap.entries.map((e) => {'key': e.key, 'title': e.value}),
    ];

    _itemKeys = List.generate(_categories.length, (_) => GlobalKey());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectAndScroll(int index) async {
    final key = _itemKeys[index];
    // update selection first
    widget.cubit.selectCategory(_categories[index]['key']!);

    // wait for the next frame so the list items are laid out
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final itemContext = key.currentContext;
      final listContext = _listKey.currentContext;
      if (itemContext == null || listContext == null) return;

      final itemBox = itemContext.findRenderObject() as RenderBox?;
      final listBox = listContext.findRenderObject() as RenderBox?;
      if (itemBox == null || listBox == null) return;

      final listLeftGlobal = listBox.localToGlobal(Offset.zero).dx;
      final itemLeftGlobal = itemBox.localToGlobal(Offset.zero).dx;
      final itemRightGlobal = itemLeftGlobal + itemBox.size.width;
      final viewportWidth = listBox.size.width;

      double current = 0.0;
      try {
        current = _controller.offset;
      } catch (_) {
        current = 0.0;
      }

      double target = current;
      const sidePadding = 16.0;

      final itemLeftRelative = itemLeftGlobal - listLeftGlobal;
      final itemRightRelative = itemRightGlobal - listLeftGlobal;

      if (itemLeftRelative < sidePadding) {
        final delta = itemLeftRelative - sidePadding;
        target = (current + delta).clamp(_controller.position.minScrollExtent,
            _controller.position.maxScrollExtent);
      } else if (itemRightRelative > viewportWidth - sidePadding) {
        final delta = itemRightRelative - (viewportWidth - sidePadding);
        target = (current + delta).clamp(_controller.position.minScrollExtent,
            _controller.position.maxScrollExtent);
      }

      if ((target - current).abs() > 0.5) {
        await _controller.animateTo(target,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          key: _listKey,
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 16),
          child: ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final category = _categories[index];
              final catKey = category['key']!;
              final catTitle = category['title']!;
              final isSelected = widget.state.selectedCategory == catKey;

              return Container(
                key: _itemKeys[index],
                margin: const EdgeInsets.only(right: 12),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _selectAndScroll(index),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.surface
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.directions_car,
                            color: isSelected
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurface.withOpacity(0.7),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            catTitle,
                            style: TextStyle(
                              color: isSelected
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurface
                                      .withOpacity(0.7),
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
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
        ),
      ],
    );
  }
}
