// Model que representa as configurações do usuário
// Por enquanto só temos o dia de recebimento

class Usuario {
  int diaRecebimento; // Dia do mês que recebe o salário (1-31)

  Usuario({
    this.diaRecebimento = 1, // Valor padrão
  });

  factory Usuario.fromMap(Map<String, dynamic> map) {
    final dia = map['diaRecebimento'];
    return Usuario(
      diaRecebimento: dia is num ? dia.toInt() : int.tryParse('$dia') ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {'diaRecebimento': diaRecebimento};
  }

  // Método para criar uma cópia
  Usuario copyWith({int? diaRecebimento}) {
    return Usuario(diaRecebimento: diaRecebimento ?? this.diaRecebimento);
  }
}
