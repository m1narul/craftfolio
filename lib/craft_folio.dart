import 'package:craftfolio/model/info_model.dart';
import 'package:craftfolio/provider/providers.dart';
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

  void _openProjectDetail(Project p) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: true,
        barrierColor: Colors.black.withOpacity(0.76),
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (ctx, anim, _) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: _ProjectDetailSheet(project: p),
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
    return Scaffold(
      body: cvAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Failed to load portfolio: $err')),
        data: (cv) => Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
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
                  onWork: () => _scrollTo(_workKey),
                  onExp: () => _scrollTo(_expKey),
                  onStack: () => _scrollTo(_stackKey),
                  onContact: () => _scrollTo(_contactKey),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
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
                              const SizedBox(height: 28),
                              _Reveal(
                                controller: _intro,
                                delay: 0.15,
                                child: _StatsStrip(stats: cv.stats),
                              ),
                            ],
                            const SizedBox(height: 52),
                            _SectionHeader(
                              key: _workKey,
                              eyebrow: 'FLAGSHIP WORK',
                              title: 'Projects & Systems',
                              subtitle: 'Tap any card to expand full architecture, media & highlights.',
                            ),
                            const SizedBox(height: 20),
                            _Reveal(
                              controller: _intro,
                              delay: 0.25,
                              child: _ProjectsGrid(
                                projects: cv.projects,
                                onTap: _openProjectDetail,
                              ),
                            ),
                            const SizedBox(height: 56),
                            _SectionHeader(
                              key: _expKey,
                              eyebrow: 'CAREER TIMELINE',
                              title: 'Experience',
                              subtitle: '7+ years building B2C mobile products and autonomous AI tooling.',
                            ),
                            const SizedBox(height: 20),
                            _ExperienceList(items: cv.experience),
                            const SizedBox(height: 56),
                            _SectionHeader(
                              key: _stackKey,
                              eyebrow: 'CAPABILITIES',
                              title: 'Tech Stack & Education',
                              subtitle: 'Mobile engineering meets local-first AI & browser automation.',
                            ),
                            const SizedBox(height: 20),
                            _SkillsAndEdu(skills: cv.skills, education: cv.education),
                            const SizedBox(height: 56),
                            _ContactFooter(
                              key: _contactKey,
                              cv: cv,
                              onCopy: _copy,
                            ),
                            const SizedBox(height: 32),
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
  final VoidCallback onWork, onExp, onStack, onContact;
  const _NavBar({required this.name, required this.onWork, required this.onExp, required this.onStack, required this.onContact});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 680;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 16 : 32, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F17).withOpacity(0.88),
        border: const Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(color: Color(0xFF5B8CFF), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
              const Spacer(),
              if (!narrow) ...[
                _NavBtn('Work', onWork),
                _NavBtn('Experience', onExp),
                _NavBtn('Stack', onStack),
              ],
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onContact,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5B8CFF),
                  foregroundColor: const Color(0xFF0B0F17),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                child: const Text('Contact', style: TextStyle(fontWeight: FontWeight.w700)),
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
      style: TextButton.styleFrom(foregroundColor: const Color(0xFF94A3B8)),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}

