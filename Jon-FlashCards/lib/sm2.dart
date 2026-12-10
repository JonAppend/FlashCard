import 'models.dart';

/// Algoritmo SM-2 simplificado.
///
/// Recebe o cartão e a nota ([quality]: 1 = Errei, 3 = Bom, 5 = Fácil)
/// e devolve um NOVO cartão com intervalo, repetições, facilidade e
/// próxima revisão atualizados.
Cartao calcularProximaRevisao(Cartao cartao, int quality) {
  int intervalo;
  int repeticoes;

  if (quality < 3) {
    // Passo 1: errou -> zera a sequência de acertos e revisa amanhã.
    repeticoes = 0;
    intervalo = 1;
  } else {
    // Passo 2: acertou -> define o novo intervalo (em dias).
    if (cartao.repeticoes == 0) {
      intervalo = 1; // 1º acerto: amanhã
    } else if (cartao.repeticoes == 1) {
      intervalo = 6; // 2º acerto: 6 dias
    } else {
      // Demais acertos: o intervalo cresce multiplicado pela facilidade.
      intervalo = (cartao.intervalo * cartao.facilidade).round();
    }
    repeticoes = cartao.repeticoes + 1;
  }

  // Passo 3: ajusta a facilidade (nota alta aumenta, nota baixa diminui).
  final d = 5 - quality;
  double facilidade = cartao.facilidade + (0.1 - d * (0.08 + d * 0.02));
  if (facilidade < 1.3) facilidade = 1.3; // mínimo permitido

  // Passo 4: próxima revisão = hoje + intervalo (em dias).
  final h = hoje();
  final proxima = DateTime(h.year, h.month, h.day + intervalo);

  return cartao.copyWith(
    intervalo: intervalo,
    repeticoes: repeticoes,
    facilidade: facilidade,
    proximaRevisao: proxima,
  );
}
