import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SpeechAnalysisResultPage extends StatelessWidget {
  const SpeechAnalysisResultPage({required this.result, super.key});

  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    final overallScore = (result['overallScore'] as num?)?.round() ?? 0;
    final deliveryScore = (result['deliveryScore'] as num?)?.round() ?? 0;
    final contentScore = (result['contentScore'] as num?)?.round() ?? 0;
    final confidence = (result['confidenceEstimate'] as num?)?.round() ?? 0;
    final words = (result['words'] as num?)?.toInt() ?? 0;
    final wpm = (result['wordsPerMinute'] as num?)?.toInt() ?? 0;
    final fillerWords = (result['fillerWords'] as num?)?.toInt() ?? 0;
    final paceScore =
        (result['paceScore'] as num?)?.toInt() ?? _paceScoreFromWpm(wpm);
    final toneScore = ((result['toneScore'] as num?)?.toInt() ?? confidence)
        .clamp(0, 100)
        .toInt();
    final pitchScore =
        ((result['pitchScore'] as num?)?.toInt() ?? deliveryScore)
            .clamp(0, 100)
            .toInt();
    final clarityScore =
        ((result['clarityScore'] as num?)?.toInt() ??
                ((deliveryScore + confidence) / 2).round())
            .clamp(0, 100)
            .toInt();
    final structureScore = (result['structureScore'] as num?)?.toInt() ?? 0;
    final coherenceScore = (result['coherenceScore'] as num?)?.toInt() ?? 0;
    final relevanceScore = (result['relevanceScore'] as num?)?.toInt() ?? 0;
    final grammarScore = (result['grammarScore'] as num?)?.toInt() ?? 0;
    final effectivenessScore =
        (result['effectivenessScore'] as num?)?.toInt() ?? 0;
    final topic = (result['topic'] as String?)?.trim() ?? '';
    final transcript = (result['transcript'] as String?) ?? '';
    final detectedFillers = _toDetectedFillers(result['detectedFillers']);
    final strengths = _toStringList(result['strengths']);
    final improvements = _toStringList(result['improvements']);

    return Scaffold(
      appBar: AppBar(title: const Text('Speech Analysis Result')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ScoreCard(
                overallScore: overallScore,
                deliveryScore: deliveryScore,
                contentScore: contentScore,
                confidence: confidence,
              ),
              if (topic.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Session Topic: $topic',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF35536D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                'Session Snapshot',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF123B5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _SnapshotCard(
                      label: 'Words',
                      value: '$words',
                      icon: Icons.notes_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SnapshotCard(
                      label: 'Pace',
                      value: '$wpm WPM',
                      icon: Icons.speed_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SnapshotCard(
                      label: 'Filler',
                      value: '$fillerWords',
                      icon: Icons.hearing_disabled_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Speech Analysis',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF123B5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tone and pitch are transcript-based estimates for now; pace and clarity use delivery metrics.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: const Color(0xFF5A7792)),
              ),
              const SizedBox(height: 10),
              _ReviewMetricList(
                items: [
                  _ReviewMetricItem(
                    label: 'Tone',
                    score: toneScore,
                    icon: Icons.record_voice_over_outlined,
                    description: _toneReview(toneScore),
                  ),
                  _ReviewMetricItem(
                    label: 'Pitch',
                    score: pitchScore,
                    icon: Icons.multitrack_audio_rounded,
                    description: _pitchReview(pitchScore),
                  ),
                  _ReviewMetricItem(
                    label: 'Pace',
                    score: paceScore,
                    icon: Icons.speed_rounded,
                    description: _paceReview(wpm),
                  ),
                  _ReviewMetricItem(
                    label: 'Clarity',
                    score: clarityScore,
                    icon: Icons.hearing_rounded,
                    description: _clarityReview(clarityScore, fillerWords),
                  ),
                ],
              ),
              if (detectedFillers.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  'Detected Fillers (Top ${detectedFillers.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF123B5C),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: detectedFillers.map((entry) {
                    return Chip(
                      avatar: const Icon(Icons.label_outline_rounded, size: 16),
                      label: Text('${entry.term} x${entry.count}'),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'Content Assessment',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF123B5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Evaluation of structure, coherence, relevance, grammar, and effectiveness, with suggestions for improvement.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: const Color(0xFF5A7792)),
              ),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.8,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  _AssessmentMetricCard(
                    label: 'Structure',
                    score: structureScore,
                    icon: Icons.view_agenda_outlined,
                  ),
                  _AssessmentMetricCard(
                    label: 'Coherence',
                    score: coherenceScore,
                    icon: Icons.account_tree_outlined,
                  ),
                  _AssessmentMetricCard(
                    label: 'Relevance',
                    score: relevanceScore,
                    icon: Icons.gps_fixed_rounded,
                  ),
                  _AssessmentMetricCard(
                    label: 'Grammar',
                    score: grammarScore,
                    icon: Icons.spellcheck_rounded,
                  ),
                  _AssessmentMetricCard(
                    label: 'Effectiveness',
                    score: effectivenessScore,
                    icon: Icons.campaign_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Strengths',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF123B5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              _BulletList(items: strengths),
              const SizedBox(height: 16),
              Text(
                'Areas to Improve',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF123B5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              _BulletList(items: improvements),
              const SizedBox(height: 16),
              Text(
                'Transcript',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF123B5C),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFD2E6F9)),
                ),
                child: Text(
                  transcript.trim().isEmpty
                      ? 'No transcript captured.'
                      : transcript,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF35536D),
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/recommendations'),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('View Personalized Feedback'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/progress'),
                  icon: const Icon(Icons.timeline_rounded),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('View Progress Tracking'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.go('/dashboard'),
                  icon: const Icon(Icons.home_rounded),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Back to Dashboard'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.whereType<String>().toList();
    }
    return const [];
  }

  static List<_DetectedFiller> _toDetectedFillers(dynamic value) {
    if (value is! List) {
      return const [];
    }

    final entries = <_DetectedFiller>[];
    for (final item in value) {
      if (item is! Map) {
        continue;
      }
      final map = item.cast<dynamic, dynamic>();
      final term = (map['term'] as String?)?.trim() ?? '';
      final count = (map['count'] as num?)?.toInt() ?? 0;
      if (term.isEmpty || count <= 0) {
        continue;
      }
      entries.add(_DetectedFiller(term: term, count: count));
    }
    return entries;
  }

  static int _paceScoreFromWpm(int wpm) {
    if (wpm >= 110 && wpm <= 160) {
      return 95;
    }
    if (wpm >= 90 && wpm <= 180) {
      return 80;
    }
    if (wpm >= 70 && wpm <= 200) {
      return 65;
    }
    return wpm == 0 ? 0 : 50;
  }

  static String _toneReview(int score) {
    if (score >= 80) {
      return 'Your tone reads as confident and focused.';
    }
    if (score >= 60) {
      return 'Tone is understandable; use stronger opening and closing lines.';
    }
    return 'Tone needs more confidence and clearer intent.';
  }

  static String _pitchReview(int score) {
    if (score >= 80) {
      return 'Good emphasis cues and variation across sentences.';
    }
    if (score >= 60) {
      return 'Add more emphasis on key words and pause before major ideas.';
    }
    return 'Pitch expression is limited; practice rising and falling emphasis.';
  }

  static String _paceReview(int wpm) {
    if (wpm == 0) {
      return 'No pace detected because no words were captured.';
    }
    if (wpm < 110) {
      return 'Pace is slow; speak slightly faster to keep engagement.';
    }
    if (wpm > 160) {
      return 'Pace is fast; slow down so words stay clear.';
    }
    return 'Pace is within the target speaking range.';
  }

  static String _clarityReview(int score, int fillerWords) {
    if (score >= 80) {
      return 'Clear phrasing with controlled pace and few distractions.';
    }
    if (fillerWords > 2) {
      return 'Reduce filler words and use silent pauses for clearer delivery.';
    }
    return 'Use shorter complete sentences to improve clarity.';
  }
}

class _DetectedFiller {
  const _DetectedFiller({required this.term, required this.count});

  final String term;
  final int count;
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.overallScore,
    required this.deliveryScore,
    required this.contentScore,
    required this.confidence,
  });

  final int overallScore;
  final int deliveryScore;
  final int contentScore;
  final int confidence;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1F86D8), Color(0xFF52ACEF)],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overall Score',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$overallScore / 100',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ScoreMetric(label: 'Delivery', value: '$deliveryScore'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreMetric(label: 'Content', value: '$contentScore'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreMetric(label: 'Confidence', value: '$confidence%'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreMetric extends StatelessWidget {
  const _ScoreMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewMetricItem {
  const _ReviewMetricItem({
    required this.label,
    required this.score,
    required this.icon,
    required this.description,
  });

  final String label;
  final int score;
  final IconData icon;
  final String description;
}

class _ReviewMetricList extends StatelessWidget {
  const _ReviewMetricList({required this.items});

  final List<_ReviewMetricItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ReviewMetricCard(item: item),
        );
      }).toList(),
    );
  }
}

class _ReviewMetricCard extends StatelessWidget {
  const _ReviewMetricCard({required this.item});

  final _ReviewMetricItem item;

  @override
  Widget build(BuildContext context) {
    final progress = (item.score.clamp(0, 100)) / 100;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0E4F8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F3FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 20, color: const Color(0xFF1A6FAF)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: const Color(0xFF123B5C),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${item.score} / 100',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF1A6FAF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress.toDouble(),
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE7F1FA),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF2A8BDC),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF4F6E88),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SnapshotCard extends StatelessWidget {
  const _SnapshotCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0E4F8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF1A6FAF)),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF5A7792)),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF133B5C),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AssessmentMetricCard extends StatelessWidget {
  const _AssessmentMetricCard({
    required this.label,
    required this.score,
    required this.icon,
  });

  final String label;
  final int score;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD0E4F8)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F3FE),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: const Color(0xFF1A6FAF)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF5A7792),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$score / 100',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF133B5C),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(
        'No items yet.',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF58758F)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6, right: 8),
                child: Icon(Icons.circle, size: 7, color: Color(0xFF2A77B5)),
              ),
              Expanded(
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF35536D),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
