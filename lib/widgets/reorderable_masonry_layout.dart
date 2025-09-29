import 'package:flutter/material.dart';
import 'dart:developer' as developer;

typedef OnReorder = void Function(int oldIndex, int newIndex);

class ReorderableMasonryLayout extends StatefulWidget {
  final List<Widget> children;
  final OnReorder onReorder;
  final int crossAxisCount;
  final double mainAxisSpacing;
  final double crossAxisSpacing;
  final EdgeInsets padding;

  const ReorderableMasonryLayout({
    super.key,
    required this.children,
    required this.onReorder,
    this.crossAxisCount = 2,
    this.mainAxisSpacing = 8.0,
    this.crossAxisSpacing = 8.0,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<ReorderableMasonryLayout> createState() =>
      _ReorderableMasonryLayoutState();
}

class _ReorderableMasonryLayoutState extends State<ReorderableMasonryLayout> {
  int? _draggingIndex;
  int _dropColumnIndex = -1;
  int _dropItemIndex = -1;
  late List<GlobalKey> _columnKeys;
  late List<List<int>> _childIndices;

  @override
  void initState() {
    super.initState();
    _columnKeys = List.generate(widget.crossAxisCount, (_) => GlobalKey());
  }

  void _calculateColumns(List<Widget> children) {
    _childIndices = List.generate(widget.crossAxisCount, (_) => <int>[]);
    for (int i = 0; i < children.length; i++) {
      final columnIndex = i % widget.crossAxisCount;
      _childIndices[columnIndex].add(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    _calculateColumns(widget.children);

    return DragTarget<int>(
      onWillAccept: (data) => true,
      onMove: (details) {
        final RenderBox? dropZone = context.findRenderObject() as RenderBox?;
        if (dropZone == null) return;
        final position = dropZone.globalToLocal(details.offset);

        int targetColumn = -1;
        int targetIndex = -1;

        for (int i = 0; i < widget.crossAxisCount; i++) {
          final RenderBox? columnBox =
              _columnKeys[i].currentContext?.findRenderObject() as RenderBox?;
          if (columnBox != null) {
            final translatedPosition = dropZone.globalToLocal(
              (columnBox.localToGlobal(Offset.zero)),
            );
            final columnBounds = Rect.fromLTWH(
              translatedPosition.dx,
              0, // Use 0 for top of the dropzone
              columnBox.size.width,
              dropZone.size.height, // Use full height of the dropzone
            );
            if (columnBounds.contains(position)) {
              targetColumn = i;
              break;
            }
          }
        }

        if (targetColumn != -1) {
          final columnChildrenIndices = _childIndices[targetColumn];
          double y = position.dy;
          double currentHeight = widget.padding.top;

          final RenderBox? columnBox = _columnKeys[targetColumn]
              .currentContext
              ?.findRenderObject() as RenderBox?;
          if (columnBox != null) {
            final columnPositionInDropZone =
                dropZone.globalToLocal(columnBox.localToGlobal(Offset.zero));
            y -= columnPositionInDropZone.dy;
          }

          for (int i = 0; i < columnChildrenIndices.length; i++) {
            final childWidget = widget.children[columnChildrenIndices[i]];
            final key = childWidget.key;
            RenderBox? box;

            // This part is inherently problematic without GlobalKeys for each item.
            // We'll rely on a hardcoded height and check the logs.
            // If your cards have variable heights, this is a likely source of error.
            final itemHeight = 150.0; // Assuming a fixed height for debugging.
            if (y < currentHeight + itemHeight / 2) {
              targetIndex = i;
              break;
            }
            currentHeight += itemHeight + widget.mainAxisSpacing;
          }

          if (targetIndex == -1 && columnChildrenIndices.isNotEmpty) {
            targetIndex = columnChildrenIndices.length;
          } else if (columnChildrenIndices.isEmpty) {
            targetIndex = 0;
          }
        }

        if (_dropColumnIndex != targetColumn || _dropItemIndex != targetIndex) {
          developer.log(
              'DEBUG onMove: Hovering over column -> $targetColumn, item -> $targetIndex');
          setState(() {
            _dropColumnIndex = targetColumn;
            _dropItemIndex = targetIndex;
          });
        }
      },
      onLeave: (data) {
        setState(() {
          _dropColumnIndex = -1;
          _dropItemIndex = -1;
        });
      },
      onAccept: (data) {
        developer.log(
            'DEBUG onAccept: Drop detected! Current drop target is col=$_dropColumnIndex, item=$_dropItemIndex');
        if (_draggingIndex != null &&
            _dropColumnIndex != -1 &&
            _dropItemIndex != -1) {
          final int oldIndex = _draggingIndex!;
          int newIndex;

          final List<int> targetColumnIndices = _childIndices[_dropColumnIndex];

          if (_dropItemIndex < targetColumnIndices.length) {
            newIndex = targetColumnIndices[_dropItemIndex];
          } else {
            newIndex = widget.children.length;
          }

          developer.log(
              'DEBUG onAccept: Calculated indices: oldIndex=$oldIndex, newIndex=$newIndex. Calling onReorder...');
          if (oldIndex != newIndex) {
            widget.onReorder(oldIndex, newIndex);
          }
        }
        setState(() {
          _draggingIndex = null;
          _dropColumnIndex = -1;
          _dropItemIndex = -1;
        });
      },
      builder: (context, candidateData, rejectedData) {
        List<List<Widget>> columns =
            List.generate(widget.crossAxisCount, (_) => []);
        _calculateColumns(widget.children);

        for (int i = 0; i < widget.crossAxisCount; i++) {
          for (int index in _childIndices[i]) {
            if (_draggingIndex == index) continue;
            columns[i].add(widget.children[index]);
          }
        }

        if (_draggingIndex != null &&
            _dropColumnIndex != -1 &&
            _dropItemIndex != -1) {
          final placeholder = SizedBox(
            height: 150.0,
            child: Container(
              margin: EdgeInsets.only(bottom: widget.mainAxisSpacing),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
          if (_dropItemIndex < columns[_dropColumnIndex].length) {
            columns[_dropColumnIndex].insert(_dropItemIndex, placeholder);
          } else {
            columns[_dropColumnIndex].add(placeholder);
          }
        }

        return Padding(
          padding: widget.padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(widget.crossAxisCount, (columnIndex) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: widget.crossAxisSpacing / 2),
                  child: Column(
                    key: _columnKeys[columnIndex],
                    children: columns[columnIndex].map((child) {
                      if (child is SizedBox) return child;

                      int originalIndex = widget.children.indexOf(child);
                      if (originalIndex == -1) return const SizedBox.shrink();

                      return Draggable<int>(
                        data: originalIndex,
                        feedback: Material(
                          elevation: 8.0,
                          color: Colors.transparent,
                          child: Opacity(opacity: 0.8, child: child),
                        ),
                        childWhenDragging: Opacity(opacity: 0.4, child: child),
                        onDragStarted: () {
                          developer.log(
                              'DEBUG onDragStarted: Dragging item with original index: $originalIndex');
                          setState(() {
                            _draggingIndex = originalIndex;
                          });
                        },
                        onDragEnd: (details) {
                          if (!details.wasAccepted) {
                            setState(() {
                              _draggingIndex = null;
                              _dropColumnIndex = -1;
                              _dropItemIndex = -1;
                            });
                          }
                        },
                        child: Padding(
                          padding:
                              EdgeInsets.only(bottom: widget.mainAxisSpacing),
                          child: child,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
