import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'dart:io';
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:async';



class PortfolioScreen extends StatefulWidget {
  final Function(bool) onThemeToggle;
  const PortfolioScreen({super.key, required this.onThemeToggle});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

Future<void> _downloadAndOpenResume(BuildContext context) async {
  try {
    // 1. Load PDF from assets
    final byteData = await rootBundle.load('assests/documents/Sadeepa Dilshan_CV.pdf');

    // 2. Get bytes – Uint8List is now recognized
    final Uint8List pdfBytes = byteData.buffer.asUint8List();

    if (kIsWeb) {
      // ── Web: Force browser download ───────────────────────────────
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'Sadeepa_Dilshan_CV.pdf')
        ..click();

      html.Url.revokeObjectUrl(url);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Download started — check your browser downloads folder'),
        ),
      );
    } else {
      // ── Mobile & desktop platforms ────────────────────────────────
      Directory? saveDir;

      if (defaultTargetPlatform == TargetPlatform.android) {
        // Android Downloads folder
        saveDir = Directory('/storage/emulated/0/Download');

        // Optional: request permission (mostly Android 9 and below)
        final status = await Permission.storage.request();
        if (!status.isGranted && !status.isLimited) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission denied')),
          );
          return;
        }
      } else {
        // iOS, macOS, Windows, Linux → app documents folder
        saveDir = await getApplicationDocumentsDirectory();
      }

      if (!await saveDir.exists()) {
        await saveDir.create(recursive: true);
      }

      final filePath = '${saveDir.path}/Sadeepa_Dilshan_CV.pdf';
      final file = File(filePath);

      await file.writeAsBytes(pdfBytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CV saved to ${defaultTargetPlatform == TargetPlatform.android ? "Downloads" : "Documents"}'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () async {
              final result = await OpenFilex.open(filePath);
              if (result.type != ResultType.done) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Cannot open file: ${result.message}')),
                );
              }
            },
          ),
        ),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to download CV: $e')),
    );
  }
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isDark = true;
  bool _hasScrolled = false;
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _servicesKey = GlobalKey();
  final GlobalKey _processKey = GlobalKey();
  final GlobalKey _portfolioKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _testimonialsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset > 100) {
      if (mounted && !_hasScrolled) {
        setState(() => _hasScrolled = true);
      }
    } else {
      if (mounted && _hasScrolled) {
        setState(() => _hasScrolled = false);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1200;

    final themeData = _isDark
        ? ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      cardColor: Colors.grey[850],
      cardTheme: const CardThemeData(
        color: Color(0xFF212121),
        elevation: 4,
      ),
      primaryColor: const Color(0xFF0E670F),
      colorScheme: const ColorScheme.dark().copyWith(
        primary: Color(0xFF0E670F),
        surface: Color(0xFF000000),
        background: Colors.black,
        onSurface: Colors.white,
      ),
    )
        : ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      cardColor: Colors.white,
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 4,
      ),
      primaryColor: const Color(0xFF0E670F),
      colorScheme: const ColorScheme.light().copyWith(
        primary: Color(0xFF0E670F),
        surface: Colors.white,
        background: Colors.white,
        onSurface: Colors.black87,
      ),
    );

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: Theme(
        data: themeData,
        child: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(key: _heroKey, child: HeroSection(isMobile: isMobile, scrollToPortfolio: () => _scrollToKey(_portfolioKey), scrollToContact: () => _scrollToKey(_contactKey))),
                  Container(key: _aboutKey, child: AboutSection(isMobile: isMobile)),
                  // In _PortfolioScreenState build():
                  Container(
                    key: _servicesKey,
                    child: ServicesSection(
                      isMobile: isMobile,
                      isTablet: isTablet,
                      onLearnMore: () => _scrollToKey(_contactKey), // ← scroll to contact
                    ),
                  ),
                  Container(key: _processKey, child: ProcessSection(isMobile: isMobile)),
                  Container(key: _portfolioKey, child: PortfolioSection(isTablet: isTablet)),
                  Container(key: _skillsKey, child: SkillsAndToolsSection(isMobile: isMobile)),
                  Container(key: _testimonialsKey, child: TestimonialsSection(isMobile: isMobile)),
                  Container(key: _contactKey, child: ContactSection()),
                  const Footer(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: NavBar(
                isMobile: isMobile,
                isDark: _isDark,
                hasScrolled: _hasScrolled,
                scrollToAbout: () => _scrollToKey(_aboutKey),
                scrollToServices: () => _scrollToKey(_servicesKey),
                scrollToPortfolio: () => _scrollToKey(_portfolioKey),
                scrollToContact: () => _scrollToKey(_contactKey),
                onThemeToggle: () {
                  setState(() => _isDark = !_isDark);
                  widget.onThemeToggle(_isDark);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _NavItem extends StatefulWidget {
  final String title;
  final VoidCallback onTap;
  final Color textColor;
  final Color accentColor;

  const _NavItem({
    required this.title,
    required this.onTap,
    required this.textColor,
    required this.accentColor,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 280),
              style: TextStyle(
                color: _isHovered ? widget.accentColor : widget.textColor,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                letterSpacing: _isHovered ? 0.4 : 0.0,
              ),
              child: Text(widget.title),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
              width: _isHovered ? 24 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: widget.accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// New NavBar class (adapted from provided snippet with functionality preserved)
class NavBar extends StatelessWidget {
  final bool isMobile;
  final bool isDark;
  final bool hasScrolled;
  final VoidCallback scrollToAbout;
  final VoidCallback scrollToServices;
  final VoidCallback scrollToPortfolio;
  final VoidCallback scrollToContact;
  final VoidCallback onThemeToggle;
  const NavBar({
    super.key,
    required this.isMobile,
    required this.isDark,
    required this.hasScrolled,
    required this.scrollToAbout,
    required this.scrollToServices,
    required this.scrollToPortfolio,
    required this.scrollToContact,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isOpaque = hasScrolled;
    final bgColor = isOpaque ? (isDark ? Colors.black : Colors.white) : Colors.transparent;
    final navTextColor = isOpaque ? (isDark ? Colors.white70 : Colors.black87) : (isDark ? Colors.white70 : Colors.black87);
    final iconColor = isOpaque ? (isDark ? Colors.white : Colors.black87) : (isDark ? Colors.white : Colors.black87);
    final buttonBgColor = isDark ? const Color(0xFF0E670F) : Colors.black;
    final buttonFgColor = Colors.white; // Fixed: Always white for dark backgrounds (green/black)

    Widget navContent = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 80,
        vertical: 18,
      ),
      child: Row(
        children: [
          Text(
            'Sadeepa Dilshan', // Updated name from provided snippet
            style: TextStyle(
              color: isOpaque ? (isDark ? Colors.white : Colors.black87) : (isDark ? Colors.white : Colors.black87),
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          const Spacer(),
          if (!isMobile) ...[
            _NavItem(
              title: 'About',
              onTap: scrollToAbout,
              textColor: navTextColor,
              accentColor: const Color(0xFF0E670F),
            ),
            const SizedBox(width: 24),
            _NavItem(
              title: 'Services',
              onTap: scrollToServices,           // ← correct
              textColor: navTextColor,
              accentColor: const Color(0xFF0E670F),
            ),
            const SizedBox(width: 24),
            _NavItem(
              title: 'Work',
              onTap: scrollToPortfolio,          // ← correct
              textColor: navTextColor,
              accentColor: const Color(0xFF0E670F),
            ),
            const SizedBox(width: 24),
            _NavItem(
              title: 'Contact',
              onTap: scrollToContact,            // ← correct
              textColor: navTextColor,
              accentColor: const Color(0xFF0E670F),
            ),
            const SizedBox(width: 24),
          ],
          if (isMobile) ...[
            const Spacer(),
            IconButton(
              onPressed: () => Scaffold.of(context).openEndDrawer(), // Add Drawer for mobile nav if needed
              icon: Icon(Icons.menu, color: iconColor),
            ),
          ],
          IconButton(
            onPressed: onThemeToggle,
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: iconColor,
            ),
            tooltip: 'Toggle Theme',
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: scrollToContact,
            icon: const Icon(Icons.chat, size: 18),
            label: const Text("Let's Talk"),
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonBgColor, // Match theme's accent color
              foregroundColor: buttonFgColor,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20), // Increased height
            ),
            // Explicitly set text color if needed
          ),
        ],
      ),
    );

    if (isOpaque) {
      navContent = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor.withOpacity(0.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: navContent,
          ),
        ),
      );
    } else {
      navContent = Container(
        color: Colors.transparent,
        child: navContent,
      );
    }

    return AnimatedScale(
      scale: isOpaque ? 1.0 : 1.02,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: navContent,
    );
  }

  Widget _navItem(String title, VoidCallback onTap, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w500,      // ← slightly bolder base
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                width: 0, // will be controlled by hover
                height: 2.5,
                decoration: BoxDecoration(
                  color: const Color(0xFF0E670F),   // your accent
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Updated Hero Section: Solid white for light mode, solid black for dark mode
class HeroSection extends StatelessWidget {
  final bool isMobile;
  final VoidCallback scrollToPortfolio;
  final VoidCallback scrollToContact;
  const HeroSection({super.key, required this.isMobile, required this.scrollToPortfolio, required this.scrollToContact});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? [
      Colors.black, // Solid black for dark mode
      Colors.black,
      Colors.black,
    ]
        : [
      Colors.white, // Solid white for light mode
      Colors.white,
      Colors.white,
    ];
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;
    final buttonBorderColor = isDark ? Colors.white : Colors.black87;
    return Container(
      width: double.infinity,
      height: isMobile ? 500 : 800, // Taller for desktop
      padding: EdgeInsets.all(isMobile ? 20 : 80),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Profile image at the top center
          Padding(
            padding: EdgeInsets.only(top: isMobile ? 40 : 80),
            child: Center(
              child: Container(
                width: isMobile ? 180 : 300,
                height: isMobile ? 180 : 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? Colors.white : Colors.black, // Fixed: White border on dark, black on light
                    width: 2,
                  ),
                  gradient: RadialGradient(
                    colors: [
                      (isDark ? const Color(0xFF0E670F) : const Color(0xFF0E670F)).withOpacity(0.3),
                      Colors.transparent,
                    ],
                    center: Alignment.center,
                    radius: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? const Color(0xFF0E670F) : const Color(
                          0xFF0E670F)).withOpacity(0.7), // Increased opacity for stronger glow
                      blurRadius: 450, // Increased blur for more glow
                      spreadRadius: 150, // Increased spread for wider glow
                    ),
                  ],
                ),
                child: CircleAvatar(
                  radius: isMobile ? 90 : 150,
                  backgroundImage: const AssetImage('assests/image/profilenew.jpeg'), // Fixed path spelling
                  backgroundColor: (isDark ? const Color(0xFF0E670F) : const Color(0xFF0E670F)).withOpacity(0.2), // Tinted with end color
                ),
              ),
            ),
          ),
          // Text content centered vertically in the lower space
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sadeepa Dilshan ',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w200,
                        fontSize: 20,
                      ),
                    ),
                    Icon(Icons.verified, color:Colors.blue[800], size: 24), // Checkmark like image
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Creative Designer.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 50,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Turning Ideas into Impactful Visual Stories.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: subTextColor,
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: scrollToPortfolio,
                      icon: const Icon(Icons.workspaces_outline),
                      label: const Text('View My Work'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 60),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        backgroundColor: isDark ? Colors.white : Colors.black87,
                        foregroundColor: isDark ? const Color(0xFF0E670F) : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 60),
                    OutlinedButton.icon(
                      onPressed: () => _downloadAndOpenResume(context),
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('My Resume'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 60),
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        backgroundColor: isDark ? Colors.white : Colors.black87,
                        foregroundColor: isDark ? const Color(0xFF0E8C0F) : Colors.white,
                        side: BorderSide(
                          color: isDark ? const Color(0xFF0E670F) : Colors.white,
                          width: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class AboutSection extends StatelessWidget {
  final bool isMobile;

  const AboutSection({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = const Color(0xFF0E670F);
    final bgColor = isDark ? Colors.black : const Color(0xFFFAFAFA);

    return Container(
      width: double.infinity,
      color: bgColor,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 24 : 100,
          vertical: isMobile ? 50 : 100,
        ),
        child: isMobile
            ? _buildMobileLayout(context, isDark, textColor, accentColor)
            : _buildDesktopLayout(context, isDark, textColor, accentColor),
      ),
    );
  }

  // ── Desktop Layout ──────────────────────────────────────
  Widget _buildDesktopLayout(
      BuildContext context,
      bool isDark,
      Color textColor,
      Color accentColor,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LEFT COLUMN
        Expanded(
          flex: 5,
          child: _buildLeftColumn(context, isDark, textColor, accentColor),
        ),
        const SizedBox(width: 60),
        // RIGHT COLUMN
        Expanded(
          flex: 5,
          child: _buildRightColumn(context, isDark, textColor, accentColor),
        ),
      ],
    );
  }

  // ── Mobile Layout ───────────────────────────────────────
  Widget _buildMobileLayout(
      BuildContext context,
      bool isDark,
      Color textColor,
      Color accentColor,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLeftColumn(context, isDark, textColor, accentColor),
        const SizedBox(height: 40),
        _buildRightColumn(context, isDark, textColor, accentColor),
      ],
    );
  }

  // ── LEFT COLUMN ─────────────────────────────────────────
  Widget _buildLeftColumn(
      BuildContext context,
      bool isDark,
      Color textColor,
      Color accentColor,
      ) {
    final stats = [
      {'icon': Icons.auto_awesome, 'label': 'Experience', 'value': '5+', 'unit': 'Years'},
      {'icon': Icons.rocket_launch_outlined, 'label': 'Projects', 'value': '250+', 'unit': 'Completed'},
      {'icon': Icons.sentiment_satisfied_alt_outlined, 'label': 'Clients', 'value': '200+', 'unit': 'Happy Clients'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── ABOUT label + underline ──────────────────────
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ABOUT',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: accentColor,
              ),
            ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, curve: Curves.easeOut),
            const SizedBox(height: 8),
            Container(
              height: 3,
              width: 50,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ).animate().scaleX(
              delay: 300.ms,
              duration: 600.ms,
              begin: 0,
              alignment: Alignment.centerLeft,
              curve: Curves.easeOut,
            ),
          ],
        ),
        const SizedBox(height: 28),

        // ── Title ────────────────────────────────────────
        Text(
          'Creative Designer & Founder',
          style: TextStyle(
            fontSize: isMobile ? 28 : 40,
            fontWeight: FontWeight.w800,
            color: textColor,
            height: 1.2,
            letterSpacing: -0.5,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2),

        const SizedBox(height: 28),

        // ── Bio text ─────────────────────────────────────
        _RichBioText(textColor: textColor, accentColor: accentColor),

        const SizedBox(height: 40),

        // ── Stats cards (still here) ─────────────────────
        Row(
          children: stats.asMap().entries.map((entry) {
            final i = entry.key;
            final s = entry.value;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 0 : 12,
                  right: i == stats.length - 1 ? 0 : 12,
                ),
                child: _StatCard(
                  index: i,
                  icon: s['icon'] as IconData,
                  label: s['label'] as String,
                  value: s['value'] as String,
                  unit: s['unit'] as String,
                  isDark: isDark,
                  textColor: textColor,
                  accentColor: accentColor,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF111111) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.07),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,   // ← key: shrink to content
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.6),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat())
                        .scale(duration: 900.ms, begin: const Offset(1, 1), end: const Offset(1.5, 1.5))
                        .then()
                        .scale(duration: 900.ms, begin: const Offset(1.5, 1.5), end: const Offset(1, 1)),
                    const SizedBox(width: 25),
                    Text(
                      'Available for freelancer projects',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 700.ms),
            ),

            const SizedBox(width: 20),

            // Let's work together button
            _WorkButton(accentColor: accentColor),
          ],
        ),

      ],
    );
  }

