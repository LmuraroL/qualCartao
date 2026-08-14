// Model que representa um Cartão de Crédito
// Em Java seria uma classe POJO com getters/setters
// Em Dart usamos classes simples com propriedades

class Cartao {
  final String id;
  final String nome;
  final int diaFechamento; // Dia do mês (1-31)
  final int diaVencimento; // Dia do mês (1-31)

  Cartao({
    required this.id,
    required this.nome,
    required this.diaFechamento,
    required this.diaVencimento,
  });

  factory Cartao.fromMap(Map<String, dynamic> map) {
    return Cartao(
      id: (map['id'] ?? '').toString(),
      nome: (map['nome'] ?? '').toString(),
      diaFechamento: (map['diaFechamento'] as num).toInt(),
      diaVencimento: (map['diaVencimento'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'diaFechamento': diaFechamento,
      'diaVencimento': diaVencimento,
    };
  }

  // Método para criar uma cópia do cartão (útil para edições)
  Cartao copyWith({
    String? id,
    String? nome,
    int? diaFechamento,
    int? diaVencimento,
  }) {
    return Cartao(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      diaFechamento: diaFechamento ?? this.diaFechamento,
      diaVencimento: diaVencimento ?? this.diaVencimento,
    );
  }

  // Representação em string para debug
  @override
  String toString() {
    return 'Cartao(nome: $nome, fechamento: $diaFechamento, vencimento: $diaVencimento)';
  }
}
