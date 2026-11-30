import 'package:material_ui/material_ui.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';

/// `/gallery` — debug showcase of every shared component, the colour tokens
/// and script samples. Purely presentational: no providers, no audio, works
/// offline. Local state is only for demoing selection.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  /// Malayalam samples chosen to exercise conjuncts, chillu letters and
  /// stacked vowel signs.
  static const malayalamSamples = ['മൊഴി', 'നമസ്കാരം', 'ഒരു ചായ വേണം', 'എന്റെ പേര് കിളി', 'ക്ഷ ന്ത ണ്ട ല്ല ൾ ൻ ർ'];

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _navIndex = 0;
  final Set<String> _interests = {'Food'};

  static const _swatches = <(String, Color)>[
    ('orange', AppColors.orange),
    ('orangeDeep', AppColors.orangeDeep),
    ('coral', AppColors.coral),
    ('purple', AppColors.purple),
    ('purpleDeep', AppColors.purpleDeep),
    ('teal', AppColors.teal),
    ('yellow', AppColors.yellow),
    ('cream', AppColors.cream),
    ('sand', AppColors.sand),
    ('ink', AppColors.ink),
    ('ink2', AppColors.ink2),
    ('ok', AppColors.ok),
    ('warn', AppColors.warn),
    ('crit', AppColors.crit),
  ];

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Design gallery')),
      bottomNavigationBar: MozhiBottomNav(
        key: const Key('gallery-bottom-nav'),
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
      // A non-lazy scroll view so every component is built (and testable).
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.sm, AppSpace.xl - 4, AppSpace.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reduced)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpace.md),
                child: MozhiPill('Reduced motion on', icon: Icons.motion_photos_off_rounded),
              ),
            _section('Colours', _colours()),
            _section('Typography', _typography()),
            _section('ScriptText', _scripts(), key: const Key('gallery-scripts')),
            _section('KiliMascot', _kili()),
            _section('Cards', _cards()),
            _section('Buttons', _buttons()),
            _section('Pills & chips', _pillsAndChips()),
            _section('Progress', _progress()),
            _section('Stats & streak', _stats()),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, Widget child, {Key? key}) => Padding(
    key: key,
    padding: const EdgeInsets.only(bottom: AppSpace.xl),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SectionLabel(title), child]),
  );

  Widget _colours() => Wrap(
    spacing: AppSpace.sm,
    runSpacing: AppSpace.sm,
    children: [
      for (final (name, color) in _swatches)
        SizedBox(
          width: 72,
          child: Column(
            children: [
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: AppColors.line),
                ),
              ),
              Text(name, style: AppTypography.ui(size: 10, color: AppColors.ink2)),
            ],
          ),
        ),
    ],
  );

  Widget _typography() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Display · Baloo Chettan 2', style: AppTypography.display(size: 28)),
      Text('Title · Baloo Chettan 2', style: AppTypography.display(size: 20)),
      Text('Body · Poppins — learn to speak Malayalam.', style: AppTypography.ui(size: 15)),
      Text('Caption · Poppins', style: AppTypography.ui(size: 12, color: AppColors.ink2)),
    ],
  );

  Widget _scripts() => MozhiCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in GalleryScreen.malayalamSamples)
          ScriptText(s, size: 26, weight: FontWeight.w700, color: AppColors.plum),
        const SizedBox(height: AppSpace.sm),
        const ScriptText('ചായ · chāya · tea', size: 18),
        const ScriptText('नमस्ते — Hindi gloss (Noto Sans Devanagari)', size: 16),
        const ScriptText('ਸਤ ਸ੍ਰੀ ਅਕਾਲ — Punjabi gloss (Noto Sans Gurmukhi)', size: 16),
        const ScriptText('Hello — Latin (Poppins)', size: 16),
      ],
    ),
  );

  Widget _kili() => const Wrap(
    spacing: AppSpace.lg,
    runSpacing: AppSpace.sm,
    alignment: WrapAlignment.spaceAround,
    children: [
      _Labeled('idle', KiliMascot(size: 88)),
      _Labeled('happy', KiliMascot(size: 88, mood: KiliMood.happy)),
      _Labeled('celebrate', KiliMascot(size: 88, mood: KiliMood.celebrate)),
      _Labeled('listening', KiliMascot(size: 88, mood: KiliMood.listening)),
    ],
  );

  Widget _cards() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      GradientCard(
        decoration: const KiliMascot(size: 84, mood: KiliMood.happy, animated: false),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today', style: AppTypography.ui(size: 12, color: AppColors.onAccentMuted)),
            Text('Order a chai', style: AppTypography.display(size: 24, color: AppColors.onAccent)),
            const SizedBox(height: AppSpace.xs),
            const ScriptText('ഒരു ചായ വേണം', size: 20, color: AppColors.onAccent),
            const SizedBox(height: AppSpace.md),
            const MozhiPill('8 words', bg: AppColors.onAccentGlass, fg: AppColors.onAccent),
          ],
        ),
      ),
      const SizedBox(height: AppSpace.md),
      Row(
        children: [
          Expanded(
            child: GradientCard(
              gradient: AppColors.dreamGradient,
              child: Text('Dream', style: AppTypography.display(size: 18, color: AppColors.onAccent)),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: GradientCard(
              gradient: AppColors.growGradient,
              child: Text('Grow', style: AppTypography.display(size: 18, color: AppColors.onAccent)),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.md),
      MozhiCard(child: Text('MozhiCard — the plain surface.', style: AppTypography.ui(size: 14))),
    ],
  );

  Widget _buttons() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MozhiButton(label: 'Start learning', icon: Icons.play_arrow_rounded, onPressed: () {}),
      const SizedBox(height: AppSpace.sm),
      MozhiButton(label: 'Practise speaking', variant: MozhiButtonVariant.secondary, onPressed: () {}),
      const SizedBox(height: AppSpace.sm),
      MozhiButton.ghost(label: 'Maybe later', onPressed: () {}),
      const SizedBox(height: AppSpace.sm),
      const MozhiButton(label: 'Disabled', onPressed: null),
      const SizedBox(height: AppSpace.sm),
      Wrap(
        spacing: AppSpace.sm,
        children: [
          MozhiButton(label: 'Dense', dense: true, expand: false, onPressed: () {}),
          MozhiButton.ghost(label: 'Skip', dense: true, expand: false, onPressed: () {}),
        ],
      ),
    ],
  );

  Widget _pillsAndChips() => Wrap(
    spacing: AppSpace.sm,
    runSpacing: AppSpace.sm,
    children: [
      const MozhiPill('primary', variant: MozhiPillVariant.primary),
      const MozhiPill('ghost', variant: MozhiPillVariant.ghost),
      const MozhiPill('OPTIONAL'),
      const MozhiPill('Learning', bg: AppColors.mint, fg: AppColors.tealDeep, icon: Icons.check_rounded),
      for (final (emoji, label) in const [('🍛', 'Food'), ('🎬', 'Movies'), ('✈️', 'Travel')])
        MozhiChip(
          label: label,
          emoji: emoji,
          selected: _interests.contains(label),
          onTap: () => setState(() => _interests.contains(label) ? _interests.remove(label) : _interests.add(label)),
        ),
    ],
  );

  Widget _progress() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ProgressRing(
            value: 0.65,
            track: AppColors.track,
            semanticsLabel: 'Daily goal',
            center: Text('65%', style: AppTypography.display(size: 18)),
          ),
          const ProgressRing(value: 0.3, size: 56, stroke: 6, color: AppColors.teal, track: AppColors.mint),
          const ProgressRing(value: 1, size: 56, stroke: 6, color: AppColors.purple, track: AppColors.lavender),
        ],
      ),
      const SizedBox(height: AppSpace.lg),
      const MozhiBar(value: 0.4),
      const SizedBox(height: AppSpace.sm),
      const MozhiBar(value: 0.8, height: 6, gradient: AppColors.growGradient),
    ],
  );

  Widget _stats() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader('This week', subtitle: 'Small steps add up', actionLabel: 'See all', onAction: () {}),
      const Row(
        children: [
          Expanded(
            child: StatTile(value: '128', label: 'Words known', icon: Icons.style_rounded),
          ),
          SizedBox(width: AppSpace.md),
          Expanded(
            child: StatTile(value: '14', label: 'Due today', icon: Icons.schedule_rounded, tint: AppColors.purple),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.md),
      const Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StreakBadge(days: 7),
          StreakBadge(days: 3, activeToday: false),
          StreakBadge(days: 21, compact: true),
        ],
      ),
    ],
  );
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child);
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      child,
      Text(label, style: AppTypography.ui(size: 11, color: AppColors.ink2)),
    ],
  );
}
