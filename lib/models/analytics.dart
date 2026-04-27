class KpiCard {
  final String label;
  final String value;
  final String? delta;
  final String tone;

  KpiCard({required this.label, required this.value, this.delta, required this.tone});

  factory KpiCard.fromJson(Map<String, dynamic> json) => KpiCard(
        label: json['label'] as String? ?? '',
        value: json['value']?.toString() ?? '',
        delta: json['delta'] as String?,
        tone: json['tone'] as String? ?? 'neutral',
      );
}

class TrendSeries {
  final String key;
  final String label;
  final String color;

  TrendSeries({required this.key, required this.label, required this.color});

  factory TrendSeries.fromJson(Map<String, dynamic> json) => TrendSeries(
        key: json['key'] as String? ?? '',
        label: json['label'] as String? ?? '',
        color: json['color'] as String? ?? '#6366F1',
      );
}

class TrendPoint {
  final String period;
  final Map<String, num> values;

  TrendPoint({required this.period, required this.values});

  factory TrendPoint.fromJson(Map<String, dynamic> json) {
    final raw = (json['values'] as Map?) ?? {};
    return TrendPoint(
      period: json['period'] as String? ?? '',
      values: raw.map((k, v) => MapEntry(k.toString(), (v as num?) ?? 0)),
    );
  }
}

class TrendChart {
  final String period;
  final List<TrendSeries> series;
  final List<TrendPoint> points;

  TrendChart({required this.period, required this.series, required this.points});

  factory TrendChart.fromJson(Map<String, dynamic> json) => TrendChart(
        period: json['period'] as String? ?? 'week',
        series: ((json['series'] as List?) ?? [])
            .map((e) => TrendSeries.fromJson(e as Map<String, dynamic>))
            .toList(),
        points: ((json['points'] as List?) ?? [])
            .map((e) => TrendPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TopicBar {
  final String topic;
  final num avgPercent;
  final int submissions;

  TopicBar({required this.topic, required this.avgPercent, required this.submissions});

  factory TopicBar.fromJson(Map<String, dynamic> json) => TopicBar(
        topic: json['topic'] as String? ?? '',
        avgPercent: (json['avg_percent'] as num?) ?? 0,
        submissions: (json['submissions'] as num?)?.toInt() ?? 0,
      );
}

class AtRiskStudent {
  final String userId;
  final String? fullName;
  final String? groupName;
  final List<String> reasons;

  AtRiskStudent({
    required this.userId,
    this.fullName,
    this.groupName,
    required this.reasons,
  });

  factory AtRiskStudent.fromJson(Map<String, dynamic> json) => AtRiskStudent(
        userId: json['user_id'] as String,
        fullName: json['full_name'] as String?,
        groupName: json['group_name'] as String?,
        reasons: (json['reasons'] as List?)?.cast<String>() ?? const [],
      );
}

class AdminStats {
  final String? groupId;
  final List<KpiCard> kpis;
  final TrendChart trend;
  final List<TopicBar> topics;
  final List<AtRiskStudent> atRisk;

  AdminStats({
    this.groupId,
    required this.kpis,
    required this.trend,
    required this.topics,
    required this.atRisk,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) => AdminStats(
        groupId: json['group_id'] as String?,
        kpis: ((json['kpis'] as List?) ?? [])
            .map((e) => KpiCard.fromJson(e as Map<String, dynamic>))
            .toList(),
        trend: TrendChart.fromJson(json['trend'] as Map<String, dynamic>? ?? {}),
        topics: ((json['topics'] as List?) ?? [])
            .map((e) => TopicBar.fromJson(e as Map<String, dynamic>))
            .toList(),
        atRisk: ((json['at_risk'] as List?) ?? [])
            .map((e) => AtRiskStudent.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
