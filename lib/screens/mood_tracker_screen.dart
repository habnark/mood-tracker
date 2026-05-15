import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mood_tracker/constant/mood_model.dart';
import 'package:mood_tracker/constant/theme.dart';

import 'mood_face_painter.dart';

// ════════════════════════════════════════════════════════════════════════════
// MoodTrackerScreen
// ════════════════════════════════════════════════════════════════════════════
class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen>
    with TickerProviderStateMixin {

  // ── state ────────────────────────────────────────────────────────────────
  final List<MoodEntry> _entries = [];
  MoodType _selected = MoodType.neutral;

  // picker pulse
  late final AnimationController _pulseCtrl;
  late final Animation<double>   _pulseAnim;

  // per-card bounce
  final Map<String, AnimationController> _cardCtrl = {};
  final Map<String, Animation<double>>   _cardAnim = {};

  // ── lifecycle ────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 950))
      ..repeat(reverse: true);
    _pulseAnim = Tween(begin: 1.0, end: 1.055).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    for (final c in _cardCtrl.values) c.dispose();
    super.dispose();
  }

  // ── actions ──────────────────────────────────────────────────────────────
  void _log() {
    final entry = MoodEntry(mood: _selected, timestamp: DateTime.now());
    final ctrl  = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 580));
    _cardCtrl[entry.id] = ctrl;
    _cardAnim[entry.id] = Tween(begin: 1.0, end: 1.0).animate(ctrl);

    setState(() {
      _entries.insert(0, entry);
      if (_entries.length > 7) {
        final old = _entries.removeLast();
        _cardCtrl[old.id]?.dispose();
        _cardCtrl.remove(old.id);
        _cardAnim.remove(old.id);
      }
    });
  }

  void _bounce(String id) {
    final ctrl = _cardCtrl[id];
    if (ctrl == null) return;
    _cardAnim[id] = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.20)
              .chain(CurveTween(curve: Curves.easeOut)), weight: 35),
      TweenSequenceItem(
          tween: Tween(begin: 1.20, end: 0.93)
              .chain(CurveTween(curve: Curves.easeIn)),  weight: 30),
      TweenSequenceItem(
          tween: Tween(begin: 0.93, end: 1.0)
              .chain(CurveTween(curve: Curves.elasticOut)), weight: 35),
    ]).animate(ctrl);
    ctrl.forward(from: 0);
    setState(() {});
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final pad = Responsive.hPad(context);
    final mxW = Responsive.maxWidth(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: mxW),
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                      horizontal: pad, vertical: 28),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _Header(entries: _entries),
                      const SizedBox(height: 24),
                      _MoodPicker(
                        selected:  _selected,
                        pulseAnim: _pulseAnim,
                        onSelect:  (m) => setState(() => _selected = m),
                      ),
                      const SizedBox(height: 14),
                      _LogButton(
                        selected: _selected,
                        onTap:    _log,
                      ),
                      const SizedBox(height: 32),
                      _TimelineSection(
                        entries:  _entries,
                        cardCtrl: _cardCtrl,
                        cardAnim: _cardAnim,
                        onTap:    _bounce,
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _Header
// ════════════════════════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  final List<MoodEntry> entries;
  const _Header({required this.entries});

  String _greeting(int h) {
    if (h < 12) return 'Good Morning ☀️';
    if (h < 17) return 'Good Afternoon 🌤';
    return 'Good Evening 🌙';
  }

  @override
  Widget build(BuildContext context) {
    final now  = DateTime.now();
    final date = DateFormat('EEEE, MMMM d · yyyy').format(now);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // greeting + date
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(now.hour),
                  style: AppText.display(
                    Responsive.isDesktop(context) ? 28 : 23,
                    FontWeight.w800, AppColors.textPrimary)),
              const SizedBox(height: 5),
              Text(date,
                  style: AppText.body(
                    13, FontWeight.w400, AppColors.textSecondary)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // live badge + entry count
        _LiveBadge(count: entries.length),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  final int count;
  const _LiveBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: surfaceCard(
        color: AppColors.surfaceUp,
        radius: 30,
        borderColor: AppColors.border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Dot(),
          const SizedBox(width: 6),
          Text('$count / 7',
              style: AppText.mono(
                  11, FontWeight.w600, AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 7, height: 7,
        decoration: const BoxDecoration(
          color: AppColors.green, shape: BoxShape.circle),
      );
}

// ════════════════════════════════════════════════════════════════════════════
// _MoodPicker  — overflow-proof via LayoutBuilder
// ════════════════════════════════════════════════════════════════════════════
class _MoodPicker extends StatelessWidget {
  final MoodType              selected;
  final Animation<double>     pulseAnim;
  final ValueChanged<MoodType> onSelect;

  const _MoodPicker({
    required this.selected,
    required this.pulseAnim,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      decoration: surfaceCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // section label
          Row(children: [
            Container(
              width: 3, height: 13,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 8),
            Text('HOW ARE YOU FEELING?',
                style: AppText.mono(
                    10, FontWeight.w600, AppColors.textSecondary)),
          ]),
          const SizedBox(height: 18),

          // ── overflow fix: LayoutBuilder ─────────────────────────────
          LayoutBuilder(builder: (ctx, bc) {
            const gaps   = 4; // 4 gaps for 5 items
            const gapW   = 8.0;
            final itemW  = (bc.maxWidth - gapW * gaps) / 5;

            return Row(
              children: MoodType.values.map((mood) {
                final isFirst = mood == MoodType.values.first;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isFirst) const SizedBox(width: gapW),
                    _MoodItem(
                      mood:      mood,
                      itemW:     itemW,
                      selected:  selected,
                      pulseAnim: pulseAnim,
                      onTap:     () => onSelect(mood),
                    ),
                  ],
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
class _MoodItem extends StatelessWidget {
  final MoodType          mood;
  final double            itemW;
  final MoodType          selected;
  final Animation<double> pulseAnim;
  final VoidCallback      onTap;

  const _MoodItem({
    required this.mood,
    required this.itemW,
    required this.selected,
    required this.pulseAnim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = mood == selected;
    final mc         = MoodMeta.color(mood);
    // face grows with item width, clamped for sanity
    final faceSize   = (itemW * 0.60).clamp(32.0, 58.0);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: pulseAnim,
        builder: (_, child) => Transform.scale(
          scale: isSelected ? pulseAnim.value : 1.0,
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width:   itemW,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? mc.withOpacity(0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? mc.withOpacity(0.55)
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: faceSize, height: faceSize,
                child: CustomPaint(
                  painter: MoodFacePainter(
                    mood:  mood,
                    color: isSelected ? mc : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                MoodMeta.label(mood),
                style: AppText.body(
                  // shrink label font on very narrow items
                  itemW < 60 ? 9 : 10,
                  isSelected ? FontWeight.w700 : FontWeight.w500,
                  isSelected ? mc : AppColors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _LogButton
// ════════════════════════════════════════════════════════════════════════════
class _LogButton extends StatelessWidget {
  final MoodType   selected;
  final VoidCallback onTap;
  const _LogButton({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mc = MoodMeta.color(selected);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [mc, Color.lerp(mc, Colors.black, 0.28)!],
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:      mc.withOpacity(0.38),
            blurRadius: 22,
            offset:     const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap:         onTap,
          borderRadius:  BorderRadius.circular(16),
          splashColor:   Colors.white.withOpacity(0.10),
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 26, height: 26,
                  child: CustomPaint(
                    painter: MoodFacePainter(
                      mood: selected, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Log  ${MoodMeta.label(selected)}  Mood',
                  style: AppText.body(
                      15, FontWeight.w700, Colors.white, ls: 0.15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _TimelineSection
// ════════════════════════════════════════════════════════════════════════════
class _TimelineSection extends StatelessWidget {
  final List<MoodEntry>                  entries;
  final Map<String, AnimationController> cardCtrl;
  final Map<String, Animation<double>>   cardAnim;
  final ValueChanged<String>             onTap;

  const _TimelineSection({
    required this.entries,
    required this.cardCtrl,
    required this.cardAnim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return _EmptyState();

    // card width scales with screen
    final w         = MediaQuery.of(context).size.width;
    final cardW     = w >= 600 ? 128.0 : 112.0;
    final cardH     = w >= 600 ? 172.0 : 152.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── header row ──────────────────────────────────────────────
        Row(children: [
          Text('Recent Entries',
              style: AppText.display(
                  17, FontWeight.w700, AppColors.textPrimary)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: surfaceCard(
              color: AppColors.surfaceUp, radius: 20,
              borderColor: AppColors.border),
            child: Text('${entries.length} of 7',
                style: AppText.mono(
                    10, FontWeight.w600, AppColors.textSecondary)),
          ),
        ]),
        const SizedBox(height: 14),

        // ── horizontal scroll ───────────────────────────────────────
        SizedBox(
          height: cardH,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (ctx, i) {
              final entry    = entries[i];
              final isLatest = i == 0;
              final ctrl     = cardCtrl[entry.id];
              final anim     = cardAnim[entry.id];

              Widget card = _TimelineCard(
                entry:    entry,
                isLatest: isLatest,
                cardW:    cardW,
                cardH:    cardH,
              );

              if (ctrl != null && anim != null) {
                card = AnimatedBuilder(
                  animation: anim,
                  builder: (_, child) =>
                      Transform.scale(scale: anim.value, child: child),
                  child: card,
                );
              }

              return GestureDetector(
                onTap: () => onTap(entry.id),
                child: card,
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text('Tap any entry to animate it',
              style: AppText.body(
                  11, FontWeight.w400, AppColors.textMuted)),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
class _TimelineCard extends StatelessWidget {
  final MoodEntry entry;
  final bool      isLatest;
  final double    cardW;
  final double    cardH;

  const _TimelineCard({
    required this.entry,
    required this.isLatest,
    required this.cardW,
    required this.cardH,
  });

  String _dateLabel(DateTime dt) {
    final now = DateTime.now();
    if (_sameDay(dt, now))                            return 'TODAY';
    if (_sameDay(dt, now.subtract(const Duration(days: 1)))) return 'YEST.';
    return DateFormat('MMM d').format(dt).toUpperCase();
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.day == b.day && a.month == b.month && a.year == b.year;

  @override
  Widget build(BuildContext context) {
    final mc      = MoodMeta.color(entry.mood);
    final timeStr = DateFormat('h:mm a').format(entry.timestamp);

    return Container(
      width:   cardW,
      height:  cardH,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: isLatest ? mc.withOpacity(0.14) : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isLatest ? mc.withOpacity(0.48) : AppColors.border,
          width: 1.5,
        ),
        boxShadow: isLatest
            ? [BoxShadow(
                color:      mc.withOpacity(0.22),
                blurRadius: 20, offset: const Offset(0, 6))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:  MainAxisAlignment.spaceBetween,
        children: [
          // ── top row: date + NEW ────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  _dateLabel(entry.timestamp),
                  style: AppText.mono(
                    8, FontWeight.w700,
                    isLatest ? mc : AppColors.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isLatest)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color:        mc.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text('NEW',
                      style: AppText.mono(7, FontWeight.w700, mc)),
                ),
            ],
          ),

          // ── face ──────────────────────────────────────────────────
          Center(
            child: SizedBox(
              width: cardW * 0.52, height: cardW * 0.52,
              child: CustomPaint(
                painter: MoodFacePainter(
                  mood:  entry.mood,
                  color: isLatest ? mc : mc.withOpacity(0.65),
                ),
              ),
            ),
          ),

          // ── label + time ──────────────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(MoodMeta.label(entry.mood),
                  style: AppText.body(
                    11, FontWeight.w700,
                    isLatest ? mc : AppColors.textPrimary)),
              const SizedBox(height: 2),
              Text(timeStr,
                  style: AppText.mono(
                      9, FontWeight.w400, AppColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _EmptyState
// ════════════════════════════════════════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width:   double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 52, horizontal: 24),
      decoration: surfaceCard(borderColor: AppColors.borderSoft),
      child: Column(
        children: [
          SizedBox(
            width: 66, height: 66,
            child: CustomPaint(
              painter: MoodFacePainter(
                mood:  MoodType.neutral,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('No entries yet',
              style: AppText.display(
                  16, FontWeight.w700, AppColors.textSecondary)),
          const SizedBox(height: 6),
          Text('Pick a mood above and tap Log',
              style: AppText.body(
                  13, FontWeight.w400, AppColors.textMuted)),
        ],
      ),
    );
  }
}