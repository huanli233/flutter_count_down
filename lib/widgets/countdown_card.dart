import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../models/countdown_item.dart';
import '../providers/countdown_provider.dart';
import '../screens/countdown_detail_screen.dart';
import 'color_constants.dart';

class CountdownCard extends ConsumerStatefulWidget {
  final CountdownItem item;
  final bool isListView;

  const CountdownCard({super.key, required this.item, this.isListView = false});

  @override
  ConsumerState<CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends ConsumerState<CountdownCard> {
  late Timer _timer;
  late Duration _timeDifference;
  static const _cardBorderRadius = 16.0;

  @override
  void initState() {
    super.initState();
    _updateTimeDifference();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTimeDifference();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  DateTime _getDisplayDate() {
    if (widget.item.recurrence == Recurrence.none) {
      return widget.item.date;
    }

    DateTime now = DateTime.now();
    DateTime nextDate = widget.item.date;

    if (nextDate.isBefore(now)) {
      switch (widget.item.recurrence) {
        case Recurrence.weekly:
          nextDate = nextDate.add(
              Duration(days: 7 * (now.difference(nextDate).inDays ~/ 7 + 1)));
          break;
        case Recurrence.monthly:
          int months =
              (now.year - nextDate.year) * 12 + now.month - nextDate.month;
          if (now.day > nextDate.day ||
              (now.day == nextDate.day &&
                  now.hour * 60 + now.minute >
                      nextDate.hour * 60 + nextDate.minute)) {
            months++;
          }
          nextDate = DateTime(
              widget.item.date.year,
              widget.item.date.month + months,
              widget.item.date.day,
              widget.item.date.hour,
              widget.item.date.minute);
          while (nextDate.isBefore(now)) {
            nextDate = DateTime(nextDate.year, nextDate.month + 1, nextDate.day,
                nextDate.hour, nextDate.minute);
          }
          break;
        case Recurrence.yearly:
          nextDate = DateTime(now.year, nextDate.month, nextDate.day,
              nextDate.hour, nextDate.minute);
          if (nextDate.isBefore(now)) {
            nextDate = DateTime(nextDate.year + 1, nextDate.month, nextDate.day,
                nextDate.hour, nextDate.minute);
          }
          break;
        case Recurrence.none:
          break;
      }
    }
    return nextDate;
  }

  void _updateTimeDifference() {
    if (mounted) {
      setState(() {
        _timeDifference = _getDisplayDate().difference(DateTime.now());
      });
    }
  }

  List<Color> _getCardColors() {
    if (widget.item.customColorValue != null) {
      final baseColor = Color(widget.item.customColorValue!);
      return [baseColor, Color.lerp(baseColor, Colors.black, 0.3)!];
    }
    return gradientColors[widget.item.colorIndex % gradientColors.length];
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final bool isPast =
        _timeDifference.isNegative && widget.item.recurrence == Recurrence.none;
    final duration = isPast ? -_timeDifference : _timeDifference;

    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    final currentColors = _getCardColors();

    double ringProgress = 0.0;
    if (widget.item.showRing && !isPast) {
      final ringTotalDuration = Duration(days: widget.item.ringDurationDays);
      if (_timeDifference < ringTotalDuration &&
          _timeDifference.inMilliseconds > 0) {
        ringProgress =
            _timeDifference.inMilliseconds / ringTotalDuration.inMilliseconds;
      }
    }

    final cardContent = Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_cardBorderRadius)),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: currentColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: widget.isListView
              ? _buildListContent(
                  localizations, days, hours, minutes, seconds, isPast)
              : _buildGridContent(
                  localizations, days, hours, minutes, seconds, isPast),
        ),
      ),
    );

    return CustomPaint(
      foregroundPainter: ringProgress > 0
          ? _RingPainter(
              progress: ringProgress,
              color: currentColors.last,
              borderRadius: _cardBorderRadius,
            )
          : null,
      child: Dismissible(
        key: ValueKey(widget.item.id),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          ref
              .read(countdownListProvider.notifier)
              .removeCountdown(widget.item.id);
        },
        background: Container(
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.8),
            borderRadius: BorderRadius.circular(_cardBorderRadius),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white, size: 30),
        ),
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CountdownDetailScreen(item: widget.item),
              ),
            );
          },
          child: cardContent,
        ),
      ),
    );
  }

  Widget _buildGridContent(AppLocalizations localizations, int days, int hours,
      int minutes, int seconds, bool isPast) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.item.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [Shadow(blurRadius: 2, color: Colors.black26)],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.item.remarks.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.item.remarks,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.9),
                shadows: const [Shadow(blurRadius: 1, color: Colors.black26)],
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            isPast ? localizations.ago : localizations.remaining,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 8),
          _buildTimeColumn(days, localizations.days, fontSize: 24),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimeColumn(hours, localizations.hours, fontSize: 24),
              _buildTimeColumn(minutes, localizations.mins, fontSize: 24),
              _buildTimeColumn(seconds, localizations.secs, fontSize: 24),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListContent(AppLocalizations localizations, int days, int hours,
      int minutes, int seconds, bool isPast) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.item.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 2, color: Colors.black26)],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  isPast ? localizations.ago : localizations.remaining,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                if (widget.item.category.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Chip(
                    label: Text(widget.item.category,
                        style: const TextStyle(fontSize: 10)),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                ]
              ],
            )),
        Expanded(
          flex: 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildTimeColumn(days, localizations.days, fontSize: 20),
              const SizedBox(width: 8),
              _buildTimeColumn(hours, localizations.hours, fontSize: 20),
              const SizedBox(width: 8),
              _buildTimeColumn(minutes, localizations.mins, fontSize: 20),
              const SizedBox(width: 8),
              _buildTimeColumn(seconds, localizations.secs, fontSize: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeColumn(int time, String label, {double fontSize = 28}) {
    return Column(
      children: [
        Text(
          '$time',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: const [Shadow(blurRadius: 2, color: Colors.black26)],
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double borderRadius;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.borderRadius,
    this.strokeWidth = 3.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.9)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final RRect rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rRect);

    final PathMetric pathMetric = path.computeMetrics().first;
    final Path extractPath =
        pathMetric.extractPath(0.0, pathMetric.length * progress);

    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
