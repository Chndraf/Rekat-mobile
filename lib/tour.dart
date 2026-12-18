part of 'main.dart';

/// Anchors are transparent to layout. Repeated rows share a single stop.
extension _GuideAnchor on Widget {
  Widget explain(
    String title,
    String message, {
    bool last = false,
    double radius = 18,
    bool enabled = true,
  }) => _Feature(title, message, last, radius, enabled, this);
}

class _Feature extends StatelessWidget {
  const _Feature(
    this.title,
    this.message,
    this.last,
    this.radius,
    this.enabled,
    this.child,
  );
  final String title, message;
  final bool last;
  final bool enabled;
  final double radius;
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

class _Tour extends StatefulWidget {
  const _Tour({
    required this.storageKey,
    required this.scroll,
    required this.child,
    this.enabled = true,
    this.automatic = false,
    super.key,
  });
  final String storageKey;
  final ScrollController scroll;
  final Widget child;
  final bool enabled, automatic;
  @override
  State<_Tour> createState() => _TourState();
}

typedef _Stop = ({Element element, _Feature feature});

class _TourState extends State<_Tour> {
  final _surface = GlobalKey();
  final _stops = <_Stop>[];
  int _index = 0;
  double _savedOffset = 0;
  Rect? _focus;
  bool get _open => _stops.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _openIfNew();
  }

  @override
  void didUpdateWidget(_Tour oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storageKey != widget.storageKey ||
        oldWidget.enabled != widget.enabled ||
        oldWidget.automatic != widget.automatic) {
      _stops.clear();
      _focus = null;
      _openIfNew();
    }
  }

  void _openIfNew() {
    if (widget.enabled &&
        widget.automatic &&
        preferences.getBool(widget.storageKey) != true) {
      final key = widget.storageKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            widget.enabled &&
            widget.automatic &&
            widget.storageKey == key) {
          start();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rotation, keyboard, system bars and font scaling can change positions.
    MediaQuery.of(context);
    if (_open) _measureAfterLayout();
  }

  void start() {
    if (_open || !widget.enabled) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final titles = <String>{};
    final last = <_Stop>[];
    void collect(Element element) {
      final marker = element.widget;
      if (marker is _Feature && marker.enabled && titles.add(marker.title)) {
        (marker.last ? last : _stops).add((element: element, feature: marker));
      }
      element.visitChildElements(collect);
    }

    _surface.currentContext!.visitChildElements(collect);
    _stops.addAll(last);
    if (!_open) return;
    _savedOffset = widget.scroll.hasClients ? widget.scroll.offset : 0;
    _index = 0;
    _measure();
  }

  void _measureAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _open) _measure();
    });
  }

  void _measure() {
    final target = _stops[_index].element;
    if (!target.mounted) {
      _finish();
      return;
    }
    final surface = _surface.currentContext!.findRenderObject()! as RenderBox;
    final box = target.findRenderObject()! as RenderBox;
    Rect bounds(RenderBox b) =>
        b.localToGlobal(Offset.zero, ancestor: surface) & b.size;
    var area = bounds(box);
    final scrollable = Scrollable.maybeOf(target);
    if (scrollable != null) {
      final viewport = scrollable.context.findRenderObject()! as RenderBox;
      final window = bounds(viewport);
      // Jump only when needed. Both the spotlight and the real control must
      // share the same geometry, even when a form is longer than the screen.
      if (area.top < window.top + 4 || area.bottom > window.bottom - 4) {
        scrollable.position.ensureVisible(box, alignment: .14);
        area = bounds(box);
      }
      area = area.intersect(window);
    }
    // Reserve enough room to read the caption on short screens. For content
    // taller than the viewport, reveal its visible leading portion.
    final safe = MediaQuery.viewPaddingOf(context);
    var next = area.inflate(4).intersect(Offset.zero & surface.size);
    final minSpace = math.min(
      184.0,
      (surface.size.height - safe.vertical) * .50,
    );
    if (next.top - safe.top < minSpace &&
        surface.size.height - safe.bottom - next.bottom < minSpace) {
      final roomBelow = surface.size.height - safe.bottom - minSpace;
      final roomAbove = safe.top + minSpace;
      if (next.center.dy < surface.size.height / 2) {
        next = Rect.fromLTRB(next.left, next.top, next.right, roomBelow);
      } else {
        next = Rect.fromLTRB(next.left, roomAbove, next.right, next.bottom);
      }
    }
    if (next.isEmpty) {
      _finish();
      return;
    }
    setState(() => _focus = next);
  }

  void _move(int delta) {
    if (_index + delta == _stops.length) {
      _finish();
      return;
    }
    _index += delta;
    _measure();
  }

  void _finish() {
    if (!_open) return;
    preferences.setBool(widget.storageKey, true);
    if (widget.scroll.hasClients) {
      final pos = widget.scroll.position;
      pos.jumpTo(_savedOffset.clamp(pos.minScrollExtent, pos.maxScrollExtent));
    }
    setState(() {
      _stops.clear();
      _focus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final focus = _focus;
    return PopScope<Object?>(
      canPop: !_open,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _open) _finish();
      },
      child: Stack(
        key: _surface,
        fit: StackFit.expand,
        children: [
          ExcludeFocus(
            excluding: _open,
            child: ExcludeSemantics(
              excluding: _open,
              child: AbsorbPointer(absorbing: _open, child: widget.child),
            ),
          ),
          if (focus != null) ...[
            const ModalBarrier(dismissible: false, color: Colors.transparent),
            _Spotlight(rect: focus, radius: _stops[_index].feature.radius),
            _Coach(
              feature: _stops[_index].feature,
              rect: focus,
              index: _index,
              total: _stops.length,
              onClose: _finish,
              onBack: () => _move(-1),
              onNext: () => _move(1),
            ),
          ],
        ],
      ),
    );
  }
}