// ── RIGHT COLUMN ────────────────────────────────────────
  Widget _buildRightColumn(
      BuildContext context,
      bool isDark,
      Color textColor,
      Color accentColor,
      ) {
    final services = [
      'Logo',
      'Branding',
      'UI/UX Design',
      'Social Media',
      'Thumbnails',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Studio card ─────────────────────────────────
        _StudioCard(
          isDark: isDark,
          textColor: textColor,
          accentColor: accentColor,
          services: services,
        ),

        const SizedBox(height: 20),  // ← more space before call-to-action

        // ── Available badge + Let's work button (moved here) ───

      ],
    );
  }

  // helpers kept for compat (no longer used for stats but kept if needed)
  Widget _buildStat(String value, String label, IconData icon, BuildContext context, int index) =>
      const SizedBox.shrink();
  Widget _buildWorkButton(BuildContext context) => const SizedBox.shrink();
  Widget _buildCurrentlyContainer(BuildContext context) => const SizedBox.shrink();
}
// ── Stat Card (column layout) ─────────────────────────────
class _StatCard extends StatefulWidget {
  final int index;
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final bool isDark;
  final Color textColor;
  final Color accentColor;

  const _StatCard({
    required this.index,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.isDark,
    required this.textColor,
    required this.accentColor,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: widget.isDark
              ? (_hovered ? const Color(0xFF0D1A0D) : const Color(0xFF111111))
              : (_hovered ? const Color(0xFFF0FBF0) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withOpacity(0.45)
                : (widget.isDark
                ? Colors.white.withOpacity(0.07)
                : Colors.black.withOpacity(0.07)),
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: widget.accentColor.withOpacity(0.14),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // Icon circle
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.accentColor.withOpacity(0.1),
              ),
              child: Icon(widget.icon, color: widget.accentColor, size: 20),
            ),
            const SizedBox(height: 8),

            Text(
              widget.value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: widget.textColor,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),

            // Unit (small)
            Text(
              widget.unit,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: widget.textColor.withOpacity(0.45),
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            // Label with underline
            Column(
              children: [
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: widget.textColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Container(
                  height: 2,
                  width: 24,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (400 + widget.index * 100).ms).slideY(begin: 0.2, curve: Curves.easeOut);
  }
}

class _WorkButton extends StatefulWidget {
  final Color accentColor;
  const _WorkButton({required this.accentColor});

  @override
  State<_WorkButton> createState() => _WorkButtonState();
}

class _WorkButtonState extends State<_WorkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => launchUrl(
          Uri.parse(
            'https://wa.me/94742710168?text=Hi%20Sadeepa,%20I%27m%20interested%20in%20your%20services',
          ),
          mode: LaunchMode.externalApplication,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.fastOutSlowIn,
          transform: Matrix4.identity()..scale(_hovered ? 1.04 : 1.0),
          transformAlignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
          decoration: BoxDecoration(
            color: _hovered
                ? HSLColor.fromColor(accent).withLightness(0.38).toColor()
                : accent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(_hovered ? 0.45 : 0.18),
                blurRadius: _hovered ? 24 : 10,
                spreadRadius: _hovered ? 2 : 0,
                offset: Offset(0, _hovered ? 12 : 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSlide(
                offset: _hovered ? const Offset(-0.1, 0) : Offset.zero,
                duration: const Duration(milliseconds: 260),
                curve: Curves.fastOutSlowIn,
                child: const Icon(Icons.chat_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                "Let's work together",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 850.ms, duration: 600.ms).slideX(begin: 0.15, curve: Curves.easeOut);
  }
}


class _RichBioText extends StatelessWidget {
  final Color textColor;     // kept for potential future use
  final Color accentColor;

  const _RichBioText({
    required this.textColor,
    required this.accentColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Body text color
    final bodyColor = isDark ? Colors.white : Colors.black87; // black87 is softer & more common

    final base = TextStyle(
      fontSize: 15,
      height: 1.75,
      color: bodyColor,
    );

    // Bold style — only used in dark mode
    final bold = TextStyle(
      fontSize: 15,
      height: 1.75,
      color: Colors.white,           // or accentColor if you want brand color highlights
      fontWeight: FontWeight.w700,
    );

    // Helper to create spans conditionally
    List<TextSpan> buildSpans() {  // no parameter needed anymore
      final spans = <TextSpan>[];

      spans.add(TextSpan(text: "I'm a multidisciplinary professional who thrives at the intersection of design and technology. "
          "With expertise spanning graphic design, branding and creative direction, "
          "I bring a unique perspective to every project."));
      return spans;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: base,
            children: [
              const TextSpan(text: "I'm a multidisciplinary professional who thrives at the intersection of design and technology. "
                  "With expertise spanning graphic design, branding and creative direction, "
                  "I bring a unique perspective to every project."),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            style: base,
            children: [
              const TextSpan(text: "My approach blends technical precision with creative vision — where "
                  "code meets craftsmanship and every interaction feels natural."),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RichText(
          text: TextSpan(
            style: base,
            children: [
              const TextSpan(text: "Beyond design, I explore emerging trends, contribute to "
                  "open-source, and experiment with new creative tools.")
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.15);
  }
}

// ── Studio Card ──────────────────────────────────────────────
class _StudioCard extends StatefulWidget {
  final bool isDark;
  final Color textColor;
  final Color accentColor;
  final List<String> services;

  const _StudioCard({
    required this.isDark,
    required this.textColor,
    required this.accentColor,
    required this.services,
  });

  @override
  State<_StudioCard> createState() => _StudioCardState();
}

class _StudioCardState extends State<_StudioCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -8 : 0, 0),
        width: 750,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
        decoration: BoxDecoration(
          color: widget.isDark
              ? (_hovered ? const Color(0xFF0C1F0C) : const Color(0xFF0A1A0A))
              : (_hovered ? const Color(0xFFE6F4E6) : const Color(0xFFF0FBF0)),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withOpacity(0.8)
                : widget.accentColor.withOpacity(widget.isDark ? 0.35 : 0.25),
            width: _hovered ? 1.8 : 2.5,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: widget.accentColor.withOpacity(0.28),
              blurRadius: 50,
              spreadRadius: 4,
              offset: const Offset(0, 20),
            ),
            BoxShadow(
              color: widget.accentColor.withOpacity(0.10),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 6),
            ),
          ]
              : [
            BoxShadow(
              color: widget.accentColor
                  .withOpacity(widget.isDark ? 0.10 : 0.07),
              blurRadius: 32,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── Logo circle with ring animation ───────────
            Stack(
              alignment: Alignment.center,
              children: [
                // Animated outer ring on hover
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  width: _hovered ? 140 : 120,
                  height: _hovered ? 140 : 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _hovered
                          ? widget.accentColor.withOpacity(0.25)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                // Inner logo circle
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  width: _hovered ? 116 : 120,
                  height: _hovered ? 116 : 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.isDark
                        ? const Color(0xFF0D1F0D)
                        : Colors.white,
                    border: Border.all(
                      color: _hovered
                          ? widget.accentColor.withOpacity(0.9)
                          : widget.accentColor.withOpacity(0.45),
                      width: _hovered ? 2.5 : 1.8,
                    ),
                    boxShadow: _hovered
                        ? [
                      BoxShadow(
                        color: widget.accentColor.withOpacity(0.35),
                        blurRadius: 24,
                        spreadRadius: 3,
                      ),
                    ]
                        : [],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assests/logos/Sdesign.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          'S',
                          style: TextStyle(
                            color: widget.accentColor,
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // ── Studio name with animated color ───────────
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 32,
                color: widget.textColor,
                fontFamily: 'Georgia',
                fontWeight: FontWeight.w400,
              ),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 32,
                    fontFamily: 'Georgia',
                    color: widget.textColor,
                  ),
                  children: [
                    const TextSpan(
                      text: 'S',
                      style: TextStyle(fontWeight: FontWeight.w400),
                    ),
                    TextSpan(
                      text: 'Design',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontStyle: FontStyle.italic,
                        color: _hovered
                            ? widget.accentColor
                            : widget.textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ── Animated underline accent ─────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              height: 2,
              width: _hovered ? 80 : 0,
              decoration: BoxDecoration(
                color: widget.accentColor,
                borderRadius: BorderRadius.circular(1),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Creative Agency & Digital Solutions',
              style: TextStyle(
                fontSize: 13,
                color: widget.textColor.withOpacity(0.55),
                letterSpacing: 0.4,
              ),
            ),

            const SizedBox(height: 20),
            Divider(
              color: widget.accentColor.withOpacity(_hovered ? 0.35 : 0.20),
              height: 1,
            ),
            const SizedBox(height: 18),

            // ── Services with hover highlight ─────────────
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 0,
              children: [
                for (int i = 0; i < widget.services.length; i++) ...[
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: 14,
                      color: _hovered
                          ? widget.accentColor.withOpacity(0.9)
                          : widget.textColor.withOpacity(0.85),
                      letterSpacing: 0.5,
                      fontWeight:
                      _hovered ? FontWeight.w600 : FontWeight.w400,
                    ),
                    child: Text(widget.services[i]),
                  ),
                  if (i < widget.services.length - 1)
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '|',
                        style: TextStyle(
                          fontSize: 14,
                          color: widget.accentColor.withOpacity(0.45),
                        ),
                      ),
                    ),
                ],
              ],
            ),

            const SizedBox(height: 18),
            Divider(
              color: widget.accentColor.withOpacity(_hovered ? 0.35 : 0.20),
              height: 1,
            ),
            const SizedBox(height: 22),

            Text(
              'We are a creative studio focused on building impactful\n'
                  'brand experiences. We help businesses grow through strategic design,\n'
                  'modern visuals, and user-focused digital solutions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: widget.textColor.withOpacity(_hovered ? 0.85 : 0.70),
                height: 1.75,
                letterSpacing: 0.2,
                fontFamily: 'Arial',
              ),
            ),

            const SizedBox(height: 24),
            Divider(
              color: widget.accentColor.withOpacity(_hovered ? 0.35 : 0.20),
              height: 1,
            ),
            const SizedBox(height: 20),

            // ── Social icons ──────────────────────────────
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SocialIcon(
                  icon: MdiIcons.facebook,
                  color: const Color(0xFF1877F2),
                  tooltip: 'Facebook',
                  url: 'https://www.facebook.com/share/18Qa7p1Dbn/',
                ),
                const SizedBox(width: 25),
                _SocialIcon(
                  icon: MdiIcons.linkedin,
                  color: const Color(0xFF0A66C2),
                  tooltip: 'LinkedIn',
                  url: 'https://www.linkedin.com/company/sdesign-er/',
                ),
                const SizedBox(width: 25),
                _SocialIcon(
                  icon: MdiIcons.instagram,
                  color: const Color(0xFFE1306C),
                  tooltip: 'Instagram',
                  url:
                  'https://www.instagram.com/s.design_er?igsh=NXU3bW80eWg0ZDIy',
                ),
                const SizedBox(width: 25),
                _SocialIcon(
                  icon: MdiIcons.music,
                  color: widget.isDark ? Colors.white : Colors.black87,
                  tooltip: 'TikTok',
                  url:
                  'https://www.tiktok.com/@s.designer_?_r=1&_t=ZS-94tOk6MnV8H',
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Founded by with hover badge ───────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(
                horizontal: _hovered ? 14 : 0,
                vertical: _hovered ? 5 : 0,
              ),
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.accentColor.withOpacity(0.10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _hovered
                      ? widget.accentColor.withOpacity(0.25)
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Text(
                'Founded by Sadeepa Dilshan',
                style: TextStyle(
                  fontSize: 12,
                  color: _hovered
                      ? widget.accentColor.withOpacity(0.8)
                      : widget.textColor.withOpacity(0.40),
                  fontWeight:
                  _hovered ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.15);
  }
}

class _SocialIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final String url;

  const _SocialIcon({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.url,
  });

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => launchUrl(
            Uri.parse(widget.url),
            mode: LaunchMode.externalApplication,
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovered
                  ? widget.color.withOpacity(0.15)
                  : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05)),
              border: Border.all(
                color: _hovered
                    ? widget.color.withOpacity(0.6)
                    : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.08)),
                width: _hovered ? 1.5 : 1,
              ),
              boxShadow: _hovered
                  ? [
                BoxShadow(
                  color: widget.color.withOpacity(0.25),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
                  : [],
            ),
            child: Center(
              child: Icon(
                widget.icon,
                size: 18,
                color: _hovered
                    ? widget.color
                    : (isDark ? Colors.white.withOpacity(0.6) : Colors.black54),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Stat Row ─────────────────────────────────────────────────
class _StatRow extends StatefulWidget {
  final int index;
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final bool isDark;
  final Color textColor;
  final Color accentColor;

  const _StatRow({
    required this.index,
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.isDark,
    required this.textColor,
    required this.accentColor,
  });

  @override
  State<_StatRow> createState() => _StatRowState();
}

class _StatRowState extends State<_StatRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: widget.isDark
              ? (_hovered ? const Color(0xFF0D1A0D) : const Color(0xFF111111))
              : (_hovered ? const Color(0xFFF0FBF0) : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withOpacity(0.45)
                : (widget.isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.07)),
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: widget.accentColor.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Row(
          children: [
            // Left dot
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.accentColor,
                boxShadow: [
                  BoxShadow(
                    color: widget.accentColor.withOpacity(0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Icon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.accentColor.withOpacity(0.1),
              ),
              child: Icon(widget.icon, color: widget.accentColor, size: 18),
            ),
            const SizedBox(width: 14),

            // Label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: widget.textColor,
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 3),
                    height: 2,
                    width: 32,
                    decoration: BoxDecoration(
                      color: widget.accentColor.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ],
              ),
            ),

            // Value
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: widget.value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: widget.textColor,
                    ),
                  ),
                  TextSpan(
                    text: '  ${widget.unit}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: widget.textColor.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (400 + widget.index * 100).ms).slideX(begin: 0.1);
  }
}

// ──────────────────────────────────────────────────────────────
//  Hover-enabled Expertise Card
// ──────────────────────────────────────────────────────────────

class ExpertiseCard extends StatefulWidget {
  final String number;
  final String title;
  final String desc;
  final IconData icon;
  final int index;
  final Color accentColor;
  final Color textColor;
  final bool isMobile;

  const ExpertiseCard({
    super.key,
    required this.number,
    required this.title,
    required this.desc,
    required this.icon,
    required this.index,
    required this.accentColor,
    required this.textColor,
    required this.isMobile,
  });

  @override
  State<ExpertiseCard> createState() => _ExpertiseCardState();
}

class _ExpertiseCardState extends State<ExpertiseCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF2A2A2A) : Colors.white;

    return MouseRegion(
      onEnter: widget.isMobile ? null : (_) => setState(() => _isHovered = true),
      onExit: widget.isMobile ? null : (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: _isHovered
              ? (isDark ? const Color(0xFF333333) : const Color(0xFFF8FFF8))
              : cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? widget.accentColor.withOpacity(0.55)
                : (isDark ? Colors.white : Colors.black).withOpacity(0.07),
            width: _isHovered ? 1.8 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accentColor.withOpacity(_isHovered ? 0.24 : 0.07),
              blurRadius: _isHovered ? 26 : 10,
              offset: Offset(0, _isHovered ? 14 : 5),
            ),
          ],
        ),
        transform: Matrix4.identity()..scale(_isHovered ? 1.035 : 1.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon + Number column
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _isHovered
                        ? widget.accentColor.withOpacity(0.26)
                        : widget.accentColor.withOpacity(0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.icon,
                    color: _isHovered ? widget.accentColor : widget.accentColor.withOpacity(0.9),
                    size: _isHovered ? 34 : 26,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.number,
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    color: widget.accentColor.withOpacity(0.35),
                    height: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),

            // Title + Description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 280),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: _isHovered ? widget.accentColor : widget.textColor,
                      letterSpacing: -0.3,
                    ),
                    child: Text(widget.title),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.desc,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 1.6,
                      color: widget.textColor.withOpacity(0.82),
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (120 * widget.index).ms, duration: 600.ms)
        .slideY(begin: 0.2, curve: Curves.easeOut)
        .scaleXY(begin: 0.95, end: 1.0, curve: Curves.easeOut);
  }
}