class _HeroSection extends StatelessWidget {
  final InfoModel cv;
  final VoidCallback onExplore, onContact;
  const _HeroSection({required this.cv, required this.onExplore, required this.onContact});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 760;
    final avatar = _ProfileAvatar(imagePath: cv.profileImage, name: cv.name);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF5B8CFF).withOpacity(0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF5B8CFF).withOpacity(0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.public, size: 14, color: Color(0xFF38BDF8)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  cv.availability,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF93C5FD)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          cv.headline,
          style: TextStyle(
            fontSize: narrow ? 28 : 42,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          cv.summary,
          style: const TextStyle(fontSize: 16, height: 1.55, color: Color(0xFFCBD5E1)),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: onExplore,
              icon: const Icon(Icons.rocket_launch_outlined, size: 18),
              label: const Text('Explore Flagship Work', style: TextStyle(fontWeight: FontWeight.w700)),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF5B8CFF),
                foregroundColor: const Color(0xFF0B0F17),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onContact,
              icon: const Icon(Icons.mail_outline, size: 18),
              label: const Text('Get in Touch'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFE2E8F0),
                side: const BorderSide(color: Color(0xFF334155)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ],
        ),
      ],
    );

    if (narrow) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Center(child: avatar), const SizedBox(height: 20), copy]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [Expanded(child: copy), const SizedBox(width: 36), avatar],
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
      width: 176,
      height: 176,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF5B8CFF), Color(0xFF38BDF8)]),
        boxShadow: [BoxShadow(color: const Color(0xFF5B8CFF).withOpacity(0.28), blurRadius: 32, spreadRadius: 2)],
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
        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, color: Color(0xFF93C5FD), letterSpacing: 2),
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  final List<StatItem> stats;
  const _StatsStrip({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: stats
          .map(
            (s) => Container(
              width: 240,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8))),
                  const SizedBox(height: 4),
                  Text(s.label, style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                ],
              ),
            ),
          )
          .toList(),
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
      builder: (ctx, box) {
        final cols = box.maxWidth >= 900 ? 3 : (box.maxWidth >= 580 ? 2 : 1);
        final cardWidth = (box.maxWidth - (cols - 1) * 18) / cols;
        return Wrap(
          spacing: 18,
          runSpacing: 18,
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
              transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF111827),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _hovered ? const Color(0xFF5B8CFF) : const Color(0xFF1E293B), width: _hovered ? 1.5 : 1),
                boxShadow: _hovered ? [BoxShadow(color: const Color(0xFF5B8CFF).withOpacity(0.18), blurRadius: 24, offset: const Offset(0, 10))] : [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.image.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        height: 140,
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
                      Expanded(child: Text(p.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white))),
                      Icon(Icons.open_in_full_rounded, size: 16, color: _hovered ? const Color(0xFF38BDF8) : const Color(0xFF64748B)),
                    ],
                  ),
                  if (p.tagline.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(p.tagline, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF5B8CFF))),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    p.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, height: 1.5, color: Color(0xFFCBD5E1)),
                  ),
                  if (p.video.isNotEmpty || p.audio.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (p.video.isNotEmpty) const _MediaBadge(icon: Icons.play_circle_outline, label: 'Video demo'),
                        if (p.audio.isNotEmpty) const _MediaBadge(icon: Icons.graphic_eq, label: 'Audio showcase'),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: p.stack.take(5).map((s) => _Chip(s)).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectDetailSheet extends StatelessWidget {
  final Project project;
  const _ProjectDetailSheet({required this.project});

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 680),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Hero(
            tag: 'proj-${p.id}',
            child: Material(
              color: const Color(0xFF111827),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: Color(0xFF5B8CFF), width: 1.4),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                              if (p.tagline.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(p.tagline, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8))),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(p.description, style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFFE2E8F0))),
                    if (p.highlights.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Text('KEY HIGHLIGHTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF94A3B8))),
                      const SizedBox(height: 8),
                      ...p.highlights.map(
                        (h) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• ', style: TextStyle(color: Color(0xFF5B8CFF), fontWeight: FontWeight.bold)),
                              Expanded(child: Text(h, style: const TextStyle(fontSize: 14, height: 1.45, color: Color(0xFFCBD5E1)))),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (p.video.isNotEmpty || p.audio.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B0F17),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ATTACHED SHOWCASE MEDIA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF38BDF8))),
                            const SizedBox(height: 6),
                            if (p.video.isNotEmpty) Text('Video clip: ${p.video}', style: const TextStyle(fontSize: 13, color: Color(0xFFCBD5E1))),
                            if (p.audio.isNotEmpty) Text('Sound clip: ${p.audio}', style: const TextStyle(fontSize: 13, color: Color(0xFFCBD5E1))),
                          ],
                        ),
                      ),
                    ],
                    if (p.stack.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Wrap(spacing: 8, runSpacing: 8, children: p.stack.map((s) => _Chip(s)).toList()),
                    ],
                    if (p.link.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      SelectableText('Link: ${p.link}', style: const TextStyle(fontSize: 13, color: Color(0xFF93C5FD))),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExperienceList extends StatelessWidget {
  final List<Experience> items;
  const _ExperienceList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (e) => Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              [e.company, if (e.location.isNotEmpty) e.location].join(' · '),
                              style: const TextStyle(fontSize: 14, color: Color(0xFF5B8CFF), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Text(e.duration, style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
                    ],
                  ),
                  if (e.responsibilities.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ...e.responsibilities.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('– ', style: TextStyle(color: Color(0xFF38BDF8))),
                            Expanded(child: Text(r, style: const TextStyle(fontSize: 13.5, height: 1.45, color: Color(0xFFCBD5E1)))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _SkillsAndEdu extends StatelessWidget {
  final Map<String, List<String>> skills;
  final Education? education;
  const _SkillsAndEdu({required this.skills, required this.education});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: skills.entries
              .map(
                (entry) => Container(
                  width: 350,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.key.toUpperCase(), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1, color: Color(0xFF38BDF8))),
                      const SizedBox(height: 10),
                      Wrap(spacing: 6, runSpacing: 6, children: entry.value.map((s) => _Chip(s)).toList()),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        if (education != null) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF111827),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Row(
              children: [
                const Icon(Icons.school_outlined, color: Color(0xFF5B8CFF)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${education!.degree} · ${education!.university}',
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(education!.duration, style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
        ],
      ],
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF111827), Color(0xFF162038)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF5B8CFF).withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Let’s build something scalable.', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Open to senior remote Flutter, Mobile Architecture, and AI Automation roles worldwide.', style: const TextStyle(color: Color(0xFFCBD5E1))),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (email.isNotEmpty)
                FilledButton.icon(
                  onPressed: () => onCopy(email, 'Email'),
                  icon: const Icon(Icons.copy, size: 16),
                  label: Text(email),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF5B8CFF), foregroundColor: const Color(0xFF0B0F17)),
                ),
              ...cv.contact.entries
                  .where((e) => e.key != 'email' && e.key != 'phone')
                  .map(
                    (e) => OutlinedButton(
                      onPressed: () => onCopy(e.value, e.key),
                      style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE2E8F0), side: const BorderSide(color: Color(0xFF334155))),
                      child: Text(e.key.toUpperCase()),
                    ),
                  ),
            ],
          ),
        ],
      ),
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
        Text(eyebrow, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.3, color: Color(0xFF5B8CFF))),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8))),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F17),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFFE2E8F0), fontWeight: FontWeight.w500)),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF38BDF8).withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF38BDF8)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF38BDF8))),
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
