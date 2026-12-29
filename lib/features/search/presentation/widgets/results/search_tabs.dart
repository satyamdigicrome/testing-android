import 'package:flutter/material.dart';
import 'package:hywork/core/localization/strings/search_strings.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/search/presentation/cubit/search_state.dart';

class SearchTabs extends StatelessWidget {
  const SearchTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SearchTab selected;
  final ValueChanged<SearchTab> onSelected;

  static const _tabs = <(SearchTab, String)>[
    (SearchTab.location, SearchStrings.tabLocation),
    (SearchTab.tags, SearchStrings.tabTags),
    (SearchTab.accounts, SearchStrings.tabAccounts),
    (SearchTab.posts, SearchStrings.tabPosts),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0),
        ),
      ),
      child: Row(
        children: [
          for (final tab in _tabs)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(tab.$1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        tab.$2,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMedium.copyWith(
                          // Solid gray, not see-through, when not chosen.
                          color: selected == tab.$1
                              ? colors.onSurface
                              : Theme.of(context).hintColor,
                          fontWeight: selected == tab.$1
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 2,
                      color: selected == tab.$1
                          ? colors.onSurface
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
