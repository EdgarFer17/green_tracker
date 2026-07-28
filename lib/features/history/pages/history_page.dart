import 'package:flutter/material.dart';

import '../../../controllers/history_controller.dart';
import '../../../models/history_filter.dart';
import '../../../widgets/gt_bet_card.dart';
import '../../../widgets/gt_filter_chip.dart';
import '../../../widgets/gt_search_bar.dart';
import '../../../widgets/gt_section_title.dart';
import '../../../widgets/history_resume_card.dart';
import '../../../models/history_sort.dart';

String _sortLabel(HistorySort sort) {
  switch (sort) {
    case HistorySort.newest:
      return 'Mais recentes';

    case HistorySort.oldest:
      return 'Mais antigas';

    case HistorySort.highestOdd:
      return 'Maior odd';

    case HistorySort.lowestOdd:
      return 'Menor odd';

    case HistorySort.highestProfit:
      return 'Maior lucro';
  }
}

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
           Row(
  children: [
    const Expanded(
      child: GTSectionTitle(
        title: 'Histórico de Apostas',
      ),
    ),
    PopupMenuButton<HistorySort>(
      tooltip: 'Ordenar apostas',
      initialValue: _controller.sort,
      onSelected: _controller.setSort,
      itemBuilder: (context) {
        return HistorySort.values.map((sort) {
          return PopupMenuItem<HistorySort>(
            value: sort,
            child: Row(
              children: [
                if (_controller.sort == sort)
                  const Icon(
                    Icons.check,
                    size: 18,
                  )
                else
                  const SizedBox(width: 18),
                const SizedBox(width: 8),
                Text(_sortLabel(sort)),
              ],
            ),
          );
        }).toList();
      },
      icon: const Icon(
        Icons.sort_rounded,
      ),
    ),
  ],
),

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