import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/providers.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(questionsProvider);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Haftalık analiz')),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Analiz yüklenemedi: $error')),
        data: (questions) {
          final cutoff = DateTime.now().subtract(Duration(days: _days));
          final recent = questions
              .where((question) => question.createdAt.isAfter(cutoff))
              .toList();
          final reasons = <String, int>{};
          final areas = <String, int>{};
          for (final question in recent) {
            reasons.update(question.errorReason, (count) => count + 1,
                ifAbsent: () => 1);
            final area = '${question.subject} · ${question.topic}';
            areas.update(area, (count) => count + 1, ifAbsent: () => 1);
          }
          final sortedAreas = areas.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final topAreas = sortedAreas.take(5).toList();
          final leading = topAreas.isEmpty ? null : topAreas.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 7, label: Text('Son 7 gün')),
                  ButtonSegment(value: 30, label: Text('Son 30 gün')),
                ],
                selected: {_days},
                onSelectionChanged: (value) =>
                    setState(() => _days = value.first),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kaydedilen hata',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text('${recent.length}',
                                style: Theme.of(context).textTheme.displaySmall),
                            Text('Son $_days günde'),
                          ],
                        ),
                      ),
                      Icon(Icons.auto_graph_rounded,
                          size: 48, color: colors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text('Hata sebebi dağılımı',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: recent.isEmpty
                      ? const SizedBox(
                          height: 100,
                          child: Center(child: Text('Bu aralıkta hata kaydı yok.')),
                        )
                      : Column(
                          children: [
                            SizedBox(
                              height: 210,
                              child: PieChart(
                                PieChartData(
                                  centerSpaceRadius: 38,
                                  sectionsSpace: 3,
                                  sections: reasons.entries
                                      .toList()
                                      .asMap()
                                      .entries
                                      .map((entry) {
                                    final palette = [
                                      colors.primary,
                                      colors.secondary,
                                      const Color(0xFF8196F5),
                                      const Color(0xFFFF7A85),
                                      const Color(0xFF49B6C8),
                                    ];
                                    final total = recent.length;
                                    final portion = entry.value.value / total;
                                    return PieChartSectionData(
                                      value: entry.value.value.toDouble(),
                                      color: palette[entry.key % palette.length],
                                      radius: 68,
                                      title: '${(portion * 100).round()}%',
                                      titleStyle: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...reasons.entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(child: Text(entry.key)),
                                    Text(
                                      '${(entry.value * 100 / recent.length).round()}%  ·  ${entry.value}',
                                      style:
                                          Theme.of(context).textTheme.labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 22),
              Text('En çok hata yapılan alanlar',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (topAreas.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('Öncelik alanı için henüz yeterli veri yok.'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var index = 0; index < topAreas.length; index++)
                        ListTile(
                          leading: CircleAvatar(child: Text('${index + 1}')),
                          title: Text(topAreas[index].key),
                          trailing: Text('${topAreas[index].value} hata'),
                        ),
                    ],
                  ),
                ),
              if (topAreas.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 18, 18, 12),
                    child: SizedBox(
                      height: 210,
                      child: BarChart(
                        BarChartData(
                          maxY: (topAreas.first.value + 1).toDouble(),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 36,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index < 0 || index >= topAreas.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final subject =
                                      topAreas[index].key.split(' · ').first;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      subject.length > 8
                                          ? '${subject.substring(0, 7)}…'
                                          : subject,
                                      style:
                                          Theme.of(context).textTheme.labelSmall,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            for (var index = 0;
                                index < topAreas.length;
                                index++)
                              BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: topAreas[index].value.toDouble(),
                                    color: colors.primary,
                                    width: 24,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (leading != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: colors.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.center_focus_strong, color: colors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('En kritik odak alanın',
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text('${leading.key}: ${leading.value} hata. '
                                  'Bu konuda kısa bir tekrar ve yeni nesil soru çözümü planla.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                'Veri aralığı: ${DateFormat('d MMM', 'tr_TR').format(cutoff)} – bugün',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
