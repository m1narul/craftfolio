import 'package:craftfolio/model/info_model.dart';
import 'package:craftfolio/provider/providers.dart';
import 'package:craftfolio/utils/web_media.dart';
import 'package:craftfolio/utils/web_open.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CraftFolio extends ConsumerStatefulWidget {
  const CraftFolio({super.key});

  @override
  ConsumerState<CraftFolio> createState() => _CraftFolioState();
}

class _CraftFolioState extends ConsumerState<CraftFolio> with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _workKey = GlobalKey();
  final GlobalKey _expKey = GlobalKey();
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();
  late final AnimationController _intro;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 520), curve: Curves.easeOutCubic);
    }
  }

  void _pushFullPage(Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: page,
        ),
      ),
    );
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied: $text'),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cvAsync = ref.watch(infoProvider);
    final w = MediaQuery.of(context).size.width;
    final hPad = w >= 1100 ? 48.0 : (w >= 700 ? 28.0 : 18.0);

    return Scaffold(
      body: cvAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Failed to load portfolio: $err')),
        data: (cv) => Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.6, -0.8),
                    radius: 1.4,
                    colors: [Color(0xFF131D36), Color(0xFF0B0F17)],
                  ),
                ),
              ),
            ),
            Column(
              children: [
                _NavBar(
                  name: cv.name,
                  hPad: hPad,
                  onWork: () => _scrollTo(_workKey),
                  onExp: () => _scrollTo(_expKey),
                  onStack: () => _scrollTo(_stackKey),
                  onContact: () => _scrollTo(_contactKey),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 36),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1380),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Reveal(
                              controller: _intro,
                              delay: 0.0,
                              child: _HeroSection(
                                cv: cv,
                                onExplore: () => _scrollTo(_workKey),
                                onContact: () => _scrollTo(_contactKey),
                              ),
                            ),
                            if (cv.stats.isNotEmpty) ...[
                              const SizedBox(height: 32),
                              _Reveal(
                                controller: _intro,
                                delay: 0.12,
                                child: _StatsStrip(stats: cv.stats),
                              ),
                            ],
                            const SizedBox(height: 56),
                            _SectionHeader(
                              key: _workKey,
                              eyebrow: 'FLAGSHIP WORK',
                              title: 'Projects & Systems',
                              subtitle: 'Tap any project card to open its full-page architecture, media & highlights.',
                            ),
                            const SizedBox(height: 22),
                            _Reveal(
                              controller: _intro,
                              delay: 0.22,
                              child: _ProjectsGrid(
                                projects: cv.projects,
                                onTap: (p) => _pushFullPage(_ProjectDetailPage(project: p)),
                              ),
                            ),
                            const SizedBox(height: 60),
                            _SectionHeader(
                              key: _expKey,
                              eyebrow: 'CAREER TIMELINE',
                              title: 'Work Experience & Impact',
                              subtitle: 'Tap any role to view full deliverables, engineering stack, and impact chart.',
                            ),
                            const SizedBox(height: 22),
                            _CareerImpactChart(experience: cv.experience),
                            const SizedBox(height: 20),
                            _ExperienceList(
                              items: cv.experience,
                              onTap: (e, idx) => _pushFullPage(_ExperienceDetailPage(exp: e, index: idx)),
                            ),
                            const SizedBox(height: 60),
                            _SectionHeader(
                              key: _stackKey,
                              eyebrow: 'CAPABILITIES',
                              title: 'Tech Stack, Leadership & Education',
                              subtitle: 'Tap any category or skill chip (e.g. Flutter, AI & Automation, Leadership) for details & official links.',
                            ),
                            const SizedBox(height: 22),
                            _SkillsAndEdu(
                              skills: cv.skills,
                              education: cv.education,
                              onOpenCategory: (cat, items) => _pushFullPage(_SkillDetailPage(title: cat, items: items)),
                              onOpenSkill: (cat, skill) => _pushFullPage(_SkillDetailPage(title: skill, category: cat, items: [skill])),
                            ),
                            const SizedBox(height: 60),
                            _ContactFooter(
                              key: _contactKey,
                              cv: cv,
                              onCopy: _copy,
                            ),
                            const SizedBox(height: 36),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final String name;
  final double hPad;
  final VoidCallback onWork, onExp, onStack, onContact;
  const _NavBar({required this.name, required this.hPad, required this.onWork, required this.onExp, required this.onStack, required this.onContact});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 720;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F17).withOpacity(0.92),
        border: const Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1380),
          child: Row(
            children: [
              Container(width: 11, height: 11, decoration: const BoxDecoration(color: Color(0xFF5B8CFF), shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
              const Spacer(),
              if (!narrow) ...[
                _NavBtn('Work', onWork),
                _NavBtn('Experience', onExp),
                _NavBtn('Stack', onStack),
              ],
              const SizedBox(width: 10),
              FilledButton(
                onPressed: onContact,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5B8CFF),
                  foregroundColor: const Color(0xFF0B0F17),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                child: const Text('Contact', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _NavBtn(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: const Color(0xFFCBD5E1)),
      child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final InfoModel cv;
  final VoidCallback onExplore, onContact;
  const _HeroSection({required this.cv, required this.onExplore, required this.onContact});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 820;
    final avatar = _ProfileAvatar(imagePath: cv.profileImage, name: cv.name);
    final li = cv.contact['linkedin'] ?? '';
    final gh = cv.contact['github'] ?? '';

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF5B8CFF).withOpacity(0.14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF5B8CFF).withOpacity(0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public, size: 16, color: Color(0xFF38BDF8)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  cv.availability,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF93C5FD)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          cv.headline,
          style: TextStyle(
            fontSize: narrow ? 32 : 48,
            fontWeight: FontWeight.w800,
            height: 1.14,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          cv.summary,
          style: const TextStyle(fontSize: 17, height: 1.6, color: Color(0xFFCBD5E1)),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.rocket_launch_outlined, size: 19),
              label: const Text('Explore Flagship Work', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF5B8CFF),
                foregroundColor: const Color(0xFF0B0F17),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              ),
            ),
            if (li.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => openExternalUrl(li),
                icon: const Icon(Icons.open_in_new, size: 17),
                label: const Text('LinkedIn', style: TextStyle(fontSize: 15)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE2E8F0),
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            if (gh.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => openExternalUrl(gh),
                icon: const Icon(Icons.code, size: 17),
                label: const Text('GitHub', style: TextStyle(fontSize: 15)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFE2E8F0),
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            OutlinedButton.icon(
              onPressed: onContact,
              icon: const Icon(Icons.mail_outline, size: 18),
              label: const Text('Get in Touch', style: TextStyle(fontSize: 15)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF38BDF8),
                side: const BorderSide(color: Color(0xFF38BDF8)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              ),
            ),
          ],
        ),
      ],
    );

    if (narrow) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Center(child: avatar), const SizedBox(height: 24), copy]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [Expanded(child: copy), const SizedBox(width: 44), avatar],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String imagePath;
  final String name;
  const _ProfileAvatar({required this.imagePath, required this.name});

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().split(RegExp(r'\s+')).take(2).map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').join();
    Widget inner;
    if (imagePath.startsWith('http')) {
      inner = Image.network(imagePath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _Monogram(initials));
    } else if (imagePath.isNotEmpty) {
      inner = Image.asset(imagePath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _Monogram(initials));
    } else {
      inner = _Monogram(initials);
    }

    return Container(
      width: 196,
      height: 196,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF5B8CFF), Color(0xFF38BDF8)]),
        boxShadow: [BoxShadow(color: const Color(0xFF5B8CFF).withOpacity(0.32), blurRadius: 36, spreadRadius: 2)],
      ),
      child: ClipOval(
        child: Container(color: const Color(0xFF111827), child: inner),
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  final String initials;
  const _Monogram(this.initials);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials.isEmpty ? 'MA' : initials,
        style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800, color: Color(0xFF93C5FD), letterSpacing: 2),
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  final List<StatItem> stats;
  const _StatsStrip({required this.stats});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) {
        final cols = box.maxWidth >= 900 ? 4 : (box.maxWidth >= 520 ? 2 : 1);
        final w = (box.maxWidth - (cols - 1) * 16) / cols;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: stats
              .map(
                (s) => Container(
                  width: w,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8))),
                      const SizedBox(height: 4),
                      Text(s.label, style: const TextStyle(fontSize: 14.5, color: Color(0xFF94A3B8))),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ProjectsGrid extends StatelessWidget {
  final List<Project> projects;
  final ValueChanged<Project> onTap;
  const _ProjectsGrid({required this.projects, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) {
        final cols = box.maxWidth >= 980 ? 3 : (box.maxWidth >= 620 ? 2 : 1);
        final cardWidth = (box.maxWidth - (cols - 1) * 20) / cols;
        return Wrap(
          spacing: 20,
          runSpacing: 20,
          children: projects.map((p) => SizedBox(width: cardWidth, child: _ProjectCard(project: p, onTap: () => onTap(p)))).toList(),
        );
      },
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final Project project;
  final VoidCallback onTap;
  const _ProjectCard({required this.project, required this.onTap});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Hero(
          tag: 'proj-${p.id}',
          child: Material(
            color: Colors.transparent,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(0, _hovered ? -5 : 0, 0),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _hovered ? const Color(0xFF5B8CFF) : const Color(0xFF1E293B), width: _hovered ? 1.5 : 1),
                boxShadow: _hovered ? [BoxShadow(color: const Color(0xFF5B8CFF).withOpacity(0.2), blurRadius: 26, offset: const Offset(0, 10))] : [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.image.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        height: 150,
                        width: double.infinity,
                        child: p.image.startsWith('http')
                            ? Image.network(p.image, fit: BoxFit.cover)
                            : Image.asset(p.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    children: [
                      Expanded(child: Text(p.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white))),
                      Icon(Icons.arrow_forward_rounded, size: 18, color: _hovered ? const Color(0xFF38BDF8) : const Color(0xFF64748B)),
                    ],
                  ),
                  if (p.tagline.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(p.tagline, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFF5B8CFF))),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    p.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, height: 1.55, color: Color(0xFFCBD5E1)),
                  ),
                  if (p.video.isNotEmpty || p.audio.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (p.video.isNotEmpty) const _MediaBadge(icon: Icons.play_circle_outline, label: 'Video demo'),
                        if (p.audio.isNotEmpty) const _MediaBadge(icon: Icons.graphic_eq, label: 'Audio showcase'),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(spacing: 7, runSpacing: 7, children: p.stack.take(5).map((s) => _Chip(s)).toList()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectDetailPage extends StatelessWidget {
  final Project project;
  const _ProjectDetailPage({required this.project});

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F17),
        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (p.link.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: FilledButton.icon(
                onPressed: () => openExternalUrl(p.link),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Open Live / Repo'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF5B8CFF), foregroundColor: const Color(0xFF0B0F17)),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'proj-${p.id}',
                  child: Material(
                    color: const Color(0xFF111827),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: Color(0xFF5B8CFF), width: 1.4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
                          if (p.tagline.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(p.tagline, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8))),
                          ],
                          const SizedBox(height: 16),
                          Text(p.description, style: const TextStyle(fontSize: 16.5, height: 1.65, color: Color(0xFFE2E8F0))),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (p.highlights.isNotEmpty)
                  _DetailCard(
                    title: 'ARCHITECTURE & KEY DELIVERABLES',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: p.highlights
                          .map(
                            (h) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF38BDF8)),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(h, style: const TextStyle(fontSize: 15.5, height: 1.55, color: Color(0xFFCBD5E1)))),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                const SizedBox(height: 20),
                _DetailCard(
                  title: 'SYSTEM PROFILE & IMPACT METRICS',
                  child: Column(
                    children: const [
                      _MetricBar(label: 'Architecture & Scalability', pct: 0.94, valueText: 'Production-grade'),
                      SizedBox(height: 12),
                      _MetricBar(label: 'Automation & Reliability', pct: 0.96, valueText: '99.99% uptime'),
                      SizedBox(height: 12),
                      _MetricBar(label: 'User Experience & Craft', pct: 0.92, valueText: '50k+ B2C scale'),
                    ],
                  ),
                ),
                if (p.video.isNotEmpty || p.audio.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _DetailCard(
                    title: 'ATTACHED SHOWCASE MEDIA',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (p.video.isNotEmpty) ...[
                          const Text('Video Showcase', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF93C5FD))),
                          const SizedBox(height: 10),
                          buildEmbeddedMediaPlayer(source: p.video, isVideo: true),
                          if (p.video.startsWith('http')) ...[
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () => openExternalUrl(p.video),
                              icon: const Icon(Icons.open_in_new, size: 15),
                              label: const Text('Open video in new tab'),
                            ),
                          ],
                        ],
                        if (p.video.isNotEmpty && p.audio.isNotEmpty) const SizedBox(height: 16),
                        if (p.audio.isNotEmpty) ...[
                          const Text('Audio Showcase', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF93C5FD))),
                          const SizedBox(height: 8),
                          buildEmbeddedMediaPlayer(source: p.audio, isVideo: false),
                        ],
                      ],
                    ),
                  ),
                ],
                if (p.stack.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _DetailCard(
                    title: 'TECHNOLOGY STACK',
                    child: Wrap(spacing: 10, runSpacing: 10, children: p.stack.map((s) => _Chip(s)).toList()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CareerImpactChart extends StatelessWidget {
  final List<Experience> experience;
  const _CareerImpactChart({required this.experience});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('ENGINEERING DEPTH & DOMAIN DISTRIBUTION', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF38BDF8))),
          SizedBox(height: 14),
          _MetricBar(label: 'Flutter / Dart / Mobile Architecture (7+ yrs)', pct: 0.96, valueText: '96%'),
          SizedBox(height: 10),
          _MetricBar(label: 'AI Automation, Local LLMs & Agents', pct: 0.88, valueText: '88%'),
          SizedBox(height: 10),
          _MetricBar(label: 'Backend APIs, Python & CI/CD Pipelines', pct: 0.84, valueText: '84%'),
          SizedBox(height: 10),
          _MetricBar(label: 'System Design & Technical Leadership', pct: 0.90, valueText: '90%'),
        ],
      ),
    );
  }
}