class ServiceItem {
  final String title;
  final String modalDesc;   // ← longer description for modal
  final String desc;        // ← short desc for card
  final IconData icon;
  final List<String> features;
  final List<String> tools; // ← tools per service
  final Color accentTint;

  const ServiceItem({
    required this.title,
    required this.modalDesc,
    required this.desc,
    required this.icon,
    required this.features,
    required this.tools,
    required this.accentTint,
  });
}

const List<ServiceItem> kServices = [
  ServiceItem(
    title: 'Graphic Design',
    desc: 'Designing user-friendly experiences that seamlessly combine visual appeal with practical usability, '
        'progressing from initial wireframes to detailed, high-quality prototypes.',
    modalDesc: 'I bring brands to life through compelling visual storytelling. From logo design to '
        'complete brand identity systems, I create cohesive visual languages that '
        'resonate with audiences. My work spans digital and print media, ensuring your '
        'brand looks stunning across every touchpoint.',
    icon: Icons.brush,
    features: [
      'Logo & Brand Identity Design',
      'Brand Guidelines & Style Guides',
      'Marketing Collateral',
      'Social Media Graphics',
      'Print Design (Brochures, Business Cards)',
      'Packaging Design',
      'Illustration & Iconography',
    ],
    tools: ['Adobe Illustrator', 'Adobe Photoshop', 'Canva'],
    accentTint: Color(0x220E670F),
  ),
  ServiceItem(
    title: 'Video Editing',
    desc: 'Creating visually compelling videos that tell your story with impact, '
        'combining creativity with seamless editing to deliver engaging, high-quality content.',
    modalDesc: 'I specialize in crafting high-impact video content that captures attention and delivers your message effectively. '
        'My editing process blends storytelling, precise timing, '
        'and creative visuals to produce engaging videos that resonate with your audience. '
        'From raw footage to polished final output, I ensure every frame is purposeful and visually compelling.',
    icon: Icons.video_collection_outlined,
    features: [
      'Social Media Video Editing',
      'Promotional & Advertisement Videos',
      'Motion Graphics & Transitions',
      'Social Media Video Editing',
      'Promotional & Advertisement Videos',
      'Motion Graphics & Visual Effects',
      'Color Grading & Cinematic Enhancement',
      'Short-form Content (Reels, TikTok, Shorts)',
      'YouTube Video Editing',
    ],
    tools: ['Adobe Premiere Pro', 'After Effects', 'CapCut'],
    accentTint: Color(0x220E670F),
  ),
  ServiceItem(
    title: 'UI/UX Design',
    desc: 'Crafting intuitive, user-focused interfaces that harmonize visual design with usability, '
        'evolving from basic wireframes to polished, high-fidelity prototypes.',
    modalDesc: 'I specialize in crafting digital experiences that put users first. My design '
        'process combines extensive user research, iterative prototyping, and '
        'meticulous attention to detail. From initial wireframes to polished, interactive '
        'prototypes, I ensure every pixel serves a purpose and every interaction feels '
        'intuitive.',
    icon: Icons.design_services,
    features: [
      'User Research & Persona Development',
      'Wireframing & Information Architecture',
      'High-Fidelity UI Design',
      'Interactive Prototyping',
      'Usability Testing',
      'Design System Creation',
      'Responsive Design Patterns',
      'Accessibility (WCAG) Compliance',
    ],
    tools: ['Figma', 'Adobe XD', 'Sketch', 'Framer', 'Principle', 'Maze', 'Hotjar'],
    accentTint: Color(0x22148A3D),
  ),
];


