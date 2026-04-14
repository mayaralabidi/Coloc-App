import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../controllers/expenses_controller.dart';
import '../../models/expense_model.dart';
import '../../models/user_model.dart';
import '../widgets/gradient_button.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final List<String> _selectedMemberIds = [];
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coloc = context.watch<ColocationProvider>();
    final auth = context.read<AuthProvider>();
    final expenses = context.read<ExpensesProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Nouvelle Dépense", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Titre de la dépense", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: "Ex: Courses au supermarché",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 24),
            const Text("Montant (DT)", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "0.00",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                prefixIcon: const Icon(Icons.attach_money),
              ),
            ),
            const SizedBox(height: 24),
            const Text("Partager avec", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            // Roommate selection list
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: coloc.members.length,
                itemBuilder: (context, index) {
                  final member = coloc.members[index];
                  // Automatically include creator in split selection logic if needed, 
                  // but here we let users toggle everyone.
                  final isSelected = _selectedMemberIds.contains(member.id);
                  
                  return CheckboxListTile(
                    title: Text(member.name),
                    value: isSelected,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selectedMemberIds.add(member.id);
                        } else {
                          _selectedMemberIds.remove(member.id);
                        }
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: const Color(0xFF8B5CF6),
                    checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            _isSaving 
              ? const Center(child: CircularProgressIndicator())
              : GradientButton(
                  text: "Ajouter la dépense",
                  onPressed: () async {
                    if (_titleController.text.isEmpty || _amountController.text.isEmpty || _selectedMemberIds.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Veuillez remplir tous les champs et sélectionner au moins un colocataire')),
                      );
                      return;
                    }

                    setState(() => _isSaving = true);
                    try {
                      final amount = double.tryParse(_amountController.text) ?? 0.0;
                      final newExpense = ExpenseModel(
                        id: '', 
                        title: _titleController.text,
                        amount: amount,
                        paidById: auth.currentUser!.id,
                        splitWithIds: _selectedMemberIds,
                        date: DateTime.now(),
                        colocId: auth.currentUser!.colocId!,
                      );
                      
                      await expenses.addExpense(newExpense);
                      if (mounted) Navigator.pop(context);
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erreur: $e')),
                        );
                      }
                    } finally {
                      setState(() => _isSaving = false);
                    }
                  },
                ),
          ],
        ),
      ),
    );
  }
}