class _ExperienceList extends StatelessWidget {
  final List<Experience> items;
  final void Function(Experience exp, int idx) onTap;
  const _ExperienceList({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items.asMap().entries.map((entry) {
        final idx = entry.key;
        final e = entry.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: InkWell(
            onTap: () => onTap(e, idx),
            borderRadius: BorderRadius.circular(14),
            child: Hero(
              tag: 'exp-$idx',
              child: Material(
                color: const Color(0xFF111827),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFF1E293B)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(
                                  [e.company, if (e.location.isNotEmpty) e.location].join(' · '),
                                  style: const TextStyle(fontSize: 15.5, color: Color(0xFF5B8CFF), fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Text(e.duration, style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8))),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_ios, size: 14, color: Color(0xFF64748B)),
                            ],
                          ),
                        ],
                      ),
                      if (e.responsibilities.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        ...e.responsibilities.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('– ', style: TextStyle(color: Color(0xFF38BDF8), fontSize: 15)),
                                Expanded(child: Text(r, style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFFCBD5E1)))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ExperienceDetailPage extends StatelessWidget {
  final Experience exp;
  final int index;
  const _ExperienceDetailPage({required this.exp, required this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0B0F17), title: Text(exp.company)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'exp-$index',
                  child: Material(
                    color: const Color(0xFF111827),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFF5B8CFF)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(exp.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                          const SizedBox(height: 6),
                          Text(
                            [exp.company, if (exp.location.isNotEmpty) exp.location, exp.duration].join(' · '),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _DetailCard(
                  title: 'WHAT WAS ENGINEERED & DELIVERED',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: exp.responsibilities
                        .map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle_outline, size: 18, color: Color(0xFF5B8CFF)),
                                const SizedBox(width: 10),
                                Expanded(child: Text(r, style: const TextStyle(fontSize: 16, height: 1.55, color: Color(0xFFE2E8F0)))),
                              ],
                            ),
                          ),
                        )
                        .toList(),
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

class _SkillsAndEdu extends StatelessWidget {
  final Map<String, List<String>> skills;
  final Education? education;
  final void Function(String category, List<String> items) onOpenCategory;
  final void Function(String category, String skill) onOpenSkill;
  const _SkillsAndEdu({required this.skills, required this.education, required this.onOpenCategory, required this.onOpenSkill});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (_, box) {
            final cols = box.maxWidth >= 900 ? 2 : 1;
            final w = (box.maxWidth - (cols - 1) * 16) / cols;
            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: skills.entries.map((entry) {
                return InkWell(
                  onTap: () => onOpenCategory(entry.key, entry.value),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: w,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111827),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.key.toUpperCase(),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF38BDF8)),
                              ),
                            ),
                            const Icon(Icons.open_in_new, size: 15, color: Color(0xFF64748B)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: entry.value
                              .map(
                                (s) => InkWell(
                                  onTap: () => onOpenSkill(entry.key, s),
                                  borderRadius: BorderRadius.circular(8),
                                  child: _Chip(s),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        if (education != null) ...[
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Row(
              children: [
                const Icon(Icons.school_outlined, color: Color(0xFF5B8CFF), size: 24),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    '${education!.degree} · ${education!.university}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(education!.duration, style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SkillDetailPage extends StatelessWidget {
  final String title;
  final String category;
  final List<String> items;
  const _SkillDetailPage({required this.title, this.category = '', required this.items});

  static Map<String, Map<String, String>> get _kb => const {
        'flutter': {
          'desc': 'Primary cross-platform framework used across 7+ years to architect and ship high-reliability B2C apps (50,000+ active users, 99.99% crash-free uptime) and Flutter Web experiences like Craftfolio.',
          'url': 'https://flutter.dev',
        },
        'dart': {
          'desc': 'Core language for state management (Riverpod / Bloc), clean architecture, reactive streams, and high-frame-rate UI engineering.',
          'url': 'https://dart.dev',
        },
        'python': {
          'desc': 'Backbone of Savage Studio: FastAPI services, autonomous agents, Job Hunt / Resume pipelines, and MLX/Ollama orchestration.',
          'url': 'https://www.python.org',
        },
        'fastapi': {
          'desc': 'Powers the Savage Studio server APIs, live activity dashboards, and real-time job/upload pipelines.',
          'url': 'https://fastapi.tiangolo.com',
        },
        'local llms (ollama / mlx)': {
          'desc': 'Runs on-device Apple Silicon (M5 32 GB) inference for multi-language content generation, vision checks, Upload Manager decisions, and résumé tailoring.',
          'url': 'https://ollama.com',
        },
        'playwright browser automation': {
          'desc': 'Drives autonomous browser workflows for LinkedIn/Indeed job applications, profile audits, and live visual layout verification.',
          'url': 'https://playwright.dev',
        },
        'leadership': {
          'desc': 'End-to-end technical ownership: system architecture, mentoring engineers, translating ambiguous business goals into scalable B2C products, and driving cross-functional delivery.',
          'url': 'https://www.linkedin.com/in/minarulali/',
        },
      };

  @override
  Widget build(BuildContext context) {
    final info = _kb[title.toLowerCase()];
    final desc = info?['desc'] ??
        'Applied in production across B2C mobile engineering, autonomous AI pipelines, and scalable architecture ($title).';
    final url = info?['url'] ?? '';

    return Scaffold(
      appBar: AppBar(backgroundColor: const Color(0xFF0B0F17), title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category.isNotEmpty)
                  Text(category.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: Color(0xFF38BDF8))),
                const SizedBox(height: 6),
                Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                _DetailCard(
                  title: 'HOW IT IS USED IN PRODUCTION',
                  child: Text(desc, style: const TextStyle(fontSize: 16.5, height: 1.65, color: Color(0xFFE2E8F0))),
                ),
                if (items.length > 1) ...[
                  const SizedBox(height: 18),
                  _DetailCard(
                    title: 'INCLUDED CAPABILITIES',
                    child: Wrap(spacing: 8, runSpacing: 8, children: items.map((s) => _Chip(s)).toList()),
                  ),
                ],
                if (url.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => openExternalUrl(url),
                    icon: const Icon(Icons.open_in_new, size: 17),
                    label: Text('Open $url'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF5B8CFF),
                      foregroundColor: const Color(0xFF0B0F17),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactFooter extends StatelessWidget {
  final InfoModel cv;
  final void Function(String text, String label) onCopy;
  const _ContactFooter({super.key, required this.cv, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final email = cv.contact['email'] ?? '';
    final phone = cv.contact['phone'] ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF111827), Color(0xFF162038)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF5B8CFF).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Let’s build something scalable.', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text(
            'Open to senior remote Flutter, Mobile Architecture, and AI Automation roles worldwide (US / UK / AU / Europe).',
            style: TextStyle(fontSize: 16, color: Color(0xFFCBD5E1)),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (email.isNotEmpty)
                FilledButton.icon(
                  onPressed: () => openExternalUrl('mailto:$email'),
                  icon: const Icon(Icons.email_outlined, size: 18),
                  label: Text(email, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF5B8CFF),
                    foregroundColor: const Color(0xFF0B0F17),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                ),
              if (phone.isNotEmpty)
                FilledButton.icon(
                  onPressed: () => openExternalUrl('tel:$phone'),
                  icon: const Icon(Icons.phone_outlined, size: 18),
                  label: Text(phone, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    foregroundColor: const Color(0xFFE2E8F0),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  ),
                ),
              if (email.isNotEmpty)
                IconButton(
                  tooltip: 'Copy email',
                  onPressed: () => onCopy(email, 'Email'),
                  icon: const Icon(Icons.copy, color: Color(0xFF94A3B8)),
                ),
              ...cv.contact.entries
                  .where((e) => e.key != 'email' && e.key != 'phone')
                  .map(
                    (e) => OutlinedButton.icon(
                      onPressed: () => openExternalUrl(e.value),
                      icon: const Icon(Icons.open_in_new, size: 15),
                      label: Text(e.key.toUpperCase(), style: const TextStyle(fontSize: 14)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFE2E8F0),
                        side: const BorderSide(color: Color(0xFF334155)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      ),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _DetailCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF38BDF8))),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  final String label;
  final double pct;
  final String valueText;
  const _MetricBar({required this.label, required this.pct, required this.valueText});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 14.5, color: Color(0xFFE2E8F0)))),
            Text(valueText, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF38BDF8))),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: const Color(0xFF0B0F17),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF5B8CFF)),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String eyebrow, title, subtitle;
  const _SectionHeader({super.key, required this.eyebrow, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 1.3, color: Color(0xFF5B8CFF))),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(fontSize: 15.5, color: Color(0xFF94A3B8))),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F17),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 13.5, color: Color(0xFFE2E8F0), fontWeight: FontWeight.w500)),
    );
  }
}

class _MediaBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MediaBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF38BDF8).withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF38BDF8)),
          const SizedBox(width: 5),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8))),
        ],
      ),
    );
  }
}

class _Reveal extends StatelessWidget {
  final AnimationController controller;
  final double delay;
  final Widget child;
  const _Reveal({required this.controller, required this.delay, required this.child});

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(
      parent: controller,
      curve: Interval(delay.clamp(0.0, 0.8), 1.0, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(curve),
        child: child,
      ),
    );
  }
}
