// Service que contém a lógica de negócio para calcular o melhor cartão
// Equivalente a uma classe Service no Spring Boot

import '../models/cartao.dart';
import '../models/recomendacao.dart';

class CalculadoraService {
  /// Calcula as recomendações para todos os cartões, ordenadas por
  /// maior quantidade de dias até o pagamento (ranking).
  List<Recomendacao> calcularRecomendacoes(
    List<Cartao> cartoes,
    DateTime dataAtual, {
    int? diaRecebimento,
  }) {
    if (cartoes.isEmpty) return [];

    final recomendacoes = cartoes
        .map((c) => _calcularRecomendacaoParaCartao(c, dataAtual))
        .toList();

    if (diaRecebimento != null && diaRecebimento >= 1 && diaRecebimento <= 31) {
      for (var i = 0; i < recomendacoes.length; i++) {
        recomendacoes[i] =
            _enriquecerComRecebimento(recomendacoes[i], diaRecebimento, dataAtual);
      }
    }

    recomendacoes.sort((a, b) => b.diasAtePagamento.compareTo(a.diasAtePagamento));
    return recomendacoes;
  }

  /// Calcula qual é o melhor cartão para usar hoje
  /// Retorna a recomendação com o cartão que dá mais dias até o pagamento
  Recomendacao? calcularMelhorCartao(
    List<Cartao> cartoes,
    DateTime dataAtual, {
    int? diaRecebimento,
  }) {
    final ranking = calcularRecomendacoes(
      cartoes,
      dataAtual,
      diaRecebimento: diaRecebimento,
    );
    if (ranking.isEmpty) return null;
    return ranking.first;
  }

  Recomendacao _enriquecerComRecebimento(
    Recomendacao recomendacao,
    int diaRecebimento,
    DateTime dataAtual,
  ) {
    final hoje = DateTime(dataAtual.year, dataAtual.month, dataAtual.day);
    final proximoRecebimento = _proximaDataRecebimento(diaRecebimento, hoje);

    final pagamento = DateTime(
      recomendacao.dataPagamento.year,
      recomendacao.dataPagamento.month,
      recomendacao.dataPagamento.day,
    );

    final diasSalarioAposOuAntesDoVencimento =
        proximoRecebimento.difference(pagamento).inDays;

    final pagoDepoisDoSalario =
        !pagamento.isBefore(proximoRecebimento); // pagamento >= recebimento

    final salarioRelativo = _formatarSalarioRelativo(
      proximoRecebimento,
      diasSalarioAposOuAntesDoVencimento,
    );

    final extra =
        'Próximo salário: ${_formatarDataCurta(proximoRecebimento)}. '
        '$salarioRelativo. '
        '${pagoDepoisDoSalario ? 'Tende a cair após o salário.' : 'Pode cair antes do salário.'}';

    return Recomendacao(
      cartao: recomendacao.cartao,
      dataCompra: recomendacao.dataCompra,
      dataPagamento: recomendacao.dataPagamento,
      diasAtePagamento: recomendacao.diasAtePagamento,
      explicacao: '${recomendacao.explicacao} $extra',
      dataProximoSalario: proximoRecebimento,
      diasSalarioAposOuAntesDoVencimento: diasSalarioAposOuAntesDoVencimento,
    );
  }

  String _formatarSalarioRelativo(DateTime dataSalario, int diasAssinado) {
    if (diasAssinado == 0) {
      return 'Seu salário cai no mesmo dia do vencimento da fatura.';
    }

    final absDias = diasAssinado.abs();
    if (diasAssinado > 0) {
      return 'Seu salário cai $absDias dias após o vencimento da fatura.';
    }

    return 'Seu salário cai $absDias dias antes do vencimento da fatura.';
  }

  DateTime _proximaDataRecebimento(int diaRecebimento, DateTime hoje) {
    var recebimento = DateTime(hoje.year, hoje.month, diaRecebimento);
    if (hoje.isAfter(recebimento) || hoje.isAtSameMomentAs(recebimento)) {
      recebimento = DateTime(hoje.year, hoje.month + 1, diaRecebimento);
    }
    return recebimento;
  }

  /// Calcula a recomendação para um cartão específico
  Recomendacao _calcularRecomendacaoParaCartao(
    Cartao cartao,
    DateTime dataAtual,
  ) {
    final hoje = DateTime(dataAtual.year, dataAtual.month, dataAtual.day);

    // Determina em qual fatura a compra cairá
    final dataFechamento = _proximaDataFechamento(cartao.diaFechamento, hoje);
    final dataPagamento = _calcularDataVencimento(
      cartao.diaVencimento,
      dataFechamento,
    );

    // Calcula os dias até o pagamento
    final diasAtePagamento = dataPagamento.difference(hoje).inDays;

    // Cria a explicação
    final explicacao = _gerarExplicacao(
      cartao,
      hoje,
      dataFechamento,
      dataPagamento,
    );

    return Recomendacao(
      cartao: cartao,
      dataCompra: hoje,
      dataPagamento: dataPagamento,
      diasAtePagamento: diasAtePagamento,
      explicacao: explicacao,
    );
  }

  /// Calcula a próxima data de fechamento baseada no dia de fechamento do cartão
  /// Se hoje for antes do fechamento, retorna o fechamento deste mês
  /// Se hoje for depois do fechamento, retorna o fechamento do próximo mês
  DateTime _proximaDataFechamento(int diaFechamento, DateTime hoje) {
    // Tenta criar a data de fechamento do mês atual
    var fechamento = DateTime(hoje.year, hoje.month, diaFechamento);

    // Se já passou do fechamento, vai para o próximo mês
    if (hoje.isAfter(fechamento) || hoje.isAtSameMomentAs(fechamento)) {
      fechamento = DateTime(hoje.year, hoje.month + 1, diaFechamento);
    }

    return fechamento;
  }

  /// Calcula a data de vencimento baseada no dia de vencimento e na data de fechamento
  /// O vencimento geralmente é alguns dias depois do fechamento
  DateTime _calcularDataVencimento(int diaVencimento, DateTime dataFechamento) {
    // Se o vencimento é depois do fechamento, é no mesmo mês
    if (diaVencimento > dataFechamento.day) {
      return DateTime(dataFechamento.year, dataFechamento.month, diaVencimento);
    }

    // Se o vencimento é antes do fechamento, é no mês seguinte
    return DateTime(
      dataFechamento.year,
      dataFechamento.month + 1,
      diaVencimento,
    );
  }

  /// Gera uma explicação amigável para o usuário
  String _gerarExplicacao(
    Cartao cartao,
    DateTime hoje,
    DateTime dataFechamento,
    DateTime dataPagamento,
  ) {
    final diaHoje = hoje.day;
    final diaFechamento = cartao.diaFechamento;

    String textoFatura;
    if (diaHoje <= diaFechamento) {
      textoFatura =
          'Esta compra cai na fatura atual (fechamento dia $diaFechamento)';
    } else {
      textoFatura =
          'Esta compra cai na próxima fatura (fechamento já passou dia $diaFechamento)';
    }

    return '$textoFatura. Vencimento em ${_formatarData(dataPagamento)}.';
  }

  /// Formata a data para exibição (DD/MM/AAAA)
  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }

  String _formatarDataCurta(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}';
  }
}
