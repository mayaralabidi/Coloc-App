import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../controllers/expenses_controller.dart';
import '../../models/expense_model.dart';
import '../../models/user_model.dart';
import 'add_expense_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser?.colocId != null) {
        context.read<ExpensesProvider>().init(auth.currentUser!.colocId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final expensesProvider = context.watch<ExpensesProvider>();
    final auth = context.watch<AuthProvider>();
    final coloc = context.watch<ColocationProvider>();
    
    final expenses = expensesProvider.expenses;
    final currentUserId = auth.currentUser?.id ?? '';
    final balances = expensesProvider.calculateBalances(currentUserId);

    // Calculate total spent by user this month (real data)
    final totalSpentThisMonth = expenses
        .where((e) => e.date.month == DateTime.now().month && e.category != 'Repayment')
        .fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Stack(
        children: [
          // ── Purple Header Background ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 250,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.only(top: 60, left: 24, right: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        'Dépenses',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Month Dropdown (Restored UI)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Text('Mars 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        SizedBox(width: 8),
                        Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // ── Scrollable Body ──
          Positioned.fill(
            top: 170, // Start below header logic
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Floating Bar Chart Card (Restored UI) ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6D28D9),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                         BoxShadow(
                           color: const Color(0xFF6D28D9).withOpacity(0.3),
                           blurRadius: 15,
                           offset: const Offset(0, 10),
                         ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total ce mois',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${totalSpentThisMonth.toStringAsFixed(0)} DT',
                          style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 24),
                        _buildCustomBarChart(),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // ── Qui doit quoi ──
                  const Text(
                    'Qui doit quoi',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 16),
                  
                  if (balances.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text("Tout est en ordre ! Personne ne doit rien.", style: TextStyle(color: Colors.grey)),
                    )
                  else
                    ...balances.entries.map((entry) {
                      final memberId = entry.key;
                      final balance = entry.value;
                      if (balance.abs() < 0.01) return const SizedBox.shrink();

                      final member = coloc.members.firstWhere((m) => m.id == memberId, orElse: () => auth.currentUser!);
                      final isOwedByMe = balance < 0; // Negative means I owe them

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildDebtCard(
                          member.name, 
                          isOwedByMe ? 'Tu dois' : 'On te doit', 
                          '${balance.abs().toStringAsFixed(0)} DT', 
                          isOwedByMe, 
                          _getAvatarEmoji(index: coloc.members.indexOf(member)),
                          onReimburse: () async {
                            await expensesProvider.reimburse(
                              fromId: currentUserId, 
                              toId: memberId, 
                              amount: balance.abs(), 
                              colocId: auth.currentUser!.colocId!,
                            );
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Remboursement enregistré !')),
                              );
                            }
                          },
                        ),
                      );
                    }),
                  
                  const SizedBox(height: 32),
                  
                  // ── Transactions récentes ──
                  const Text(
                    'Transactions récentes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 16),
                  
                  if (expensesProvider.isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (expenses.isEmpty)
                    const Center(child: Text("Aucune transaction pour le moment", style: TextStyle(color: Colors.grey)))
                  else
                    ...expenses.map((e) => _buildTransactionItem(e, coloc.members)),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
        },
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  String _getAvatarEmoji({int index = 0}) {
    const emojis = ['👨', '👱‍♀️', '👨‍🦲', '👩', '👱‍♂️'];
    return emojis[index % emojis.length];
  }

  Widget _buildCustomBarChart() {
    return SizedBox(
      height: 100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildBar(0.4, 'Lun'),
          _buildBar(0.25, 'Mar'),
          _buildBar(0.5, 'Mer'),
          _buildBar(0.35, 'Jeu'),
          _buildBar(0.65, 'Ven'),
          _buildBar(0.45, 'Sam'),
          _buildBar(0.55, 'Dim'),
        ],
      ),
    );
  }

  Widget _buildBar(double heightFraction, String day) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 32,
          height: 80 * heightFraction,
          decoration: const BoxDecoration(
            color: Color(0xFFF97316),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day,
          style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildDebtCard(String name, String statusText, String amount, bool isOwedByMe, String emoji, {VoidCallback? onReimburse}) {
    Color cardColor = isOwedByMe ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4);
    Color textColor = isOwedByMe ? const Color(0xFFDC2626) : const Color(0xFF0F766E);
    Color avatarColor = isOwedByMe ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: textColor.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: avatarColor,
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(statusText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
                Text(name, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          Text(amount, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
          const SizedBox(width: 12),
          if (isOwedByMe)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(80, 36),
                elevation: 0,
              ),
              onPressed: onReimburse,
              child: const Text('Rembourser', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(ExpenseModel expense, List<UserModel> members) {
    final payer = members.firstWhere((m) => m.id == expense.paidById, orElse: () => UserModel(id: '', name: 'Inconnu', email: ''));
    final isRepayment = expense.category == 'Repayment';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isRepayment ? const Color(0xFFF0FDF4) : const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isRepayment ? Icons.handshake_outlined : (expense.category == 'Courses' ? Icons.shopping_cart_outlined : Icons.receipt_long_outlined),
              color: isRepayment ? const Color(0xFF10B981) : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expense.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  isRepayment 
                    ? 'De ${payer.name} pour ${members.firstWhere((m) => m.id == expense.splitWithIds.first, orElse: () => UserModel(id: '', name: '?', email: '')).name}'
                    : 'Payé par ${payer.name}', 
                  style: const TextStyle(fontSize: 12, color: Colors.grey)
                ),
              ],
            ),
          ),
          Text(
            '${expense.amount.toStringAsFixed(0)} DT', 
            style: TextStyle(
              fontWeight: FontWeight.w900, 
              fontSize: 16,
              color: isRepayment ? const Color(0xFF10B981) : Colors.black
            )
          ),
        ],
      ),
    );
  }
}
