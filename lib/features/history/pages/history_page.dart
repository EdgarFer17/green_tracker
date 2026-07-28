import 'package:flutter/material.dart';

import '../../../controllers/history_controller.dart';
import '../../../models/history_filter.dart';
import '../../../widgets/gt_bet_card.dart';
import '../../../widgets/gt_filter_chip.dart';
import '../../../widgets/gt_search_bar.dart';
import '../../../widgets/gt_section_title.dart';
import '../../../widgets/history_resume_card.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchController =
      TextEditingController();

  late final HistoryController _controller;

  @override
  void initState() {
    super.initState();

    _controller = HistoryController();
    _controller.addListener(_refresh);
    _controller.load();
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    _searchController.dispose();

    super.dispose();
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          GTFilterChip(
            label: 'Todos',
            selected:
                _controller.filter == HistoryFilter.all,
            onTap: () {
              _controller.setFilter(
                HistoryFilter.all,
              );
            },
          ),
          GTFilterChip(
            label: 'Green',
            selected:
                _controller.filter == HistoryFilter.green,
            onTap: () {
              _controller.setFilter(
                HistoryFilter.green,
              );
            },
          ),
          GTFilterChip(
            label: 'Red',
            selected:
                _controller.filter == HistoryFilter.red,
            onTap: () {
              _controller.setFilter(
                HistoryFilter.red,
              );
            },
          ),
          GTFilterChip(
            label: 'Pendente',
            selected:
                _controller.filter == HistoryFilter.pending,
            onTap: () {
              _controller.setFilter(
                HistoryFilter.pending,
              );
            },
          ),
          GTFilterChip(
            label: 'Cashout',
            selected:
                _controller.filter == HistoryFilter.cashout,
            onTap: () {
              _controller.setFilter(
                HistoryFilter.cashout,
              );
            },
          ),
          GTFilterChip(
            label: 'Cancelada',
            selected:
                _controller.filter == HistoryFilter.cancelled,
            onTap: () {
              _controller.setFilter(
                HistoryFilter.cancelled,
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Histórico',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const GTSectionTitle(
              title: 'Histórico de Apostas',
            ),
            const SizedBox(height: 14),

            HistoryResumeCard(
              total: _controller.totalBets,
              greens: _controller.greens,
              profit: _controller.totalProfit,
            ),
            const SizedBox(height: 18),

            GTSearchBar(
              controller: _searchController,
              hint: 'Pesquisar apostas...',
              onChanged: _controller.search,
            ),
            const SizedBox(height: 14),

            _buildFilters(),
            const SizedBox(height: 18),

            Expanded(
              child: _controller.bets.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhuma aposta encontrada.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: _controller.bets.length,
                      itemBuilder: (context, index) {
                        final bet =
                            _controller.bets[index];

                        return GTBetCard(
                          bet: bet,
                          onStatusChanged: (
                            status,
                            cashoutValue,
                          ) {},
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}