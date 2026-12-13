import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../app/theme/typography.dart';
import '../engines/visual_interaction_engine.dart';
import '../models/interaction_spec.dart';
import '../painters/shape_painter.dart';

class InteractivePuzzleView extends StatefulWidget {
  const InteractivePuzzleView({
    super.key,
    required this.spec,
    required this.state,
    required this.enabled,
    required this.onChanged,
  });

  final InteractionSpec spec;
  final InteractiveAnswerState state;
  final bool enabled;
  final ValueChanged<InteractiveAnswerState> onChanged;

  @override
  State<InteractivePuzzleView> createState() => _InteractivePuzzleViewState();
}

class _InteractivePuzzleViewState extends State<InteractivePuzzleView> {
  String? _activePickItemId;

  @override
  void didUpdateWidget(covariant InteractivePuzzleView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec != widget.spec) {
      _activePickItemId = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.spec.instruction,
          style: BrainTypography.caption(p.inkSecondary),
        ),
        const SizedBox(height: 12),
        switch (widget.spec.type) {
          InteractionType.selectOne ||
          InteractionType.selectMultiple =>
            _buildSelectionGrid(p),
          InteractionType.reorderSequence => _buildReorderableSequence(p),
          InteractionType.placeIntoTargets => _buildDragTargets(p),
        },
      ],
    );
  }

  Widget _buildSelectionGrid(BrainPalette p) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = widget.spec.items.length <= 2
            ? 2
            : (constraints.maxWidth < 300 ? 2 : widget.spec.items.length.clamp(2, 4));
        const spacing = 10.0;
        final tileWidth =
            ((constraints.maxWidth - spacing * (cols - 1)) / cols)
                .clamp(72.0, 180.0);

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in widget.spec.items)
              _SelectableObjectTile(
                key: ValueKey('interactive_item_${item.id}'),
                item: item,
                width: tileWidth,
                selected: widget.state.selectedIds.contains(item.id),
                enabled: widget.enabled,
                onTap: () {
                  if (!widget.enabled) return;
                  final next = Set<String>.from(widget.state.selectedIds);
                  if (widget.spec.type == InteractionType.selectOne) {
                    next
                      ..clear()
                      ..add(item.id);
                  } else {
                    if (next.contains(item.id)) {
                      next.remove(item.id);
                    } else {
                      next.add(item.id);
                    }
                  }
                  widget.onChanged(widget.state.copyWith(selectedIds: next));
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildReorderableSequence(BrainPalette p) {
    final itemsById = {for (final item in widget.spec.items) item.id: item};
    final orderedIds = widget.state.orderedIds.isEmpty
        ? widget.spec.items.map((e) => e.id).toList()
        : widget.state.orderedIds;

    void swapPositions(int fromIndex, int toIndex) {
      if (!widget.enabled) return;
      if (toIndex < 0 || toIndex >= orderedIds.length || fromIndex == toIndex) {
        return;
      }
      final next = List<String>.from(orderedIds);
      final moved = next.removeAt(fromIndex);
      next.insert(toIndex, moved);
      widget.onChanged(widget.state.copyWith(orderedIds: next));
    }

    return Column(
      children: [
        for (var i = 0; i < orderedIds.length; i++) ...[
          Builder(
            builder: (context) {
              final id = orderedIds[i];
              final item = itemsById[id]!;
              final card = Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: p.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.divider, width: 1.1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: CustomPaint(
                        painter: ShapeElementPainter(
                          element: item.element,
                          palette: p,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: p.inkPrimary,
                            ),
                          ),
                          if (item.sublabel != null)
                            Text(
                              item.sublabel!,
                              style: BrainTypography.caption(p.inkSecondary),
                            ),
                        ],
                      ),
                    ),
                    if (widget.enabled) ...[
                      IconButton(
                        tooltip: 'Move up',
                        visualDensity: VisualDensity.compact,
                        onPressed:
                            i > 0 ? () => swapPositions(i, i - 1) : null,
                        icon: const Icon(Icons.arrow_upward, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Move down',
                        visualDensity: VisualDensity.compact,
                        onPressed: i < orderedIds.length - 1
                            ? () => swapPositions(i, i + 1)
                            : null,
                        icon: const Icon(Icons.arrow_downward, size: 18),
                      ),
                    ],
                  ],
                ),
              );

              if (!widget.enabled) return card;

              return DragTarget<int>(
                onWillAcceptWithDetails: (details) => details.data != i,
                onAcceptWithDetails: (details) =>
                    swapPositions(details.data, i),
                builder: (context, candidateData, _) {
                  final hovered = candidateData.isNotEmpty;
                  return Draggable<int>(
                    data: i,
                    feedback: Material(
                      color: Colors.transparent,
                      child: SizedBox(
                        width: MediaQuery.sizeOf(context).width - 64,
                        child: Opacity(opacity: 0.9, child: card),
                      ),
                    ),
                    childWhenDragging: Opacity(opacity: 0.4, child: card),
                    child: Container(
                      decoration: hovered
                          ? BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.accent, width: 1.5),
                            )
                          : null,
                      child: card,
                    ),
                  );
                },
              );
            },
          ),
          if (i < orderedIds.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildDragTargets(BrainPalette p) {
    final itemsById = {for (final item in widget.spec.items) item.id: item};
    final assignedItemIds = widget.state.targetAssignments.values.toSet();
    final availableItems = widget.spec.items
        .where((item) => !assignedItemIds.contains(item.id))
        .toList();

    void assignToTarget(String targetId, String itemId) {
      if (!widget.enabled) return;
      final next = Map<String, String>.from(widget.state.targetAssignments);
      // Remove item from any previous target
      next.removeWhere((_, value) => value == itemId);
      next[targetId] = itemId;
      setState(() => _activePickItemId = null);
      widget.onChanged(widget.state.copyWith(targetAssignments: next));
    }

    void clearTarget(String targetId) {
      if (!widget.enabled) return;
      final next = Map<String, String>.from(widget.state.targetAssignments)
        ..remove(targetId);
      widget.onChanged(widget.state.copyWith(targetAssignments: next));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Target slots
        for (var i = 0; i < widget.spec.targets.length; i++) ...[
          Builder(
            builder: (context) {
              final target = widget.spec.targets[i];
              final assignedId = widget.state.targetAssignments[target.id];
              final assignedItem =
                  assignedId != null ? itemsById[assignedId] : null;

              return DragTarget<String>(
                onWillAcceptWithDetails: (_) => widget.enabled,
                onAcceptWithDetails: (details) =>
                    assignToTarget(target.id, details.data),
                builder: (context, candidateData, _) {
                  final hovered = candidateData.isNotEmpty;
                  return InkWell(
                    key: ValueKey('interactive_target_${target.id}'),
                    onTap: !widget.enabled
                        ? null
                        : () {
                            if (_activePickItemId != null) {
                              assignToTarget(target.id, _activePickItemId!);
                            } else if (assignedItem != null) {
                              clearTarget(target.id);
                            }
                          },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: hovered
                            ? p.accentSoft
                            : (assignedItem != null
                                ? p.surfaceElevated
                                : p.surface),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: hovered || _activePickItemId != null
                              ? p.accent
                              : p.divider,
                          width: hovered ? 1.8 : 1.1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              target.label,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: p.inkPrimary,
                              ),
                            ),
                          ),
                          if (assignedItem != null) ...[
                            SizedBox(
                              width: 28,
                              height: 28,
                              child: CustomPaint(
                                painter: ShapeElementPainter(
                                  element: assignedItem.element,
                                  palette: p,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              assignedItem.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: p.accent,
                              ),
                            ),
                            if (widget.enabled) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.close, size: 16, color: p.inkMuted),
                            ],
                          ] else
                            Text(
                              _activePickItemId != null
                                  ? 'Tap to place'
                                  : 'Drop or tap',
                              style: BrainTypography.caption(p.inkMuted),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          if (i < widget.spec.targets.length - 1) const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        if (availableItems.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in availableItems)
                _buildDraggableChip(p, item),
            ],
          ),
      ],
    );
  }

  Widget _buildDraggableChip(BrainPalette p, InteractionItem item) {
    final isPicked = _activePickItemId == item.id;
    final chip = InkWell(
      key: ValueKey('interactive_chip_${item.id}'),
      onTap: !widget.enabled
          ? null
          : () {
              setState(() {
                _activePickItemId = isPicked ? null : item.id;
              });
            },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isPicked ? p.accentSoft : p.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isPicked ? p.accent : p.divider,
            width: isPicked ? 1.8 : 1.1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CustomPaint(
                painter: ShapeElementPainter(
                  element: item.element,
                  palette: p,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              item.label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isPicked ? p.accent : p.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );

    if (!widget.enabled) return chip;

    return Draggable<String>(
      data: item.id,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(opacity: 0.9, child: chip),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: chip),
      child: chip,
    );
  }
}

class _SelectableObjectTile extends StatelessWidget {
  const _SelectableObjectTile({
    super.key,
    required this.item,
    required this.width,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final InteractionItem item;
  final double width;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? p.accentSoft : p.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? p.accent : p.divider,
            width: selected ? 1.8 : 1.1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 54,
              width: 54,
              child: CustomPaint(
                painter: ShapeElementPainter(
                  element: item.element,
                  palette: p,
                ),
              ),
            ),
            if (item.label.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? p.accent : p.inkPrimary,
                ),
              ),
            ],
            if (item.sublabel != null) ...[
              const SizedBox(height: 2),
              Text(
                item.sublabel!,
                textAlign: TextAlign.center,
                style: BrainTypography.caption(p.inkSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
