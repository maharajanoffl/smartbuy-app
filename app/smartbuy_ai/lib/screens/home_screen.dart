import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/winner_banner.dart';
import '../widgets/product_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/search_bar_widget.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  String         _region       = 'IN';
  bool           _isLoading    = false;
  int            _loadingStep  = 0;
  String         _error        = '';
  String         _searchedQ    = '';
  ProductResult? _result;

  final _quickTags = [
    ('📱', 'iPhone 15 Pro'),
    ('🎧', 'boAt Airdopes 141'),
    ('📺', 'Samsung 55 inch 4K TV'),
    ('💻', 'MacBook Air M2'),
    ('👟', 'Nike Air Max'),
    ('💄', 'Lakme lipstick'),
    ('⌚', 'Apple Watch Series 9'),
    ('🎮', 'PS5 controller'),
  ];

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading   = true;
      _error       = '';
      _result      = null;
      _searchedQ   = query;
      _loadingStep = 0;
    });

    // Animate loading steps
    for (int i = 1; i <= 5; i++) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(() => _loadingStep = i);
    }

    try {
      final result = await ApiService.search(query: query, region: _region);
      if (!mounted) return;
      setState(() { _result = result; _isLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString().contains('NO_RESULTS')
          ? '🔍 No products found. Try different keywords.'
          : e.toString().contains('SERVER_ERROR')
            ? '⚠️ Server error. Backend running-ஆ check பண்ணு.'
            : '⚠️ ${e.toString()}';
      });
    }
  }

  Future<void> _logout() async {
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: NestedScrollView(
        headerSliverBuilder: (_,__) => [_appBar()],
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _hero(),
              _regionToggle(),
              const SizedBox(height: 16),
              SearchBarWidget(
                controller: _searchCtrl,
                onSearch:   _search,
                isLoading:  _isLoading,
              ),
              const SizedBox(height: 12),
              _quickTagsRow(),
              const SizedBox(height: 20),
              if (_error.isNotEmpty)    _errorBox(),
              if (_isLoading)           LoadingWidget(step: _loadingStep),
              if (_result != null && !_isLoading) _results(),
              if (_result == null && !_isLoading && _error.isEmpty) _emptyState(),
            ],
          ),
        ),
      ),
    );
  }

  SliverAppBar _appBar() => SliverAppBar(
    pinned: true,
    backgroundColor: AppColors.bg.withOpacity(0.96),
    elevation: 0,
    title: RichText(
      text: TextSpan(
        style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w800),
        children: const [
          TextSpan(text: 'Smart',  style: TextStyle(color: AppColors.textColor)),
          TextSpan(text: 'Buy',    style: TextStyle(color: AppColors.accent)),
          TextSpan(text: ' AI',    style: TextStyle(color: AppColors.accent2, fontSize: 13)),
        ],
      ),
    ),
    actions: [
      // ── User avatar ──────────────────────────────────────
      if (AuthService.photoUrl != null)
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: CircleAvatar(
            radius: 16,
            backgroundImage: NetworkImage(AuthService.photoUrl!),
          ),
        ),
      // ── Logout button ─────────────────────────────────────
      IconButton(
        icon: const Icon(Icons.logout_rounded, size: 20, color: AppColors.muted),
        tooltip: 'Logout',
        onPressed: _logout,
      ),
      // ── AI badge ──────────────────────────────────────────
      Container(
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFFFF4500)]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text('⚡ AI', style: GoogleFonts.syne(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
      ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: AppColors.border),
    ),
  );

  Widget _hero() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Column(
      children: [
        // User greeting
        if (AuthService.isLoggedIn)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Welcome, ${AuthService.displayName.split(' ').first}! 👋',
              style: TextStyle(color: AppColors.accent2, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.1),
            border: Border.all(color: AppColors.accent.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text('🤖 AI PRODUCT ANALYZER',
            style: GoogleFonts.syne(fontSize: 10, fontWeight: FontWeight.w700,
              color: AppColors.accent, letterSpacing: 1)),
        ),
        const SizedBox(height: 16),
        Text('எங்கு வாங்குவது Best?',
          textAlign: TextAlign.center,
          style: GoogleFonts.syne(fontSize: 26, fontWeight: FontWeight.w800,
            color: AppColors.textColor, letterSpacing: -1, height: 1.2)),
        const SizedBox(height: 10),
        Text(
          _region == 'IN'
            ? 'Amazon, Flipkart, Meesho, Myntra — India-ல் best deal!'
            : 'Amazon, eBay, Walmart, Best Buy — Global best deal!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.6),
        ),
      ],
    ),
  );

  // ── India / Global Toggle ─────────────────────────────
  Widget _regionToggle() => Center(
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color:        AppColors.surface,
        border:       Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggleChip('IN',     '🇮🇳 India'),
          _toggleChip('GLOBAL', '🌐 Global'),
        ],
      ),
    ),
  );

  Widget _toggleChip(String value, String label) {
    final active = _region == value;
    return GestureDetector(
      onTap: () {
        if (_region != value) {
          setState(() { _region = value; _result = null; _error = ''; });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [AppColors.accent, Color(0xFFFF4500)]) : null,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Text(label,
          style: TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.muted,
          )),
      ),
    );
  }

  Widget _quickTagsRow() => Wrap(
    spacing: 8, runSpacing: 8,
    children: _quickTags.map((t) => GestureDetector(
      onTap: () { _searchCtrl.text = t.$2; _search(t.$2); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color:        AppColors.surface2,
          border:       Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text('${t.$1} ${t.$2}',
          style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      ),
    )).toList(),
  );

  Widget _errorBox() => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color:        AppColors.red.withOpacity(0.1),
      border:       Border.all(color: AppColors.red.withOpacity(0.3)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(_error, style: const TextStyle(color: AppColors.red, fontSize: 13)),
  );

  Widget _results() {
    final r = _result!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + region badge
        Row(
          children: [
            Expanded(
              child: Text('🔍 "$_searchedQ"',
                style: GoogleFonts.syne(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textColor)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:        (_region == 'IN' ? AppColors.green : AppColors.blue).withOpacity(0.15),
                border:       Border.all(color: (_region == 'IN' ? AppColors.green : AppColors.blue).withOpacity(0.4)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(_region == 'IN' ? '🇮🇳 India' : '🌐 Global',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                  color: _region == 'IN' ? AppColors.green : AppColors.blue)),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Platform chips
        Wrap(
          spacing: 7, runSpacing: 6,
          children: r.products.map((p) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color:        AppColors.surface,
              border:       Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text('${p.emoji} ${p.platform}',
              style: const TextStyle(fontSize: 11, color: AppColors.textColor)),
          )).toList(),
        ),
        const SizedBox(height: 16),

        // AI Summary
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              AppColors.blue.withOpacity(0.07),
              AppColors.accent.withOpacity(0.04),
            ]),
            border:       Border.all(color: AppColors.blue.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color:        AppColors.blue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('🤖 AI RECOMMENDATION',
                  style: GoogleFonts.syne(fontSize: 9, fontWeight: FontWeight.w700,
                    color: AppColors.blue, letterSpacing: 1)),
              ),
              const SizedBox(height: 10),
              Text(r.summary,
                style: const TextStyle(color: AppColors.textColor, fontSize: 13, height: 1.7)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Winner
        WinnerBanner(winner: r.winner),
        const SizedBox(height: 16),

        // Product cards
        ...r.products.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ProductCard(product: e.value, isBest: e.key == 0),
        )),
      ],
    );
  }

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 60),
    child: Center(
      child: Column(
        children: [
          const Text('🛒', style: TextStyle(fontSize: 52)),
          const SizedBox(height: 14),
          Text(
            _region == 'IN'
              ? 'India-ல் product search பண்ணு!\nAI best deal காட்டும்.'
              : 'Global product search பண்ணு!\nAI worldwide best deal காட்டும்.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, fontSize: 14, height: 1.7),
          ),
        ],
      ),
    ),
  );
}
