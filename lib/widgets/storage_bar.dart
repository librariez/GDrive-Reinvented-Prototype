import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../mockfile/app_state.dart';
import '../theme/app_theme.dart';

class StorageBar extends StatelessWidget {
  const StorageBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.lightTheme;
    final scheme = theme.colorScheme;
    final state = context.watch<AppState>();
    final maxMb = state.maxStorageMb <= 0 ? 1 : state.maxStorageMb;
    final usedMb = state.usedStorageMb.clamp(0, maxMb).toDouble();
    final remainingMb = (maxMb - usedMb).clamp(0, maxMb).toDouble();

    final chartData = [
      Data(units: usedMb, color: scheme.secondary),
      Data(units: remainingMb, color: scheme.surfaceContainer),
    ];

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${remainingMb.round()} Mb left',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 12,
            child: HorizontalBarChart(
              data: chartData,
              dividerColor: scheme.outline,
              dividerWidth: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class HorizontalBarChart extends StatelessWidget {
  final List<Data> data;
  final double dividerWidth;
  final Color? dividerColor;

  const HorizontalBarChart({
    super.key,
    required this.data,
    this.dividerWidth = 2.0,
    this.dividerColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeItems = data.where((d) => d.units > 0).toList();
    if (activeItems.isEmpty) {
      return const SizedBox.shrink();
    }

    final lineColor =
        dividerColor ?? Theme.of(context).colorScheme.onSurfaceVariant;
    final children = <Widget>[];

    for (var i = 0; i < activeItems.length; i++) {
      final item = activeItems[i];
      children.add(
        Expanded(
          flex: item.units.round().clamp(1, 1 << 30),
          child: ColoredBox(color: item.color),
        ),
      );
      if (i < activeItems.length - 1 && dividerWidth > 0) {
        children.add(
          Container(
            width: dividerWidth,
            height: double.infinity,
            color: lineColor,
          ),
        );
      }
    }

    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(100)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class Data {
  final double units;
  final Color color;

  Data({required this.units, required this.color});
}