class ServicesSection extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;
  final VoidCallback? onLearnMore;

  const ServicesSection({
    super.key,
    required this.isMobile,
    required this.isTablet,
    this.onLearnMore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = const Color(0xFF0E670F);
    final screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = isMobile ? 20 : 80;
    final double gap = 20.0;

    Widget cardsWidget;

    if (isMobile) {
      cardsWidget = ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: kServices.length,
        separatorBuilder: (_, __) => SizedBox(height: gap),
        itemBuilder: (context, index) => ServiceCard(
          service: kServices[index],
          index: index,
          textColor: textColor,
          accentColor: accentColor,
          cardWidth: screenWidth - horizontalPadding * 2,
          onLearnMore: onLearnMore,
        ),
      );
    } else {
      int columns = isTablet ? 2 : 3;
      final double availableWidth = screenWidth - horizontalPadding * 2;
      final double cardWidth = (availableWidth - gap * (columns - 1)) / columns;


      cardsWidget = Center(
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          alignment: WrapAlignment.center,
          children: List.generate(kServices.length, (index) {
            return SizedBox(
              width: cardWidth,
              height: 340, // ← adjust this value to control card height
              child: ServiceCard(
                service: kServices[index],
                index: index,
                textColor: textColor,
                accentColor: accentColor,
                cardWidth: cardWidth,
                onLearnMore: onLearnMore,
              ),
            );
          }),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isMobile ? 60 : 100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Label ─────────────────────────────────────
          Text(
            'SERVICES',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
              color: accentColor,
            ),
          ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, curve: Curves.easeOut),
          const SizedBox(height: 8),
          Container(
            height: 3,
            width: 50,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ).animate().scaleX(
            delay: 300.ms,
            duration: 600.ms,
            begin: 0,
            alignment: Alignment.centerLeft,
            curve: Curves.easeOut,
          ),
          const SizedBox(height: 28),

          // ── Headline ──────────────────────────────────
          Text(
            'What I Can Do For You',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: isMobile ? 36 : 48,
              height: 1.2,
              color: textColor,
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.15),

          const SizedBox(height: 16),

          // ── Subtitle ──────────────────────────────────
          Text(
            'I offer a comprehensive range of digital services to help bring your ideas to life. '
                'Each project is approached with dedication and attention to detail.',
            style: TextStyle(
              fontSize: isMobile ? 15 : 17,
              color: textColor.withOpacity(0.65),
              height: 1.6,
            ),
          ).animate().fadeIn(delay: 350.ms),

          const SizedBox(height: 28),

          // ── Cards ─────────────────────────────────────
          cardsWidget,

          const SizedBox(height: 30),

          // ── Footer note ───────────────────────────────
          Center(
            child: Text(
              'Every project gets full attention  •  Unlimited revisions in concept phase',
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: textColor.withOpacity(0.45),
              ),
            ).animate().fadeIn(delay: 900.ms),
          ),
        ],
      ),
    );
  }
}


class ServiceCard extends StatefulWidget {
  final ServiceItem service;
  final int index;
  final Color textColor;
  final Color accentColor;
  final double cardWidth;
  final VoidCallback? onLearnMore;

