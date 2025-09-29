import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../models/countdown_item.dart';
import '../widgets/color_constants.dart';
import 'countdown_form_screen.dart';

class CountdownDetailScreen extends StatefulWidget {
  final CountdownItem item;
  const CountdownDetailScreen({super.key, required this.item});

  @override
  State<CountdownDetailScreen> createState() => _CountdownDetailScreenState();
}

class _CountdownDetailScreenState extends State<CountdownDetailScreen> {
  late Timer _timer;
  late Duration _timeDifference;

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

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(localizations.eventDetails,
            style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) =>
                      CountdownFormScreen(countdown: widget.item),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _getCardColors(),
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.item.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black38)],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  MaterialLocalizations.of(context)
                      .formatFullDate(_getDisplayDate()),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                if (widget.item.remarks.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    widget.item.remarks,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 40),
                Text(
                  isPast ? localizations.ago : localizations.remaining,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                _buildTimeRow(localizations, days, hours, minutes, seconds),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeRow(AppLocalizations localizations, int days, int hours,
      int minutes, int seconds) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildTimeColumn(days, localizations.days),
        _buildTimeColumn(hours, localizations.hours),
        _buildTimeColumn(minutes, localizations.mins),
        _buildTimeColumn(seconds, localizations.secs),
      ],
    );
  }

  Widget _buildTimeColumn(int time, String label) {
    return Column(
      children: [
        Text(
          '$time',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 56,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [Shadow(blurRadius: 3, color: Colors.black38)],
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}
