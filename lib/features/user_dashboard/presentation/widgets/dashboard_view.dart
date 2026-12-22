import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hywork/core/localization/app_string/app_string.dart';
import 'package:hywork/core/localization/strings/dashboard_strings.dart';
import 'package:hywork/core/theme/app_colors/app_colors.dart';
import 'package:hywork/core/theme/app_text_styles/app_text_styles.dart';
import 'package:hywork/features/user_dashboard/domain/user_dashboard.dart';
import 'package:hywork/features/user_dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:hywork/shared/widgets/app_textfield/typing_direction.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<DashboardCubit, DashboardState>(
    builder: (context, state) {
      final cubit = context.read<DashboardCubit>();
      final data = state.data;
      if (data == null) {
        return Center(
          child: state.error
              ? TextButton(
                  onPressed: cubit.load,
                  child: const Text(
                    '${DashboardStrings.loadFailed} ${AppStrings.retry}',
                    textDirection: TextDirection.rtl,
                  ),
                )
              : const CircularProgressIndicator(),
        );
      }
      return RefreshIndicator(
        onRefresh: cubit.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _PeriodBar(
              value: state.period,
              busy: state.loading,
              onChanged: cubit.selectPeriod,
            ),
            const SizedBox(height: 12),
            _SectionTitle(DashboardStrings.asSeller),
            _Grid(
              tiles: [
                (
                  DashboardStrings.sales,
                  DashboardStrings.money(data.seller.salesAmount),
                ),
                (
                  DashboardStrings.earnings,
                  DashboardStrings.money(data.seller.earnings),
                ),
                (
                  DashboardStrings.commission,
                  DashboardStrings.money(data.seller.commission),
                ),
                (
                  DashboardStrings.inProgress,
                  DashboardStrings.money(data.seller.inProgressAmount),
                ),
                (
                  DashboardStrings.pendingPayout,
                  DashboardStrings.money(data.seller.pendingPayout),
                ),
                (
                  DashboardStrings.customers,
                  DashboardStrings.number(data.seller.customersCount),
                ),
                (
                  DashboardStrings.postViews,
                  DashboardStrings.number(data.seller.postViews),
                ),
                (
                  DashboardStrings.rating,
                  '${DashboardStrings.number(double.parse(data.seller.ratingAverage.toStringAsFixed(1)))} (${DashboardStrings.number(data.seller.ratingCount)})',
                ),
              ],
            ),
            _OrderCounts(counts: data.seller.orders),
            const SizedBox(height: 16),
            _SectionTitle(DashboardStrings.chart),
            _Chart(points: data.chart),
            if (data.seller.topPosts.isNotEmpty) ...[
              const SizedBox(height: 16),
              _SectionTitle(DashboardStrings.topPosts),
              for (final post in data.seller.topPosts) _TopPostTile(post: post),
            ],
            const SizedBox(height: 16),
            _SectionTitle(DashboardStrings.asBuyer),
            _Grid(
              tiles: [
                (
                  DashboardStrings.purchases,
                  DashboardStrings.money(data.buyer.purchasesAmount),
                ),
                (
                  DashboardStrings.toConfirm,
                  DashboardStrings.number(data.buyer.toConfirm),
                ),
                (
                  DashboardStrings.toReview,
                  DashboardStrings.number(data.buyer.toReview),
                ),
              ],
            ),
            _OrderCounts(counts: data.buyer.orders),
          ],
        ),
      );
    },
  );
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar({
    required this.value,
    required this.busy,
    required this.onChanged,
  });

  final DashboardPeriod value;
  final bool busy;
  final ValueChanged<DashboardPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = {
      DashboardPeriod.week: DashboardStrings.week,
      DashboardPeriod.month: DashboardStrings.month,
      DashboardPeriod.quarter: DashboardStrings.quarter,
      DashboardPeriod.year: DashboardStrings.year,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Row(
        children: [
          if (busy)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          for (final period in DashboardPeriod.values.reversed)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                label: Text(labels[period]!, textDirection: TextDirection.rtl),
                selected: value == period,
                onSelected: busy ? null : (_) => onChanged(period),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      text,
      style: AppTextStyles.bodyEmphasis,
      textAlign: TextAlign.right,
      textDirection: TextDirection.ltr,
    ),
  );
}

class _Grid extends StatelessWidget {
  const _Grid({required this.tiles});

  final List<(String, String)> tiles;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          textDirection: TextDirection.rtl,
          children: [
            for (final (label, value) in tiles)
              Container(
                width: width,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withValues(alpha: .6),
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OrderCounts extends StatelessWidget {
  const _OrderCounts({required this.counts});

  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    if (counts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        textDirection: TextDirection.rtl,
        children: [
          for (final entry in counts.entries)
            Chip(
              label: Text(
                '${DashboardStrings.orderStatus[entry.key] ?? entry.key}: ${DashboardStrings.number(entry.value)}',
                textDirection: TextDirection.rtl,
              ),
            ),
        ],
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.points});

  final List<DashboardPoint> points;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (points.every((point) => point.sales == 0 && point.purchases == 0)) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text(
          DashboardStrings.noData,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        ),
      );
    }
    final first = points.first.date.toLocal();
    final last = points.last.date.toLocal();
    final dateStyle = TextStyle(
      fontFamily: AppTextStyles.latinDigitsFontFamily,
      fontSize: 11,
      color: scheme.onSurface.withValues(alpha: .6),
    );
    String label(DateTime value) => '${value.month}/${value.day}';
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            size: Size.infinite,
            painter: _ChartPainter(
              points: points,
              sales: scheme.primary,
              purchases: AppColors.analyticsOrders,
              grid: scheme.outlineVariant,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(label(first), style: dateStyle),
            const Spacer(),
            const _Legend(
              color: AppColors.analyticsOrders,
              label: DashboardStrings.purchases,
            ),
            const SizedBox(width: 12),
            _Legend(color: scheme.primary, label: DashboardStrings.sales),
            const Spacer(),
            Text(label(last), style: dateStyle),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: const TextStyle(fontSize: 12)),
      const SizedBox(width: 4),
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ],
  );
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.sales,
    required this.purchases,
    required this.grid,
  });

  final List<DashboardPoint> points;
  final Color sales;
  final Color purchases;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = points
        .map((point) => math.max(point.sales, point.purchases))
        .fold<int>(1, math.max)
        .toDouble();
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    void line(int Function(DashboardPoint) value, Color color) {
      final path = Path();
      for (var i = 0; i < points.length; i++) {
        final x = points.length == 1
            ? size.width / 2
            : size.width * i / (points.length - 1);
        final y = size.height - size.height * value(points[i]) / maxValue;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
    }

    line((point) => point.purchases, purchases);
    line((point) => point.sales, sales);
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points || old.sales != sales || old.purchases != purchases;
}

class _TopPostTile extends StatelessWidget {
  const _TopPostTile({required this.post});

  final DashboardTopPost post;

  @override
  Widget build(BuildContext context) {
    final image = post.image;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      trailing: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: image == null
            ? const SizedBox(width: 48, height: 48)
            : Image.network(
                image,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const SizedBox(width: 48, height: 48),
              ),
      ),
      title: Text(
        post.title,
        textAlign: TextAlign.right,
        textDirection: typingDirectionOf(post.title),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${DashboardStrings.sold(post.sold)} · ${DashboardStrings.views(post.views)}',
        textAlign: TextAlign.right,
        textDirection: TextDirection.rtl,
      ),
      leading: Text(
        DashboardStrings.money(post.salesAmount),
        textDirection: TextDirection.rtl,
      ),
    );
  }
}
