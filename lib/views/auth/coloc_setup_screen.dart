import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../home/dashboard_screen.dart';
import '../../main.dart';

class ColocSetupScreen extends StatefulWidget {
  const ColocSetupScreen({super.key});

  @override
  State<ColocSetupScreen> createState() => _ColocSetupScreenState();
}

class _ColocSetupScreenState extends State<ColocSetupScreen> {
  bool _isCreate = true; // true = Créer, false = Rejoindre

  final _colocNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _inviteCodeController = TextEditingController();

  @override
  void dispose() {
    _colocNameController.dispose();
    _addressController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  // ────────────────────────────────────────────────────────────────────────────
  Future<void> _create() async {
    final name = _colocNameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Veuillez entrer un nom pour la colocation');
      return;
    }
    final auth = context.read<AuthProvider>();
    final colocProvider = context.read<ColocationProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final ok = await colocProvider.createColocation(name: name, admin: user);
    if (!mounted) return;
    if (ok) {
      auth.refreshUser(
        user.copyWith(role: 'admin', colocId: colocProvider.currentColoc?.id),
      );
      _goToDashboard();
    } else {
      _showSnack(colocProvider.error ?? 'Erreur lors de la création');
    }
  }

  Future<void> _join() async {
    final code = _inviteCodeController.text.trim().toUpperCase();
    if (code.length != 6) {
      _showSnack('Le code doit contenir 6 caractères');
      return;
    }
    final auth = context.read<AuthProvider>();
    final colocProvider = context.read<ColocationProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final ok =
        await colocProvider.joinColocation(inviteCode: code, user: user);
    if (!mounted) return;
    if (ok) {
      auth.refreshUser(
        user.copyWith(
            role: 'member', colocId: colocProvider.currentColoc?.id),
      );
      _goToDashboard();
    } else {
      _showSnack(colocProvider.error ?? 'Code invalide, réessayez');
    }
  }

  void _goToDashboard() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (_) => false,
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<ColocationProvider>().isLoading;

    return Scaffold(
      // Purple-to-indigo gradient background
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9B59F5), Color(0xFF7C3AED)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ─────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Trouvez votre coloc\'',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Créez une nouvelle colocation ou rejoignez-\nen une existante',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        await context.read<AuthProvider>().logout();
                        if (context.mounted) {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(builder: (_) => const AuthWrapper()),
                            (route) => false,
                          );
                        }
                      },
                      icon: const Icon(Icons.logout, color: Colors.white70, size: 20),
                      label: const Text(
                        'Quitter',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Hero image ────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    'https://images.unsplash.com/photo-1529156069898-49953e39b3ac'
                    '?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=900&q=80',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                          child: Icon(Icons.people, color: Colors.white, size: 40),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Bottom white card ─────────────────────────────────────
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Segmented control ─────────────────────────
                        _SegmentedTab(
                          isCreate: _isCreate,
                          onCreateTap: () =>
                              setState(() => _isCreate = true),
                          onJoinTap: () =>
                              setState(() => _isCreate = false),
                        ),

                        const SizedBox(height: 28),

                        // ── Form fields ───────────────────────────────
                        if (_isCreate) ...[
                          _buildLabel('Nom de la colocation'),
                          const SizedBox(height: 8),
                          _buildField(
                            controller: _colocNameController,
                            hint: 'Ex: Appart du Centre',
                            suffix: const Icon(
                              Icons.home_outlined,
                              color: Color(0xFFBBBBBB),
                              size: 20,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildLabel('Adresse'),
                          const SizedBox(height: 8),
                          _buildField(
                            controller: _addressController,
                            hint: '15 rue de la République, Paris',
                          ),
                        ] else ...[
                          _buildLabel("Code d'invitation"),
                          const SizedBox(height: 8),
                          _buildField(
                            controller: _inviteCodeController,
                            hint: 'Ex: AB12CD',
                            textCapitalization: TextCapitalization.characters,
                            suffix: const Icon(
                              Icons.vpn_key_outlined,
                              color: Color(0xFFBBBBBB),
                              size: 20,
                            ),
                          ),
                        ],

                        const SizedBox(height: 28),

                        // ── Primary button ────────────────────────────
                        isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _PrimaryButton(
                                label: _isCreate
                                    ? 'Créer ma colocation'
                                    : 'Rejoindre la colocation',
                                onPressed:
                                    _isCreate ? _create : _join,
                              ),

                        const SizedBox(height: 14),

                        // ── Hint text ─────────────────────────────────
                        Center(
                          child: Text.rich(
                            TextSpan(
                              text: _isCreate
                                  ? 'Vous recevrez un '
                                  : 'Demandez le code à votre ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade500,
                              ),
                              children: [
                                TextSpan(
                                  text: _isCreate
                                      ? 'code d\'invitation'
                                      : 'administrateur',
                                  style: const TextStyle(
                                    color: Color(0xFF7C3AED),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: _isCreate
                                      ? ' à partager'
                                      : ' de la colocation',
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    Widget? suffix,
    TextCapitalization textCapitalization = TextCapitalization.sentences,
  }) {
    return TextField(
      controller: controller,
      textCapitalization: textCapitalization,
      style: const TextStyle(fontSize: 15, color: Color(0xFF374151)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: suffix != null
            ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: suffix,
              )
            : null,
        suffixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
        ),
      ),
    );
  }
}

// ── Segmented Tab ────────────────────────────────────────────────────────────
class _SegmentedTab extends StatelessWidget {
  final bool isCreate;
  final VoidCallback onCreateTap;
  final VoidCallback onJoinTap;

  const _SegmentedTab({
    required this.isCreate,
    required this.onCreateTap,
    required this.onJoinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _Tab(
            label: 'Créer',
            isActive: isCreate,
            activeColor: const Color(0xFFF97316),
            onTap: onCreateTap,
          ),
          _Tab(
            label: 'Rejoindre',
            isActive: !isCreate,
            activeColor: const Color(0xFFF97316),
            onTap: onJoinTap,
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isActive ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.30),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: isActive ? Colors.white : Colors.grey.shade500,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Primary button ────────────────────────────────────────────────────────────
class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF97316),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
