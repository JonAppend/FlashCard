/// Retorna a data de hoje SEM horas (apenas ano, mês e dia).
/// Usamos isso para comparar datas sem se preocupar com o horário.
DateTime hoje() {
  final agora = DateTime.now();
  return DateTime(agora.year, agora.month, agora.day);
}

/// Um cartão de estudo (frente/verso) com os dados da repetição espaçada.
class Cartao {
  final String id;
  final String frente;
  final String verso;
  final double facilidade; // começa 2.5
  final int intervalo; // dias, começa 0
  final int repeticoes; // acertos seguidos, começa 0
  final DateTime proximaRevisao; // começa hoje

  const Cartao({
    required this.id,
    required this.frente,
    required this.verso,
    required this.facilidade,
    required this.intervalo,
    required this.repeticoes,
    required this.proximaRevisao,
  });

  /// Cria um cartão novo com os valores iniciais do algoritmo.
  factory Cartao.novo({
    required String id,
    required String frente,
    required String verso,
  }) {
    return Cartao(
      id: id,
      frente: frente,
      verso: verso,
      facilidade: 2.5,
      intervalo: 0,
      repeticoes: 0,
      proximaRevisao: hoje(),
    );
  }

  /// Um cartão está "devido" se a próxima revisão é hoje ou já passou.
  bool get devido => !proximaRevisao.isAfter(hoje());

  /// Devolve uma cópia do cartão trocando só os campos informados.
  Cartao copyWith({
    String? frente,
    String? verso,
    double? facilidade,
    int? intervalo,
    int? repeticoes,
    DateTime? proximaRevisao,
  }) {
    return Cartao(
      id: id,
      frente: frente ?? this.frente,
      verso: verso ?? this.verso,
      facilidade: facilidade ?? this.facilidade,
      intervalo: intervalo ?? this.intervalo,
      repeticoes: repeticoes ?? this.repeticoes,
      proximaRevisao: proximaRevisao ?? this.proximaRevisao,
    );
  }

  /// Converte para Map (para virar JSON).
  Map<String, dynamic> toJson() => {
        'id': id,
        'frente': frente,
        'verso': verso,
        'facilidade': facilidade,
        'intervalo': intervalo,
        'repeticoes': repeticoes,
        'proximaRevisao': proximaRevisao.toIso8601String(),
      };

  /// Cria um cartão a partir de um Map (lido do JSON).
  factory Cartao.fromJson(Map<String, dynamic> json) => Cartao(
        id: json['id'] as String,
        frente: json['frente'] as String,
        verso: json['verso'] as String,
        facilidade: (json['facilidade'] as num).toDouble(),
        intervalo: json['intervalo'] as int,
        repeticoes: json['repeticoes'] as int,
        proximaRevisao: DateTime.parse(json['proximaRevisao'] as String),
      );
}

/// Um baralho: um nome e uma lista de cartões.
class Baralho {
  final String id;
  final String nome;

  /// Lista mutável: adicionamos/removemos/trocamos cartões diretamente nela.
  final List<Cartao> cartoes;

  Baralho({required this.id, required this.nome, required this.cartoes});

  /// Quantidade de cartões devidos hoje.
  int get totalDevidos => cartoes.where((c) => c.devido).length;

  /// Cópia do baralho com outro nome (mantém a mesma lista de cartões).
  Baralho copyWith({String? nome}) =>
      Baralho(id: id, nome: nome ?? this.nome, cartoes: cartoes);

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'cartoes': cartoes.map((c) => c.toJson()).toList(),
      };

  factory Baralho.fromJson(Map<String, dynamic> json) => Baralho(
        id: json['id'] as String,
        nome: json['nome'] as String,
        cartoes: (json['cartoes'] as List)
            .map((c) => Cartao.fromJson(c as Map<String, dynamic>))
            .toList(),
      );
}
