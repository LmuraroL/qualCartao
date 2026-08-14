import 'package:flutter/material.dart';

import '../models/recomendacao.dart';

/// Tela dedicada ao resultado do CHECK: ranking de todos os cartões.
class RankingPage extends StatelessWidget {
  const RankingPage({
    super.key,
    required this.recomendacoes,
  });

  final List<Recomendacao> recomendacoes;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final melhor = recomendacoes.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ranking'),
        backgroundColor: colorScheme.primaryContainer,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Voltar',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colorScheme.primaryContainer,
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Melhor opção hoje',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const Divider(),
                  Text(
                    melhor.cartao.nome,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.calendar_month,
                        label: 'Pagamento',
                        value:
                            '${melhor.dataPagamento.day.toString().padLeft(2, '0')}/${melhor.dataPagamento.month.toString().padLeft(2, '0')}',
                        highlight: false,
                      ),
                      const SizedBox(width: 16),
                      _InfoChip(
                        icon: Icons.timer,
                        label: 'Dias até pagar',
                        value: '${melhor.diasAtePagamento} dias',
                        highlight: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      melhor.explicacao,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Ranking completo',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recomendacoes.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return _RankingLinha(
                  index: index,
                  recomendacao: recomendacoes[index],
                  colorScheme: colorScheme,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.home_outlined),
            label: const Text('Voltar para início'),
          ),
        ],
      ),
    );
  }
}

class _RankingLinha extends StatelessWidget {
  const _RankingLinha({
    required this.index,
    required this.recomendacao,
    required this.colorScheme,
  });

  final int index;
  final Recomendacao recomendacao;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final isMelhor = index == 0;
    final pagamentoCurto =
        '${recomendacao.dataPagamento.day.toString().padLeft(2, '0')}/${recomendacao.dataPagamento.month.toString().padLeft(2, '0')}';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isMelhor ? colorScheme.primary : colorScheme.surfaceContainerHighest,
        foregroundColor: isMelhor ? colorScheme.onPrimary : colorScheme.onSurface,
        child: Text('${index + 1}'),
      ),
      title: Text(
        recomendacao.cartao.nome,
        style: isMelhor
            ? Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                )
            : null,
      ),
      subtitle: Text('Pagamento: $pagamentoCurto'),
      trailing: Text(
        '${recomendacao.diasAtePagamento} dias',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isMelhor ? colorScheme.primary : null,
            ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.highlight,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: highlight
              ? colorScheme.primary.withOpacity(0.2)
              : Colors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