  const ServiceCard({
    super.key,
    required this.service,
    required this.index,
    required this.textColor,
    required this.accentColor,
    required this.cardWidth,
    this.onLearnMore,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool _hovered = false;

  void _showServiceModal(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (_) => _ServiceDetailModal(
        service: widget.service,
        accentColor: widget.accentColor,
        onStartProject: widget.onLearnMore, // ← pass the callback
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => _showServiceModal(context), // ← opens modal
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? widget.accentColor.withOpacity(0.55)
                  : (isDark ? Colors.white : Colors.black)
                  .withOpacity(isDark ? 0.08 : 0.07),
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withOpacity(_hovered ? 0.12 : 0.04),
                blurRadius: _hovered ? 24 : 8,
                offset: Offset(0, _hovered ? 12 : 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Icon ────────────────────────────────
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _hovered
                      ? widget.accentColor.withOpacity(0.15)
                      : (isDark
                      ? Colors.white.withOpacity(0.07)
                      : Colors.black.withOpacity(0.05)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(widget.service.icon,
                    size: 22,
                    color: _hovered
                        ? widget.accentColor
                        : (isDark ? Colors.white60 : Colors.black45)),
              ),
              const SizedBox(height: 16),

              // ── Title ───────────────────────────────
              Text(
                widget.service.title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: widget.textColor,
                ),
              ),
              const SizedBox(height: 8),

              // ── Description ─────────────────────────
              Text(
                widget.service.desc,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  color: widget.textColor.withOpacity(0.58),
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // ── Feature list ────────────────────────
              ...widget.service.features.take(3).map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 13,
                        color: widget.accentColor.withOpacity(0.75)),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(f,
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.textColor.withOpacity(0.62),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 16),

              // ── Divider ─────────────────────────────
              Divider(
                color: (isDark ? Colors.white : Colors.black).withOpacity(0.07),
                height: 1,
              ),
              const SizedBox(height: 14),

              // ── Learn more ──────────────────────────
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Learn more',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _hovered
                          ? widget.accentColor
                          : widget.textColor.withOpacity(0.45),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedSlide(
                    offset: _hovered ? const Offset(0.3, 0) : Offset.zero,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    child: Icon(Icons.arrow_outward_rounded,
                        size: 14,
                        color: _hovered
                            ? widget.accentColor
                            : widget.textColor.withOpacity(0.35)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate(
      delay: Duration(milliseconds: 100 * widget.index),
    ).fadeIn(duration: 500.ms).slideY(begin: 0.12, curve: Curves.easeOutCubic);
  }
}

// ─────────────────────────────────────────────
// Service Detail Modal
// ─────────────────────────────────────────────
class _ServiceDetailModal extends StatelessWidget {
  final ServiceItem service;
  final Color accentColor;
  final VoidCallback? onStartProject; // ← add this

  const _ServiceDetailModal({
    required this.service,
    required this.accentColor,
    this.onStartProject, // ← add this
  });


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final bgColor = isDark ? const Color(0xFF161B22) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.1)
        : Colors.black.withOpacity(0.08);

    // Split features into 2 columns
    final half = (service.features.length / 2).ceil();
    final col1 = service.features.take(half).toList();
    final col2 = service.features.skip(half).toList();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.55 : 0.18),
                blurRadius: 48,
                offset: const Offset(0, 24),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [

                // ── Header ──────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Icon box
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(isDark ? 0.2 : 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(service.icon, color: accentColor, size: 28),
                    ),
                    const SizedBox(width: 16),

                    // Title
                    Expanded(
                      child: Text(
                        service.title,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: textColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),

                    // Close button
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.06),
                          ),
                          child: Icon(Icons.close_rounded,
                              size: 16,
                              color: textColor.withOpacity(0.55)),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Modal description ────────────────────
                Text(
                  service.modalDesc,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.72,
                    color: textColor.withOpacity(0.8),
                  ),
                ),

                const SizedBox(height: 28),

                // ── What I Offer label ───────────────────
                Text(
                  'WHAT I OFFER',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 16),

                // ── 2-column feature list ────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: col1
                            .map((f) => _FeatureRow(
                          label: f,
                          accentColor: accentColor,
                          textColor: textColor,
                        ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: col2
                            .map((f) => _FeatureRow(
                          label: f,
                          accentColor: accentColor,
                          textColor: textColor,
                        ))
                            .toList(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ── Tools & Technologies label ───────────
                Text(
                  'TOOLS & TECHNOLOGIES',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 14),

                // ── Tool chips ───────────────────────────
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: service.tools
                      .map((tool) => _ToolChip(
                    label: tool,
                    textColor: textColor,
                    isDark: isDark,
                  ))
                      .toList(),
                ),

                const SizedBox(height: 32),

                // ── Divider ──────────────────────────────
                Divider(color: borderColor, height: 1),
                const SizedBox(height: 24),

                // ── Start a Project button ───────────────
                _StartProjectButton(
                  accentColor: accentColor,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(context).pop(); // close modal first
                    onStartProject?.call();      // then scroll to contact
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Feature row ──────────────────────────────────────────────
class _FeatureRow extends StatelessWidget {
  final String label;
  final Color accentColor;
  final Color textColor;

  const _FeatureRow({
    required this.label,
    required this.accentColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Icon(Icons.check_rounded, size: 15, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: textColor.withOpacity(0.82),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tool chip ────────────────────────────────────────────────
class _ToolChip extends StatefulWidget {
  final String label;
  final Color textColor;
  final bool isDark;

  const _ToolChip({
    required this.label,
    required this.textColor,
    required this.isDark,
  });

  @override
  State<_ToolChip> createState() => _ToolChipState();
}

class _ToolChipState extends State<_ToolChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withOpacity(_hovered ? 0.1 : 0.06)
              : Colors.black.withOpacity(_hovered ? 0.08 : 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withOpacity(_hovered ? 0.2 : 0.1)
                : Colors.black.withOpacity(_hovered ? 0.15 : 0.09),
            width: 1,
          ),
        ),
        child: Text(
          widget.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: widget.textColor.withOpacity(_hovered ? 1.0 : 0.78),
          ),
        ),
      ),
    );
  }
}

// ── Start Project button ─────────────────────────────────────
class _StartProjectButton extends StatefulWidget {
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  const _StartProjectButton({
    required this.accentColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_StartProjectButton> createState() => _StartProjectButtonState();
}

class _StartProjectButtonState extends State<_StartProjectButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding:
          const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.accentColor.withOpacity(0.12)
                : (widget.isDark
                ? Colors.white.withOpacity(0.07)
                : Colors.black.withOpacity(0.05)),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(
              color: _hovered
                  ? widget.accentColor.withOpacity(0.5)
                  : (widget.isDark
                  ? Colors.white.withOpacity(0.15)
                  : Colors.black.withOpacity(0.12)),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Start a Project',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _hovered
                      ? widget.accentColor
                      : (widget.isDark ? Colors.white : Colors.black87),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedSlide(
                offset: _hovered ? const Offset(0.15, -0.15) : Offset.zero,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: Icon(
                  Icons.arrow_outward_rounded,
                  size: 16,
                  color: _hovered
                      ? widget.accentColor
                      : (widget.isDark ? Colors.white60 : Colors.black54),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _AnimatedBackdrop extends StatefulWidget {
  @override
  State<_AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<_AnimatedBackdrop> with TickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: 8000.ms, vsync: this)..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF0E670F);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        return Stack(
          children: [
            // blob 1 – top-right
            Positioned(
              top: -60 + t * 40,
              right: -80,
              child: _Blob(radius: 200, color: accentColor.withOpacity(isDark ? 0.08 : 0.06)),
            ),
            // blob 2 – bottom-left
            Positioned(
              bottom: -100 + (1 - t) * 50,
              left: -60,
              child: _Blob(radius: 180, color: accentColor.withOpacity(isDark ? 0.06 : 0.05)),
            ),
            // blob 3 – center-right (smaller)
            Positioned(
              top: 150 + t * 30,
              right: 40,
              child: _Blob(radius: 100, color: accentColor.withOpacity(isDark ? 0.04 : 0.04)),
            ),
          ],
        );
      },
    );
  }
}

class _Blob extends StatelessWidget {
  final double radius;
  final Color color;

  const _Blob({super.key, required this.radius, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      clipBehavior: Clip.hardEdge,           // important!
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
        child: Container(), // empty transparent child
      ),
    );
  }
}


class Margin extends StatelessWidget {
  final EdgeInsets margin;
  final Widget child;

  const Margin({super.key, required this.margin, required this.child});

  @override
  Widget build(BuildContext context) => Padding(padding: margin, child: child);
}

class ProcessSection extends StatelessWidget {
  final bool isMobile;
  const ProcessSection({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = const Color(0xFF0E670F);
    final surfaceColor = Theme.of(context).colorScheme.surface;

    final steps = [
      {
        'step': '01',
        'title': 'Understanding Your Brand',
        'desc': 'Deep dive into your vision and goals.',
        'icon': Icons.search_rounded,
      },
      {
        'step': '02',
        'title': 'Research & Concept',
        'desc': 'Exploring ideas and gathering inspiration.',
        'icon': Icons.lightbulb_outline_rounded,
      },
      {
        'step': '03',
        'title': 'Design & Refinement',
        'desc': 'Creating and iterating on visuals.',
        'icon': Icons.brush_rounded,
      },
      {
        'step': '04',
        'title': 'Final Delivery',
        'desc': 'Polished files ready for launch.',
        'icon': Icons.rocket_launch_rounded,
      },
    ];

    return Container(
      width: double.infinity,
      color: surfaceColor,
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 60 : 100,
        horizontal: isMobile ? 20 : 60,
      ),
      child:
        Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Label ─────────────────────────────────────
          Text(
            'HOW I WORK',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
              color: accentColor,
            ),
          ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.2, curve: Curves.easeOut),
          const SizedBox(height: 12),
          Container(
            height: 3,
            width: 50,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ).animate().scaleX(
            delay: 300.ms,
            duration: 600.ms,
            begin: 0,
            alignment: Alignment.centerLeft,
            curve: Curves.easeOut,
          ),
          const SizedBox(height: 28),
          Text(
            'My Design Process',
            style: TextStyle(
              fontSize: isMobile ? 32 : 48,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'A streamlined approach to delivering exceptional results. Every project follows this proven framework.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              color: textColor.withOpacity(0.6),
              height: 1.6,
            ),
          ),
          SizedBox(height: isMobile ? 48 : 72),

          // Cards
          isMobile
              ? Column(
            children: List.generate(steps.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ProcessCard(
                  step: steps[i],
                  index: i,
                  accentColor: accentColor,
                  textColor: textColor,
                  isLast: i == steps.length - 1,
                  isMobile: true,
                ),
              );
            }),
          )
              : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(steps.length, (i) {
              return Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _ProcessCard(
                        step: steps[i],
                        index: i,
                        accentColor: accentColor,
                        textColor: textColor,
                        isLast: i == steps.length - 1,
                        isMobile: false,
                      ),
                    ),
                    if (i < steps.length - 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 48),
                        child: Row(
                          children: [
                            Container(
                              width: 24,
                              height: 2,
                              color: accentColor.withOpacity(0.5),
                            ),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: accentColor.withOpacity(0.7),
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ProcessCard extends StatefulWidget {
  final Map<String, dynamic> step;
  final int index;
  final Color accentColor;
  final Color textColor;
  final bool isLast;
  final bool isMobile;

  const _ProcessCard({
    required this.step,
    required this.index,
    required this.accentColor,
    required this.textColor,
    required this.isLast,
    required this.isMobile,
  });

  @override
  State<_ProcessCard> createState() => _ProcessCardState();
}

class _ProcessCardState extends State<_ProcessCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final accent = widget.accentColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -8 : 0, 0),
        margin: widget.isMobile
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? accent.withOpacity(0.5)
                : (isDark ? Colors.white : Colors.black).withOpacity(0.08),
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _hovered
                  ? accent.withOpacity(0.18)
                  : Colors.black.withOpacity(0.06),
              blurRadius: _hovered ? 28 : 12,
              offset: Offset(0, _hovered ? 12 : 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Number circle + icon badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Main circle with step number
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hovered
                        ? accent.withOpacity(0.18)
                        : (isDark ? Colors.white.withOpacity(0.07) : Colors.grey.shade100),
                    border: Border.all(
                      color: _hovered ? accent.withOpacity(0.6) : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      widget.step['step'] as String,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: _hovered ? accent : widget.textColor,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                // Icon badge at bottom-right
                Positioned(
                  bottom: -4,
                  right: -4,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _hovered ? accent : accent.withOpacity(0.85),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(0.35),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        widget.step['icon'] as IconData,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Title
            Text(
              widget.step['title'] as String,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: widget.textColor,
                height: 1.3,
              ),
            ),

            const SizedBox(height: 10),

            // Description
            Text(
              widget.step['desc'] as String,
              style: TextStyle(
                fontSize: 14,
                height: 1.55,
                color: widget.textColor.withOpacity(0.65),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessStepItem extends StatefulWidget {
  final Map<String, dynamic> step;
  final int index;
  final Color accentColor;
  final Color textColor;
  final bool isMobile;
  final bool isLast;

  const _ProcessStepItem({
    required this.step,
    required this.index,
    required this.accentColor,
    required this.textColor,
    required this.isMobile,
    required this.isLast,
  });

  @override
  State<_ProcessStepItem> createState() => _ProcessStepItemState();
}

class _ProcessStepItemState extends State<_ProcessStepItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final i = widget.index;
    final accent = widget.accentColor;
    final textC = widget.textColor;
    final mobile = widget.isMobile;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Row(
            children: [
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accent.withOpacity(0.4), accent],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(color: accent.withOpacity(0.5), blurRadius: 12, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),

              AnimatedScale(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                scale: _isHovered ? 1.12 : 1.0,
                alignment: Alignment.center,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: mobile ? 100 : 120,
                  height: mobile ? 100 : 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.4),
                    border: Border.all(color: accent, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(_isHovered ? 0.95 : 0.7),
                        blurRadius: _isHovered ? 45 : 30,
                        spreadRadius: _isHovered ? 12 : 8,
                      ),
                      BoxShadow(
                        color: accent.withOpacity(_isHovered ? 0.55 : 0.35),
                        blurRadius: _isHovered ? 70 : 50,
                        spreadRadius: _isHovered ? 22 : 15,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      step['step'] as String,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: mobile ? 28 : 34,
                        fontWeight: FontWeight.w900,
                        shadows: [
                          Shadow(color: Colors.black.withOpacity(0.6), blurRadius: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              )
                  .animate()
                  .scale(
                delay: (i * 220).ms,
                curve: Curves.elasticOut,
                begin: const Offset(0.0, 0.0),
                end: const Offset(1.0, 1.0),
              ),
              if (!widget.isLast)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accent, accent.withOpacity(0.4)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(color: accent.withOpacity(0.5), blurRadius: 12, spreadRadius: 1),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        Text(
          step['title'] as String,
          style: TextStyle(
            fontSize: mobile ? 20 : 24,
            fontWeight: FontWeight.w800,
            color: textC,
            letterSpacing: 0.8,
            shadows: [
              Shadow(color: accent.withOpacity(0.3), blurRadius: 10),
            ],
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: (i * 250 + 400).ms).slide(begin: const Offset(0, 0.3)),

        const SizedBox(height: 12),

        Text(
          step['desc'] as String,
          style: TextStyle(
            fontSize: mobile ? 14 : 16,
            height: 1.45,
            color: textC.withOpacity(0.78),
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: (i * 250 + 600).ms),
      ],
    );
  }
}

class PortfolioSection extends StatefulWidget {
  final bool isTablet;

  const PortfolioSection({Key? key, required this.isTablet}) : super(key: key);

  @override
  State<PortfolioSection> createState() => _PortfolioSectionState();
}

class _PortfolioSectionState extends State<PortfolioSection> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  String? _selectedCategory; // null means showing main categories

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Main categories with their data
  Map<String, Map<String, dynamic>> get _categories => {
    'Logos': {
      'icon': Icons.pentagon_outlined,
      'color': const Color(0xFF07600E),
      'description': 'Unique brand identities that stand out',
      'image': 'https://images.unsplash.com/photo-1626785774573-4b799315345d?w=400',
      'projects': [
        // ── Page 1 ──────────────────────────────────────────────
        {
          'title': 'MaluNegombo Logo',
          'description': 'Logo For Fish Sales',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/f33a1b244582719.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.png',
          'behanceUrl': 'https://www.behance.net/gallery/244582719/MaluNegombo-Logo-Logo-For-Fish-Sales',
        },
        {
          'title': 'TradeMatrix',
          'description': 'Logo For Trading Site',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/4bbf7e242749627.Y3JvcCw4MDgsNjMyLDAsMA.png',
          'behanceUrl': 'https://www.behance.net/gallery/242749627/TradeMatrix-Logo-For-Trading-Site',
        },
        {
          'title': 'Solara',
          'description': 'Logo For Beach Hotel Guest House',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/f88377241423201.Y3JvcCwxMjc4LDEwMDAsNjAsMA.png',
          'behanceUrl': 'https://www.behance.net/gallery/241423201/Solara-Logo-For-Beach-Hotel-Guest-House',
        },
        {
          'title': 'Código',
          'description': 'Modern Tech Branding',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/e2ca76239347463.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.png',
          'behanceUrl': 'https://www.behance.net/gallery/239347463/Codigo-Modern-Tech-Branding',
        },
        {
          'title': 'Nine Edge Clothing',
          'description': 'Logo Design For Clothing Brand',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/a621ee238943613.Y3JvcCwxMjc4LDEwMDAsNjAsMA.png',
          'behanceUrl': 'https://www.behance.net/gallery/238943613/Nine-Edge-Clothing-Logo-Design-For-Clothing-Brand',
        },
        {
          'title': 'TextureApparel',
          'description': 'Logo Design For Clothing Brand',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/fafceb237424451.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.png',
          'behanceUrl': 'https://www.behance.net/gallery/237424451/TextureApparel-Logo-Design-For-Clothing-Brand',
        },
        {
          'title': 'DK Photography',
          'description': 'Logo Design For Photographer',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/87d203233254805.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/233254805/DK-Photography-Logo-Design-For-Photographer',
        },
        {
          'title': 'Amith Madusanka Photography',
          'description': 'Logo Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/7ffb92219950639.Y3JvcCwxNDAwLDEwOTUsMCwxODM.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/219950639/Amith-Madusanka-Photography-Logo-Design',
        },
        {
          'title': 'Shenal Videography',
          'description': 'Videography Logo & Photography',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/2331cd222101003.Y3JvcCwxMzgwLDEwODAsMTAsMA.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/222101003/Videography-LOGO-Shenal-Videography-Photography',
        },
        {
          'title': 'Arachchi The Cafe',
          'description': 'Logo Design For Cafe & Restaurant',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/7433e2230069917.686fefa2e3044.png',
          'behanceUrl': 'https://www.behance.net/gallery/230069917/Arachchi-The-Cafe-Logo-Design-For-Cafe-Resturant',
        },
        {
          'title': 'Salon 4U',
          'description': 'Logo Design For Salon',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/5e248d233616187.Y3JvcCwxNDAwLDEwOTUsMCwyMDA.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/233616187/Salon-4U-Logo-Design-For-Salon',
        },

        // ── Page 2 ──────────────────────────────────────────────
        {
          'title': 'INO Product',
          'description': 'Logo Design For Bakery',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/22ddfe231705413.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/231705413/INO-Product-Logo-Design-For-Bakery',
        },
        {
          'title': 'ZapEat',
          'description': 'Logo Design For YT Channel',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/a613d3229662825.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/229662825/ZapEat-Logo-Design-For-YT-Channel',
        },
        {
          'title': 'MediHeart',
          'description': 'Logo Design For Medical Center',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/4763e8228655253.Y3JvcCwxMDgwLDg0NCwwLDEzMA.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/228655253/MediHeart-Logo-Design-For-Medical-Center',
        },
        {
          'title': 'COMRADE',
          'description': 'Logo Design For Clothing Brand',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/048dea226412447.Y3JvcCwxNDAwLDEwOTUsMCwxNTI.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/226412447/COMRADE-Logo-Design-For-Clothing-Brand',
        },
        {
          'title': 'ACTNOVA',
          'description': 'Logo & Brand Identity Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/488d09225017531.Y3JvcCwxNDAwLDEwOTUsMCwxNDU.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/225017531/ACTNOVA-Logo-Brand-Identity-Design',
        },
        {
          'title': 'SIVORA',
          'description': 'Modern Clothing Brand',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/f4a9ae223882899.Y3JvcCwxMjc0LDk5Niw2MywyMTc.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/223882899/SIVORA-Modern-Clothing-Brand',
        },
        {
          'title': 'SilvaRae',
          'description': 'Modern Clothing Brand',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/d4e64c223585719.Y3JvcCwxNDAwLDEwOTUsMCwyMjE.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/223585719/SilvaRae-Modern-Clothing-Brand',
        },
        {
          'title': 'Meeya.com',
          'description': 'Clothing & Photography Logo Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/2ec676222995051.Y3JvcCwxNDAwLDEwOTUsMCwyMTE.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/222995051/Meeyacom-Clothing-Photography-Logo-Design',
        },
        {
          'title': 'LA MODE',
          'description': 'Premium Branding for Clothing & Salon',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/508b7b222590035.Y3JvcCwxNDAwLDEwOTUsMCwxMzU.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/222590035/LA-MODE-Premium-Branding-for-Clothing-Salon',
        },
        {
          'title': 'ZIP Service',
          'description': 'Courier Service Branding',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/dfd2b4219571081.Y3JvcCwxMDgwLDg0NCwwLDExNw.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/219571081/ZIP-Service-Courier-Service-Branding',
        },
        {
          'title': 'Auto Electrical Logo',
          'description': '"CSR" Electrical Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/36689c219219645.Y3JvcCwxMDEyLDc5MSwzNSwxNDU.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/219219645/Auto-Electrical-Logo-CSR-Electrical-Logo',
        },
        {
          'title': 'Dog Care Logo',
          'description': 'Dog Caring Brand Identity',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/83f80b218908521.Y3JvcCw5NTIsNzQ1LDYxLDE5Mw.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/218908521/Dog-Care-Logo-Dog-Caring-Brand-Identity',
        },

        // ── Page 3 ──────────────────────────────────────────────
        {
          'title': 'Arcadia Studio',
          'description': 'Sleek & Modern Brand Identity',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/ea9ba2218899649.Y3JvcCw5MjUsNzIzLDczLDIwMQ.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/218899649/Arcadia-Studio-Sleek-Modern-Brand-Identity',
        },
        {
          'title': 'Rathnayaka Timber Store',
          'description': 'Modern Logo Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/98bef7218851803.Y3JvcCwxMDgwLDg0NCwwLDEzNg.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/218851803/Rathnayaka-Timber-Store-Modern-Logo-Design',
        },
        {
          'title': 'VOLT LOGO',
          'description': 'Powering Innovation!',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/3d98a4221188049.Y3JvcCwxNDAwLDEwOTUsMCwxOTc.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/221188049/VOLT-LOGO-Powering-Innovation',
        },
        {
          'title': 'Coffee Shop Logo',
          'description': 'Logo Design For Cafe',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/a31c2c216368513.Y3JvcCwxMDgwLDg0NCwwLDEzOQ.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/216368513/Coffee-Shop-Logo-Cafe',
        },
        {
          'title': 'Cordelle',
          'description': 'Bag Brand Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/fd0d83218483083.Y3JvcCwxMDgwLDg0NCwwLDExMg.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/218483083/Bag-Brand-LOGO-Cordelle',
        },
        {
          'title': 'CJ Mobile',
          'description': 'Mobile Repair Shop Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/005d55217527507.Y3JvcCwxMDgwLDg0NCwwLDExNw.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/217527507/Mobile-Repair-Shop-Logo-CJ-Mobile',
        },
        {
          'title': 'FHASE',
          'description': 'Clothing Brand Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/64d19b217207183.Y3JvcCwxMDgwLDg0NCwwLDg1.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/217207183/Clothing-Brand-Logo-FHASE',
        },
        {
          'title': 'Scholarly Path',
          'description': 'Education Center Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/9dcdfc216702551.Y3JvcCwxMDgwLDg0NCwwLDEyMg.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/216702551/Education-Center-Logo-Scholarly-Path',
        },
        {
          'title': 'Grain Logo Design',
          'description': 'Grain Brand Identity',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/b9be69215745653.Y3JvcCwxMDgwLDg0NCwwLDE0NA.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/215745653/Grain-Logo-Design',
        },
        {
          'title': 'ThunderFIT',
          'description': 'Fitness Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/454f18215344167.Y3JvcCwxMDgwLDg0NCwwLDg4.png',
          'behanceUrl': 'https://www.behance.net/gallery/215344167/ThunderFIT-Fitness-LOGO',
        },
        {
          'title': 'Landscaping LOGO',
          'description': 'Garden & Landscaping Brand',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/740c1e215285269.Y3JvcCwxMDgwLDg0NCwwLDE0Nw.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/215285269/Landscaping-LOGO',
        },
        {
          'title': 'ULTRA Clothing Brand',
          'description': 'Clothing Brand Logo',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/6b17b9214666793.Y3JvcCwxMDgwLDg0NCwwLDEwNg.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/214666793/ULTRA-Clothing-Brand',
        },

        // ── Page 4 ──────────────────────────────────────────────
        {
          'title': 'Beautiex',
          'description': 'Fancy & Elegant Logo Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/8060e3213239795.Y3JvcCwyMDQ4LDE2MDEsMCwyMjM.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/213239795/Beautiex-Fancy-Elegant-Logo-Design',
        },
        {
          'title': 'Bull Charge',
          'description': 'Branding Logo Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/f7c572203738017.Y3JvcCwyMDQ4LDE2MDEsMCwyNjg.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/203738017/Bull-Charge-Branding-LOGO-Design',
        },
        {
          'title': 'VERVE',
          'description': 'Clothing Brand Design',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/488c18200600117.Y3JvcCwxNzAxLDEzMzEsMTUxLDM1Mw.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/200600117/VERVE-Clothing-Brand-Design',
        },
        {
          'title': 'New Logo Design',
          'description': 'Custom Logo For Customer',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/8b59ff200024253.Y3JvcCwxNzAxLDEzMzEsMTcyLDM1OA.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/200024253/New-LOGO-Design-for-Customer',
        },
        {
          'title': 'Logo Designs Collection',
          'description': 'Various Logo Designs',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/e2b110198842971.Y3JvcCw5OTksNzgyLDAsMTA4.jpg',
          'behanceUrl': 'https://www.behance.net/gallery/198842971/Here-some-another-new-logo-designs',
        },
      ],
    },

    'UI Design': {
      'icon': Icons.palette_outlined,
      'color': const Color(0xFFEC4899),
      'description': 'Intuitive interfaces & user experiences',
      'image': 'assests/image/uidesign.png',
      'projects': [
        {
          'title': 'Employee Management System',
          'description': 'University Employee Management UI',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/985082198333809.Y3JvcCwxMzgwLDEwODAsMjY2LDA.png',
          'behanceUrl': 'https://www.behance.net/gallery/198333809/Employee-Management-System',
        },
        {
          'title': 'BirdTrace App',
          'description': 'Bird Detection System Using Feathers',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/afa76a240773807.Y3JvcCwyNTU2LDIwMDAsNiww.png',
          'behanceUrl': 'https://www.behance.net/gallery/240773807/BirdTrace-App-Bird-Detection-System-Using-Feathers',
        },
      ],
    },
    'Tute Cover': {
      'icon': Icons.devices_outlined,
      'color': const Color(0xFF10B981),
      'description': 'Engaging social media & digital campaigns',
      'image': 'assests/image/tutecover.png',
      'projects': [
        {
          'title': 'Fashion Campaign',
          'description': 'Instagram series for seasonal collection launch',
          'image': 'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?w=400',
          'behanceUrl': 'https://www.behance.net/gallery/example11',
        },
        {
          'title': 'Beauty Product Launch',
          'description': 'Dynamic ad banners across web and social',
          'image': 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400',
          'behanceUrl': 'https://www.behance.net/gallery/example12',
        },
        {
          'title': 'Tech App Interface',
          'description': 'Modern mobile app UI/UX design',
          'image': 'https://images.unsplash.com/photo-1512941937669-90a1b58e7e9c?w=400',
          'behanceUrl': 'https://www.behance.net/gallery/example13',
        },
        {
          'title': 'E-commerce Platform',
          'description': 'Complete shopping experience redesign',
          'image': 'https://images.unsplash.com/photo-1460925895917-afdab827c52f?w=400',
          'behanceUrl': 'https://www.behance.net/gallery/example14',
        },
        {
          'title': 'Social Media Kit',
          'description': 'Cohesive templates for brand consistency',
          'image': 'https://images.unsplash.com/photo-1611162616305-c69b3fa7fbe0?w=400',
          'behanceUrl': 'https://www.behance.net/gallery/example15',
        },
      ],
    },

    'Illustrations': {
      'icon': Icons.brush_outlined,
      'color': const Color(0xFF10B981),
      'description': 'Creative illustrations & visual art',
      'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/6af4b8198527629.Y3JvcCw1ODcyLDQ1OTMsMTA2MSww.png',
      'projects': [
        {
          'title': 'Illustrations Collection',
          'description': 'Creative illustrations & artwork',
          'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/6af4b8198527629.Y3JvcCw1ODcyLDQ1OTMsMTA2MSww.png',
          'behanceUrl': 'https://www.behance.net/gallery/198527629/Here-Some-Illustrations',
        },
      ],
    },
  };


  void _selectCategory(String? category) {
    setState(() {
      _selectedCategory = category;
    });
    _animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 20.0 : (isTablet ? 40.0 : 80.0),
            vertical: 60.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Row(
                children: [
                  if (_selectedCategory != null)
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: textColor),
                      onPressed: () => _selectCategory(null),
                      tooltip: 'Back to categories',
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedCategory ?? 'Selected Works',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        if (_selectedCategory != null && _categories[_selectedCategory] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _categories[_selectedCategory]!['description'] as String,
                            style: TextStyle(
                              fontSize: 14,
                              color: textColor.withOpacity(0.6),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Content
              if (_selectedCategory == null)
                _buildMainCategories(textColor, isMobile, isTablet)
              else
                _buildProjectCards(textColor, isMobile, isTablet),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainCategories(Color textColor, bool isMobile, bool isTablet) {
    final crossAxisCount = isMobile ? 1 : (isTablet ? 2 : 4);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.85,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final categoryName = _categories.keys.elementAt(index);
        final category = _categories[categoryName]!;

        return _buildCategoryCard(
          categoryName,
          category,
          textColor,
        );
      },
    );
  }

  Widget _buildCategoryCard(String name, Map<String, dynamic> data, Color textColor) {
    final color = data['color'] as Color;
    final icon = data['icon'] as IconData;
    final image = data['image'] as String;
    final description = data['description'] as String;
    final projectCount = (data['projects'] as List).length;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _selectCategory(name),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // Background image with overlay
                Positioned.fill(
                  child: _smartImage(
                    image,
                    fit: BoxFit.cover,
                    errorWidget: Container(
                      color: color.withOpacity(0.1),
                      child: Icon(icon, size: 80, color: color.withOpacity(0.3)),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.2),
                          Colors.black.withOpacity(0.8),
                        ],
                      ),
                    ),
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            '$projectCount Projects',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text(
                                  'View More',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectCards(Color textColor, bool isMobile, bool isTablet) {
    if (_selectedCategory == null) {
      return const SizedBox.shrink();
    }

    final categoryData = _categories[_selectedCategory];
    if (categoryData == null) {
      return const SizedBox.shrink();
    }

    final projects = (categoryData['projects'] as List).cast<Map<String, dynamic>>();
    final categoryColor = categoryData['color'] as Color;
    final crossAxisCount = isMobile ? 1 : (isTablet ? 2 : 5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${projects.length} ${projects.length == 1 ? 'project' : 'projects'}',
          style: TextStyle(
            fontSize: 14,
            color: textColor.withOpacity(0.6),
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.75,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            return _buildProjectCard(project, categoryColor, textColor);
          },
        ),
      ],
    );
  }

  Widget _smartImage(String path, {BoxFit fit = BoxFit.cover, Widget? errorWidget}) {
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    final fallback = errorWidget ?? Container(
      color: Colors.grey.withOpacity(0.08),
      child: const Icon(Icons.broken_image_outlined, color: Colors.grey, size: 48),
    );

    if (isNetwork) {
      return Image.network(path, fit: fit, errorBuilder: (_, __, ___) => fallback);
    }
    return Image.asset(path, fit: fit, errorBuilder: (_, __, ___) => fallback);
  }

  Widget _buildProjectCard(Map<String, dynamic> project, Color accentColor, Color textColor) {
    final title = project['title'] as String? ?? 'Untitled';
    final description = project['description'] as String? ?? '';
    final image = project['image'] as String? ?? '';
    final behanceUrl = project['behanceUrl'] as String? ?? '';

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Project image
              Positioned.fill(
                child: _smartImage(
                  image,
                  fit: BoxFit.cover,
                  errorWidget:Container(
                    color: accentColor.withOpacity(0.1),
                    child: Icon(Icons.image_outlined, size: 60, color: accentColor.withOpacity(0.3)),
                  ),
                ),
              ),

              // Gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.4, 1.0],
                    ),
                  ),
                ),
              ),

              // Content
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (behanceUrl.isNotEmpty) {
                            launchUrl(
                              Uri.parse(behanceUrl),
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                        icon: const Icon(Icons.launch, size: 16),
                        label: const Text('Learn More'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SkillsAndToolsSection extends StatefulWidget {
  final bool isMobile;
  const SkillsAndToolsSection({super.key, required this.isMobile});

  @override
  State<SkillsAndToolsSection> createState() => _SkillsAndToolsSectionState();
}

class _SkillsAndToolsSectionState extends State<SkillsAndToolsSection> with SingleTickerProviderStateMixin {
  late AnimationController _scrollController;
  late Animation<double> _scrollAnimation;
  int? _hoveredToolIndex;

  @override
  void initState() {
    super.initState();
    _scrollController = AnimationController(
      duration: const Duration(seconds: 25),
      vsync: this,
    )..repeat();

    _scrollAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scrollController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = const Color(0xFF0E670F);
    final secondaryAccent = const Color(0xFF15A319);

    final skills = [
      {'name': 'Logo & Brand Design', 'icon': Icons.palette_outlined},
      {'name': 'Visual Storytelling', 'icon': Icons.auto_stories_outlined},
      {'name': 'Layout & Composition', 'icon': Icons.grid_on_outlined},
      {'name': 'Color Theory', 'icon': Icons.color_lens_outlined},
      {'name': 'Typography', 'icon': Icons.text_fields_outlined},
    ];

    final tools = [
      {
        'title': 'Adobe Illustrator',
        'iconPathLight': 'assests/image/adobe-illustrator.png',
        'iconPathDark': 'assests/image/adobe-illustrator (1).png',
        'category': 'Vector Design',
        'color': const Color(0xFFFF9A00),
      },
      {
        'title': 'Adobe Photoshop',
        'iconPathLight': 'assests/image/adobe-photoshop.png',
        'iconPathDark': 'assests/image/adobe-photoshop (1).png',
        'category': 'Image Editing',
        'color': const Color(0xFF31A8FF),
      },
      {
        'title': 'Adobe Premiere Pro',
        'icon': Icons.videocam,
        'category': 'Video Editing',
        'color': const Color(0xFF9999FF),
      },
      {
        'title': 'Figma',
        'iconPathLight': 'assests/image/figma.png',
        'iconPathDark': 'assests/image/figma (1).png',
        'category': 'UI/UX Design',
        'color': const Color(0xFFF24E1E),
      },
      {
        'title': 'Canva',
        'icon': Icons.auto_awesome,
        'category': 'Quick Design',
        'color': const Color(0xFF00C4CC),
      },
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF0A0A0A), const Color(0xFF1A1A1A)],
        )
            : LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey.shade50, Colors.white],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(widget.isMobile ? 20 : 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              context: context,
              title: 'Core Skills',
              subtitle: 'The foundation of great design',
              textColor: textColor,
              accentColor: accentColor,
            ),
            const SizedBox(height: 24),
            _buildSkillsGrid(skills, textColor, accentColor, secondaryAccent),
            const SizedBox(height: 64),

            _buildSectionHeader(
              context: context,
              title: 'Tech Stack',
              subtitle: 'Tools that bring ideas to life',
              textColor: textColor,
              accentColor: accentColor,
            ),
            const SizedBox(height: 8),
            Text(
              'A curated selection of industry-leading technologies that power professional design workflows and creative excellence.',
              style: TextStyle(
                fontSize: widget.isMobile ? 14 : 16,
                color: textColor.withOpacity(0.7),
                height: 1.6,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 32),

            _buildMarquee(tools, textColor, accentColor),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Color textColor,
    required Color accentColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: widget.isMobile ? 28 : 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [accentColor, accentColor.withOpacity(0.3)],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: textColor,
                fontSize: widget.isMobile ? 26 : 36,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: widget.isMobile ? 16 : 18,
              color: accentColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSkillsGrid(
      List<Map<String, dynamic>> skills,
      Color textColor,
      Color accentColor,
      Color secondaryAccent,
      ) {
    if (widget.isMobile) {
      return Column(
        children: skills.asMap().entries.map((entry) {
          return TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 400 + (entry.key * 100)),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: _buildSkillCard(entry.value, textColor, accentColor, secondaryAccent, entry.key),
          );
        }).toList(),
      );
    } else {
      // ── Desktop: all cards in one row, equal width ──────
      return Row(
        children: skills.asMap().entries.map((entry) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: entry.key < skills.length - 1 ? 12 : 0,
              ),
              child: TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: 400 + (entry.key * 100)),
                tween: Tween(begin: 0.0, end: 1.0),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: 0.8 + (0.2 * value),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: _buildSkillCard(
                  entry.value,
                  textColor,
                  accentColor,
                  secondaryAccent,
                  entry.key,
                ),
              ),
            ),
          );
        }).toList(),
      );
    }
  }

  Widget _buildSkillCard(
      Map<String, dynamic> skill,
      Color textColor,
      Color accentColor,
      Color secondaryAccent,
      int index,
      ) {
    return _HoverSkillCard(
      skill: skill,
      textColor: textColor,
      accentColor: accentColor,
      secondaryAccent: secondaryAccent,
      isMobile: widget.isMobile,
    );
  }

  Widget _buildMarquee(
      List<Map<String, dynamic>> tools,
      Color textColor,
      Color accentColor,
      ) {
    // ── Responsive height & card width based on screen ──────
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallDesktop = screenWidth < 1100;
    final double marqueeHeight = widget.isMobile ? 130 : (isSmallDesktop ? 140 : 160);
    final double cardWidth   = widget.isMobile ? 200 : (isSmallDesktop ? 240 : 300);

    return Container(
      height: marqueeHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.1),
            Colors.transparent,
            accentColor.withOpacity(0.1),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.15),
            blurRadius: 30,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // ── Scrolling row ──────────────────────────────
            AnimatedBuilder(
              animation: _scrollAnimation,
              builder: (context, child) {
                const spacing = 16.0;
                final totalWidth = (cardWidth + spacing) * tools.length;
                final offset = _scrollAnimation.value * totalWidth;

                return Transform.translate(
                  offset: Offset(-offset, 0),
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: 0,
                    maxWidth: double.infinity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...tools.asMap().entries.map((e) =>
                            _buildToolCard(e.value, textColor, e.key, cardWidth)),
                        ...tools.asMap().entries.map((e) =>
                            _buildToolCard(e.value, textColor, tools.length + e.key, cardWidth)),
                      ],
                    ),
                  ),
                );
              },
            ),

            // ── Left fade ─────────────────────────────────
            Positioned(
              left: 0, top: 0, bottom: 0, width: 80,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Theme.of(context).scaffoldBackgroundColor,
                      Theme.of(context).scaffoldBackgroundColor.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),

            // ── Right fade ────────────────────────────────
            Positioned(
              right: 0, top: 0, bottom: 0, width: 80,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Theme.of(context).scaffoldBackgroundColor,
                      Theme.of(context).scaffoldBackgroundColor.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard(
      Map<String, dynamic> tool,
      Color textColor,
      int index,
      double cardWidth,        // ← now receives computed width
      ) {
    final toolColor = tool['color'] as Color;
    final isHovered = _hoveredToolIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallDesktop = screenWidth < 1100;

    // ── Responsive sizing ──────────────────────────────────
    final double iconBoxSize   = widget.isMobile ? 36 : (isSmallDesktop ? 40 : 52);
    final double iconSize      = widget.isMobile ? 18 : (isSmallDesktop ? 20 : 28);
    final double iconPad       = widget.isMobile ? 8  : (isSmallDesktop ? 10 : 12);
    final double titleFontSize = widget.isMobile ? 13 : (isSmallDesktop ? 14 : 19);
    final double chipFontSize  = widget.isMobile ? 8  : (isSmallDesktop ? 9  : 10);

    final strokeColor = isDark
        ? Colors.white.withOpacity(isHovered ? 0.70 : 0.35)
        : Colors.black.withOpacity(isHovered ? 0.65 : 0.30);

    // ── Icon widget ───────────────────────────────────────
    Widget iconWidget;
    if (tool.containsKey('iconPathLight') && tool.containsKey('iconPathDark')) {
      final iconPath = isDark ? tool['iconPathDark'] : tool['iconPathLight'];
      iconWidget = Image.asset(
        iconPath as String,
        width: iconSize, height: iconSize,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.design_services, color: toolColor, size: iconSize),
      );
    } else if (tool.containsKey('icon')) {
      iconWidget = Icon(tool['icon'] as IconData, color: toolColor, size: iconSize);
    } else {
      iconWidget = Icon(Icons.design_services, color: toolColor, size: iconSize);
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredToolIndex = index),
      onExit:  (_) => setState(() => _hoveredToolIndex = null),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: cardWidth,
        margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
        padding: EdgeInsets.all(widget.isMobile ? 12 : (isSmallDesktop ? 14 : 20)),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: strokeColor,
            width: isHovered ? 2.2 : 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: toolColor.withOpacity(isHovered ? 0.25 : 0.1),
              blurRadius: isHovered ? 20 : 12,
              offset: Offset(0, isHovered ? 8 : 4),
            ),
          ],
        ),
        transform: isHovered
            ? (Matrix4.identity()..translate(0.0, -4.0))
            : Matrix4.identity(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                // Icon box
                Container(
                  width: iconBoxSize,
                  height: iconBoxSize,
                  padding: EdgeInsets.all(iconPad),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        toolColor.withOpacity(0.2),
                        toolColor.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: FittedBox(fit: BoxFit.contain, child: iconWidget),
                ),
                const Spacer(),
                // Category chip
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isMobile ? 6 : 8,
                    vertical: widget.isMobile ? 3 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: toolColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tool['category'] as String,
                    style: TextStyle(
                      fontSize: chipFontSize,
                      fontWeight: FontWeight.w600,
                      color: toolColor,
                      letterSpacing: 0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            SizedBox(height: widget.isMobile ? 8 : 12),
            // Tool title
            Text(
              tool['title'] as String,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: titleFontSize,
                color: textColor,
                letterSpacing: -0.3,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverSkillCard extends StatefulWidget {
  final Map<String, dynamic> skill;
  final Color textColor;
  final Color accentColor;
  final Color secondaryAccent;
  final bool isMobile;

  const _HoverSkillCard({
    required this.skill,
    required this.textColor,
    required this.accentColor,
    required this.secondaryAccent,
    required this.isMobile,
  });

  @override
  State<_HoverSkillCard> createState() => _HoverSkillCardState();
}

class _HoverSkillCardState extends State<_HoverSkillCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: EdgeInsets.only(bottom: widget.isMobile ? 12 : 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),  // ← lift on hover
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _hovered
                ? [
              widget.accentColor.withOpacity(0.18),
              widget.secondaryAccent.withOpacity(0.12),
            ]
                : [
              widget.accentColor.withOpacity(0.08),
              widget.secondaryAccent.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withOpacity(0.55)
                : widget.accentColor.withOpacity(0.2),
            width: _hovered ? 1.8 : 1.5,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: widget.accentColor.withOpacity(0.22),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ]
              : [
            BoxShadow(
              color: widget.accentColor.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Icon container ───────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _hovered
                    ? widget.accentColor.withOpacity(0.2)
                    : widget.accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.skill['icon'] as IconData,
                color: _hovered
                    ? widget.accentColor
                    : widget.accentColor.withOpacity(0.8),
                size: _hovered ? 22 : 20,   // ← slight icon grow on hover
              ),
            ),
            const SizedBox(height: 10),

            // ── Label ────────────────────────────────
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                color: _hovered ? widget.accentColor : widget.textColor,
                fontSize: 13,
                fontWeight: _hovered ? FontWeight.w700 : FontWeight.w600,
                letterSpacing: 0.2,
              ),
              child: Text(
                widget.skill['name'] as String,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Testimonials Section
class TestimonialsSection extends StatefulWidget {
  final bool isMobile;
  const TestimonialsSection({super.key, required this.isMobile});

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  static const _autoPlayDuration = Duration(seconds: 5);
  static const _animDuration = Duration(milliseconds: 450);

  final PageController _pageController = PageController();
  Timer? _autoPlayTimer;
  Timer? _progressTimer;

  int _currentIndex = 0;
  double _progress = 0.0; // 0.0 → 1.0

  static const _testimonials = [
    _Testimonial(
      quote:
      "Sadeepa's designs have transformed our brand's visual identity. The attention to detail and creative thinking is exactly what we needed!",
      company: 'Rayan Primeum',
      author: 'Rayan',
      role: 'CEO',
      initial: 'R',
    ),
    _Testimonial(
      quote:
      "Working with Sadeepa was a pleasure. He understood our vision perfectly and delivered cover page designs that exceeded our expectations.",
      company: 'Vidhara',
      author: 'Prasanna',
      role: 'Maths Teacher',
      initial: 'P',
    ),
    _Testimonial(
      quote:
      "The best place for creative logo design. Thank you for creating a beautiful design for my small business — a truly great creation. Highly recommended!",
      company: 'Mykie',
      author: 'Maduki Perera',
      role: 'Business Owner',
      initial: 'M',
    ),
    _Testimonial(
      quote:
      "Sadeepa delivered high-quality creative work on time and was very responsive throughout the project. Truly professional.",
      company: 'SLITE College',
      author: 'Chamudhi Uduwaka',
      role: 'Science Teacher',
      initial: 'C',
    ),
    _Testimonial(
      quote:
      "Excellent attention to brand consistency and modern aesthetics. Our social media engagement increased noticeably after the rebrand.",
      company: 'JK Lanka Enterprises',
      author: 'Kanchana Lakamali',
      role: 'Director',
      initial: 'K',
    ),
    _Testimonial(
      quote:
      "The packaging and promotional designs were stunning and helped our product stand out on shelves immediately.",
      company: 'Sunray Lanka PVT',
      author: 'Ayesha',
      role: 'Owner',
      initial: 'A',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _progressTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _progressTimer?.cancel();
    _autoPlayTimer?.cancel();
    setState(() => _progress = 0.0);

    // Tick progress every 50 ms
    const tickInterval = Duration(milliseconds: 50);
    final steps = _autoPlayDuration.inMilliseconds / tickInterval.inMilliseconds;
    final increment = 1.0 / steps;

    _progressTimer = Timer.periodic(tickInterval, (_) {
      if (!mounted) return;
      setState(() => _progress = (_progress + increment).clamp(0.0, 1.0));
    });

    _autoPlayTimer = Timer(_autoPlayDuration, _nextPage);
  }

  void _nextPage() {
    if (!mounted) return;
    final next = (_currentIndex + 1) % _testimonials.length;
    _pageController.animateToPage(
      next,
      duration: _animDuration,
      curve: Curves.easeInOut,
    );
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: _animDuration,
      curve: Curves.easeInOut,
    );
  }

  void _prevPage() {
    final prev =
        (_currentIndex - 1 + _testimonials.length) % _testimonials.length;
    _pageController.animateToPage(
      prev,
      duration: _animDuration,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = const Color(0xFF0E670F);
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;
    final sectionBg =
    isDark ? const Color(0xFF0F0F0F) : Colors.grey.shade50;
    final cardBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.08)
        : Colors.black.withOpacity(0.06);
    final navBtnBg = isDark ? const Color(0xFF2A2A2A) : Colors.white;

    final hPad = widget.isMobile ? 20.0 : 80.0;
    final vPad = widget.isMobile ? 60.0 : 100.0;
    // Card height — taller on mobile to fit longer quotes comfortably
    final cardHeight = widget.isMobile ? 320.0 : 280.0;

    return Container(
      width: double.infinity,
      color: sectionBg,
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────
          Text(
            'TESTIMONIALS',
            style: TextStyle(
              color: accentColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'What Clients Say',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: widget.isMobile ? 30 : 40,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Don't just take my word for it. Here's what some of my clients have to say about working together.",
            style: TextStyle(
              fontSize: widget.isMobile ? 14 : 16,
              color: subTextColor,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 40),

          // ── Carousel ────────────────────────────
          SizedBox(
            height: cardHeight,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _testimonials.length,
              onPageChanged: (i) {
                setState(() => _currentIndex = i);
                _startAutoPlay();
              },
              itemBuilder: (context, index) {
                return Padding(
                  // Small horizontal gap so adjacent card peeks on wide screens
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isMobile ? 0 : 8,
                  ),
                  child: _TestimonialCard(
                    testimonial: _testimonials[index],
                    cardBg: cardBg,
                    textColor: textColor,
                    subTextColor: subTextColor,
                    accentColor: accentColor,
                    borderColor: borderColor,
                    isMobile: widget.isMobile,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // ── Progress bar ─────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 2,
              backgroundColor:
              isDark ? Colors.white12 : Colors.black.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),

          const SizedBox(height: 24),

          // ── Dots + Nav buttons ───────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Prev button
              _NavButton(
                icon: Icons.chevron_left_rounded,
                bg: navBtnBg,
                borderColor: borderColor,
                textColor: textColor,
                onTap: () {
                  _prevPage();
                  _startAutoPlay();
                },
              ),

              const SizedBox(width: 16),

              // Dots
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(_testimonials.length, (i) {
                  final active = i == _currentIndex;
                  return GestureDetector(
                    onTap: () {
                      _goToPage(i);
                      _startAutoPlay();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: active ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? accentColor
                            : (isDark
                            ? Colors.white24
                            : Colors.black.withOpacity(0.18)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(width: 16),

              // Next button
              _NavButton(
                icon: Icons.chevron_right_rounded,
                bg: navBtnBg,
                borderColor: borderColor,
                textColor: textColor,
                onTap: () {
                  _nextPage();
                  _startAutoPlay();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Individual Card
// ─────────────────────────────────────────────
class _TestimonialCard extends StatelessWidget {
  final _Testimonial testimonial;
  final Color cardBg;
  final Color textColor;
  final Color subTextColor;
  final Color accentColor;
  final Color borderColor;
  final bool isMobile;

  const _TestimonialCard({
    required this.testimonial,
    required this.cardBg,
    required this.textColor,
    required this.subTextColor,
    required this.accentColor,
    required this.borderColor,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 22 : 30),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Opening quote mark
          Text(
            '\u201C',
            style: TextStyle(
              fontSize: 64,
              height: 0.75,
              color: accentColor.withOpacity(0.85),
              fontWeight: FontWeight.w300,
            ),
          ),
          const SizedBox(height: 10),

          // Quote text — scrollable if it overflows
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Text(
                testimonial.quote,
                style: TextStyle(
                  fontSize: isMobile ? 14.5 : 16,
                  height: 1.6,
                  color: textColor.withOpacity(0.9),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ── Stars ────────────────────────────────
          Row(
            children: List.generate(
              5,
                  (_) => Padding(
                padding: const EdgeInsets.only(right: 3),
                child: Icon(Icons.star_rounded,
                    size: 16, color: accentColor),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // ── Author row ───────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withOpacity(0.12),
                  border: Border.all(
                    color: accentColor.withOpacity(0.25),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  testimonial.initial,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      testimonial.company,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${testimonial.author} · ${testimonial.role}',
                      style: TextStyle(
                        fontSize: 13,
                        color: subTextColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Nav Button
// ─────────────────────────────────────────────
class _NavButton extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.bg,
    required this.borderColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: textColor),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Data model
// ─────────────────────────────────────────────
class _Testimonial {
  final String quote;
  final String company;
  final String author;
  final String role;
  final String initial;

  const _Testimonial({
    required this.quote,
    required this.company,
    required this.author,
    required this.role,
    required this.initial,
  });
}



class SocialIconButton extends StatefulWidget {
  final FaIconData icon;
  final String url;
  final String tooltip;
  final Color brandColor;

  const SocialIconButton({
    super.key,
    required this.icon,
    required this.url,
    required this.tooltip,
    required this.brandColor,
  });

  @override
  State<SocialIconButton> createState() => _SocialIconButtonState();
}

class _SocialIconButtonState extends State<SocialIconButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveColor = isDark
        ? widget.brandColor.withOpacity(0.92)
        : widget.brandColor;

    final hoverColor = isDark
        ? widget.brandColor.withOpacity(1.0)
        : widget.brandColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_isHovered ? 1.18 : 1.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            hoverColor: effectiveColor.withOpacity(isDark ? 0.18 : 0.11),
            splashColor: effectiveColor.withOpacity(0.3),
            highlightColor: Colors.transparent,
            onTap: () => launchUrl(Uri.parse(widget.url)),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: _isHovered
                    ? [
                  BoxShadow(
                    color: effectiveColor.withOpacity(isDark ? 0.35 : 0.22),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
                    : null,
              ),
              child: FaIcon(
                widget.icon,
                size: 28,
                color: _isHovered ? hoverColor : effectiveColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black87;
    final accentColor = const Color(0xFF0E670F);
    final subTextColor = textColor.withOpacity(0.6);

    return Padding(
      padding: const EdgeInsets.all(80.0),
      child: Column(
        children: [
          // ── Wave color animated headline ───────────────
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: const [
                      Color(0xFF0E670F), // dark green
                      Color(0xFF4CAF50), // mid green
                      Color(0xFF81C784), // light green
                      Color(0xFF4CAF50), // mid green
                      Color(0xFF0E670F), // dark green
                    ],
                    stops: const [0.0, 0.3, 0.5, 0.9, 1.0],
                    begin: Alignment(_controller.value * 4 - 2, 0),
                    end: Alignment(_controller.value * 4 - 1, 0),
                    tileMode: TileMode.mirror,
                  ).createShader(bounds);
                },
                child: Text(
                  "Let's Work Together",
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Colors.white, // required for ShaderMask
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),
          Text(
            'Have a project in mind or need a creative designer?\nLet\'s create something amazing together.',
            style: TextStyle(fontSize: 16, color: subTextColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            'Phone | WhatsApp: +94-742710168\nEmail: info.sdesign@gmail.com',
            style: TextStyle(fontSize: 14, color: subTextColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SocialIconButton(
                icon: FontAwesomeIcons.linkedin,
                url: 'https://www.linkedin.com/in/sadeepa-dilshan-81aa89245/',
                tooltip: 'LinkedIn',
                brandColor: const Color(0xFF0A66C2),
              ),
              const SizedBox(width: 32),
              SocialIconButton(
                icon: FontAwesomeIcons.behance,
                url: 'https://www.behance.net/sadeepadilshan4',
                tooltip: 'Behance',
                brandColor: const Color(0xFF1769FF),
              ),
              const SizedBox(width: 32),
              SocialIconButton(
                icon: FontAwesomeIcons.pinterest,
                url: 'https://www.pinterest.com/sadeepa_dil/',
                tooltip: 'Pinterest',
                brandColor: const Color(0xFFE60023),
              ),
              const SizedBox(width: 32),
              SocialIconButton(
                icon: FontAwesomeIcons.dribbble,
                url: 'https://dribbble.com/...',
                tooltip: 'Dribbble',
                brandColor: const Color(0xFFEA4C89),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              final Uri emailUri =
              Uri(scheme: 'mailto', path: 'hello@sdesign.com');
              if (await canLaunchUrl(emailUri)) {
                launchUrl(emailUri);
              }
            },
            icon: const Icon(Icons.email, color: Colors.white),
            label: const Text('Get In Touch'),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              padding:
              const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.grey;
    final surfaceColor = Theme.of(context).colorScheme.surface; // Theme-aware surface
    final accentColor = const Color(0xFF0E670F);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      color: surfaceColor, // Theme-aware surface instead of hardcoded
      child: Column(
        children: [
          Text(
            '© 2026 Sadeepa Dilshan. All rights reserved.',
            style: TextStyle(color: textColor),
          ),
          const SizedBox(height: 4),
          Text(
            '| Designed by Código |',
            style: TextStyle(color: accentColor, fontStyle: FontStyle.italic), // Use end color
          ),
        ],
      ),
    );
  }
}