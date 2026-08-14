// Model que representa o resultado da recomendação
// Contém todas as informações que serão exibidas na tela

import 'cartao.dart';

class Recomendacao {
  final Cartao cartao;
  final DateTime dataCompra;
  final DateTime dataPagamento;
  final int diasAtePagamento;
  final String explicacao;

  // Informativo extra sobre o salário do usuário em relação ao vencimento
  // da fatura do cartão (dataPagamento).
  final DateTime? dataProximoSalario;
  // Valor assinado: positivo = salário após o vencimento, negativo = antes.
  final int? diasSalarioAposOuAntesDoVencimento;

  Recomendacao({
    required this.cartao,
    required this.dataCompra,
    required this.dataPagamento,
    required this.diasAtePagamento,
    required this.explicacao,
    this.dataProximoSalario,
    this.diasSalarioAposOuAntesDoVencimento,
  });

  @override
  String toString() {
    return 'Recomendacao(cartao: ${cartao.nome}, dias: $diasAtePagamento)';
  }
}
