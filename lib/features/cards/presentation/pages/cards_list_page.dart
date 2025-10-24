import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../widgets/card_summary_widget.dart';
import '../cubit/card_cubit.dart';
import '../../domain/entities/card.dart' as CardEntity;

class CardsListPage extends StatefulWidget {
  const CardsListPage({super.key});

  @override
  State<CardsListPage> createState() => _CardsListPageState();
}

class _CardsListPageState extends State<CardsListPage> {
  @override
  void initState() {
    super.initState();
    context.read<CardCubit>().loadCards();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tarjetas'),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1F2937)
            : Colors.white,
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF1F2937),
        elevation: 0,
      ),
      body: BlocBuilder<CardCubit, CardState>(
        builder: (context, state) {
          if (state is CardLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CardError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<CardCubit>().loadCards(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          } else if (state is CardLoaded) {
            return Column(
              children: [
                // Resumen de tarjetas
                CardSummaryWidget(
                  totalBalance: state.totalBalance,
                  totalAvailableCredit: state.totalAvailableCredit,
                ),
                
                // Lista de tarjetas
                Expanded(
                  child: state.cards.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.credit_card, 
                                size: 64, 
                                color: Colors.grey
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No tienes tarjetas registradas',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 8),
                              const Text('Agrega tu primera tarjeta para comenzar'),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () => context.push('/add-card'),
                                icon: const Icon(Icons.add),
                                label: const Text('Agregar Tarjeta'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.cards.length,
                          itemBuilder: (context, index) {
                            final card = state.cards[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: card.color != null 
                                      ? Color(int.parse(card.color!.replaceAll('#', '0xFF')))
                                      : Theme.of(context).primaryColor,
                                  child: Icon(
                                    card.type == CardEntity.CardType.credit 
                                        ? Icons.credit_card 
                                        : Icons.account_balance_wallet,
                                    color: Colors.white,
                                  ),
                                ),
                                title: Text(card.name),
                                subtitle: Text('${card.bankName} • ${card.type.name}'),
                                trailing: Text(
                                  '\$${card.balance.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                onTap: () => context.push('/edit-card', extra: card),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return const Center(child: Text('Estado no reconocido'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-card'),
        backgroundColor: Theme.of(context).primaryColor,
        heroTag: 'cards_fab',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}