/// Only pixels outside the rounded cutout are filtered. The actual widget
/// remains visible beneath the layer, with no duplicate controls or images.
class _Outside extends CustomClipper<Path> {
  const _Outside(this.hole);
  final RRect hole;
  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(hole);
  @override
  bool shouldReclip(_Outside old) => old.hole != hole;
}

class _Spotlight extends StatelessWidget {
  const _Spotlight({required this.rect, required this.radius});
  final Rect rect;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 290);
    return IgnorePointer(
      child: TweenAnimationBuilder<Rect?>(
        tween: RectTween(begin: rect, end: rect),
        duration: duration,
        curve: Curves.easeInOutCubic,
        builder: (context, value, _) {
          final r = value!;
          return Stack(
            fit: StackFit.expand,
            children: [
              ClipPath(
                clipper: _Outside(
                  RRect.fromRectAndRadius(r, Radius.circular(radius + 4)),
                ),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: const ColoredBox(color: Color(0x96102d46)),
                ),
              ),
              Positioned.fromRect(
                rect: r,
                child: DecoratedBox(
                  key: const ValueKey('tour.focus'),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius + 4),
                    border: Border.all(
                      color: white,
                      width: 2.5,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Coach extends StatelessWidget {
  const _Coach({
    required this.feature,
    required this.rect,
    required this.index,
    required this.total,
    required this.onClose,
    required this.onNext,
    required this.onBack,
  });
  final _Feature feature;
  final Rect rect;
  final int index, total;
  final VoidCallback onClose, onNext, onBack;
  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, c) {
        final above = rect.top - safe.top;
        final below = c.maxHeight - safe.bottom - rect.bottom;
        final placeBelow = below >= above;
        final room = (placeBelow ? below : above) - 30;
        final compact = room < 208 || c.maxWidth < 340;
        final width = math.min(392.0, c.maxWidth - 28);
        final left = ((c.maxWidth - width) / 2);
        final tip = (rect.center.dx - left - 8).clamp(24.0, width - 40);
        final limit = math.min(
          c.maxHeight - safe.vertical - 24,
          math.max(144.0, room),
        );
        final gap = room < 144 ? null : 16.0;
        final end = index == total - 1;
        return Stack(
          children: [
            Positioned(
              left: left,
              width: width,
              top: placeBelow && gap != null
                  ? rect.bottom + gap
                  : !placeBelow && gap == null
                  ? safe.top + 10
                  : null,
              bottom: !placeBelow && gap != null
                  ? c.maxHeight - rect.top + gap
                  : placeBelow && gap == null
                  ? safe.bottom + 10
                  : null,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (gap != null)
                    Positioned(
                      left: tip,
                      top: placeBelow ? -7 : null,
                      bottom: placeBelow ? null : -7,
                      child: Transform.rotate(
                        angle: math.pi / 4,
                        child: const ColoredBox(
                          color: white,
                          child: SizedBox.square(dimension: 16),
                        ),
                      ),
                    ),
                  Container(
                    key: const ValueKey('tour.coach'),
                    constraints: BoxConstraints(
                      maxHeight: math.max(90.0, limit),
                    ),
                    padding: EdgeInsets.fromLTRB(14, compact ? 6 : 16, 14, 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xffeaf8ff), white, white],
                        stops: [0, .48, 1],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x30133552),
                          blurRadius: 20,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: SingleChildScrollView(
                              key: ValueKey(index),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  if (!compact) _RekaPose(index, reduce),
                                  Expanded(
                                    child: Semantics(
                                      liveRegion: true,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        spacing: 5,
                                        children: [
                                          Row(
                                            spacing: 5,
                                            children: [
                                              if (compact)
                                                _RekaPose(
                                                  index,
                                                  reduce,
                                                  size: 30,
                                                )
                                              else
                                                const Icon(
                                                  Icons.auto_awesome_rounded,
                                                  color: Color(0xffee8e37),
                                                  size: 16,
                                                ),
                                              Flexible(
                                                child: Text(
                                                  'Reka  •  ${index + 1} dari $total',
                                                  style: type(12, 700, teal),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            feature.title,
                                            key: const ValueKey('tour.title'),
                                            style: type(20, 700, navy),
                                          ),
                                          Text(
                                            feature.message,
                                            style: type(
                                              14,
                                            ).copyWith(height: 1.38),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            spacing: 4,
                            children: [
                              for (var i = 0; i < total; i++)
                                Expanded(
                                  child: AnimatedContainer(
                                    duration: reduce
                                        ? Duration.zero
                                        : const Duration(milliseconds: 220),
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: i == index
                                          ? blue
                                          : i < index
                                          ? teal
                                          : sky,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              if (!end)
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      key: const ValueKey('tour.skip'),
                                      onPressed: onClose,
                                      child: const FittedBox(
                                        child: Text('Lewati'),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const Spacer(),
                              if (index > 0)
                                IconButton(
                                  tooltip: 'Sebelumnya',
                                  onPressed: onBack,
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: navy,
                                    size: 21,
                                  ),
                                ),
                              FilledButton(
                                key: const ValueKey('tour.next'),
                                onPressed: onNext,
                                style: FilledButton.styleFrom(
                                  backgroundColor: navy,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  minimumSize: const Size(0, 42),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 6,
                                  children: [
                                    Text(
                                      end ? 'Selesai' : 'Lanjut',
                                      style: type(14, 650, white),
                                    ),
                                    Icon(
                                      end
                                          ? Icons.check_rounded
                                          : Icons.arrow_forward_rounded,
                                      size: 18,
                                      color: white,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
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

class _RekaPose extends StatelessWidget {
  const _RekaPose(this.index, this.reduce, {this.size = 84});
  final int index;
  final bool reduce;
  final double size;
  @override
  Widget build(BuildContext context) {
    final pose = [3, 1, 0, 2][index % 4];
    return TweenAnimationBuilder<double>(
      key: ValueKey(pose),
      tween: Tween(begin: reduce ? 1 : .75, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const [sky, cream, peach, lilac][index % 4],
              white,
            ],
          ),
        ),
        child: Image.asset(
          'assets/reka-${poses[pose]}.png',
          excludeFromSemantics: true,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
