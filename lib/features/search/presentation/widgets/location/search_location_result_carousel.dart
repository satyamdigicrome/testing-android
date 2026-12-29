import 'package:flutter/material.dart';
import 'package:hywork/shared/models/post/post_item.dart';

import 'search_location_result_card.dart';
import 'search_location_skeleton.dart';

class SearchLocationResultCarousel extends StatefulWidget {
  const SearchLocationResultCarousel({
    super.key,
    required this.posts,
    required this.selectedId,
    required this.loading,
    required this.onSelected,
    required this.onOpen,
    this.onNearEnd,
  });

  final List<PostItem> posts;
  final String? selectedId;
  final bool loading;
  final ValueChanged<String> onSelected;
  final ValueChanged<PostItem> onOpen;
  final VoidCallback? onNearEnd;

  @override
  State<SearchLocationResultCarousel> createState() =>
      _SearchLocationResultCarouselState();
}

class _SearchLocationResultCarouselState
    extends State<SearchLocationResultCarousel> {
  late final PageController _controller;
  bool _syncing = false;
  int _lastPage = 0;

  @override
  void initState() {
    super.initState();
    final index = _indexOf(widget.selectedId);
    _lastPage = index < 0 ? 0 : index;
    _controller = PageController(
      viewportFraction: 0.86,
      initialPage: _lastPage,
    );
  }

  @override
  void didUpdateWidget(covariant SearchLocationResultCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.posts.isEmpty) return;
    final index = _indexOf(widget.selectedId);
    if (index < 0) return;
    final listChanged =
        oldWidget.posts.isEmpty ||
        oldWidget.posts.length != widget.posts.length ||
        oldWidget.posts.first.id != widget.posts.first.id;
    if (!listChanged && index == _lastPage) return;
    _lastPage = index;
    _syncing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_controller.hasClients) {
        _syncing = false;
        return;
      }
      if (listChanged) {
        _controller.jumpToPage(index);
      } else {
        await _controller.animateToPage(
          index,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
      if (mounted) _syncing = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _indexOf(String? id) {
    if (id == null) return -1;
    return widget.posts.indexWhere((post) => post.id == id);
  }

  void _onPageChanged(int index) {
    if (_syncing || index < 0 || index >= widget.posts.length) return;
    _lastPage = index;
    widget.onSelected(widget.posts[index].id);
    if (widget.onNearEnd != null && index >= widget.posts.length - 2) {
      widget.onNearEnd!();
    }
  }

  @override
  Widget build(BuildContext context) {
    // The shadow of the cards needs some room below them.
    final height = SearchLocationCardSkeleton.heightOf(context) + 8;
    if (widget.loading && widget.posts.isEmpty) {
      return SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          // From the right, like the text on the cards.
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: 3,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, _) =>
              const SizedBox(width: 300, child: SearchLocationCardSkeleton()),
        ),
      );
    }
    if (widget.posts.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: height,
      child: PageView.builder(
        controller: _controller,
        clipBehavior: Clip.none,
        reverse: true,
        itemCount: widget.posts.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          final post = widget.posts[index];
          return Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
            child: SearchLocationResultCard(
              post: post,
              selected: post.id == widget.selectedId,
              onTap: () => widget.onOpen(post),
            ),
          );
        },
      ),
    );
  }
}
