import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../sm2.dart';

/// Abre a tela de estudo. Se o baralho não tiver cartões, avisa com um SnackBar.
Future<void> abrirEstudo(
  BuildContext context,
  Baralho baralho,
  Future<void> Function() aoSalvar, {
  bool todos = false,
}) async {
  if (baralho.cartoes.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Adicione cartões antes de estudar.')),
    );
    return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          EstudoScreen(baralho: baralho, aoSalvar: aoSalvar, todos: todos),
    ),
  );
}

/// Tela 3: sessão de estudo com os cartões devidos hoje.
class EstudoScreen extends StatefulWidget {
  final Baralho baralho;
  final Future<void> Function() aoSalvar;

  /// Se true, estuda todos os cartões; se false, só os devidos hoje.
  final bool todos;

  const EstudoScreen({
    super.key,
    required this.baralho,
    required this.aoSalvar,
    this.todos = false,
  });

  @override
  State<EstudoScreen> createState() => _EstudoScreenState();
}

class _EstudoScreenState extends State<EstudoScreen>
    with SingleTickerProviderStateMixin {
  late final List<String> _fila; // ids dos cartões da sessão
  int _indice = 0; // posição atual na fila
  bool _revelado = false; // o verso já foi mostrado?

  // Controla a animação de virar: 0 = frente, 1 = verso
  late final AnimationController _virar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void initState() {
    super.initState();
    _fila = widget.baralho.cartoes
        .where((c) => widget.todos || c.devido)
        .map((c) => c.id)
        .toList();
  }

  @override
  void dispose() {
    _virar.dispose();
    super.dispose();
  }

  /// Cartão que está sendo estudado agora.
  Cartao get _atual =>
      widget.baralho.cartoes.firstWhere((c) => c.id == _fila[_indice]);

  /// Mostra o verso com a animação de giro.
  void _revelar() {
    setState(() => _revelado = true);
    _virar.forward();
  }

  /// Aplica o SM-2 ao cartão atual e avança para o próximo.
  Future<void> _avaliar(int quality) async {
    final lista = widget.baralho.cartoes;
    final i = lista.indexWhere((c) => c.id == _fila[_indice]);
    lista[i] = calcularProximaRevisao(lista[i], quality);
    _virar.reset(); // próximo cartão começa de frente
    setState(() {
      _indice++;
      _revelado = false;
    });
    await widget.aoSalvar();
  }

  @override
  Widget build(BuildContext context) {
    final total = _fila.length;
    final terminou = _indice >= total;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.baralho.nome),
        // Barra de progresso colada no rodapé da AppBar
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : _indice / total,
          ),
        ),
      ),
      body: SafeArea(
        child: total == 0
            ? _semDevidos()
            : terminou
                ? _mensagemFinal('Sessão concluída!', '🎉')
                : _corpoEstudo(total),
      ),
    );
  }

  /// Tela exibida quando não há cartões devidos hoje.
  /// Oferece estudar todos os cartões mesmo assim.
  Widget _semDevidos() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📭', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'Nada para estudar hoje.',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => EstudoScreen(
                  baralho: widget.baralho,
                  aoSalvar: widget.aoSalvar,
                  todos: true,
                ),
              ),
            ),
            child: const Text('Estudar todos os cartões agora'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  /// Tela de fim (sessão concluída).
  Widget _mensagemFinal(String texto, String emoji) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(texto, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  /// Conteúdo da sessão: cartão que vira + botões.
  Widget _corpoEstudo(int total) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text('Cartão ${_indice + 1} de $total'),
          const SizedBox(height: 12),
          // O cartão ocupa todo o espaço disponível, por isso cabem textos longos
          Expanded(
            child: GestureDetector(
              // Tocar no cartão também revela a resposta
              onTap: _revelado ? null : _revelar,
              child: _cartaoVirando(_atual),
            ),
          ),
          const SizedBox(height: 16),
          if (!_revelado)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _revelar,
                child: const Text('Mostrar Resposta'),
              ),
            )
          else
            Row(
              children: [
                _botaoNota('😞 Errei', 1, Colors.red.shade700),
                const SizedBox(width: 8),
                _botaoNota('🙂 Bom', 3, Colors.blue.shade700),
                const SizedBox(width: 8),
                _botaoNota('😄 Fácil', 5, Colors.green.shade700),
              ],
            ),
        ],
      ),
    );
  }

  /// Cartão com animação de giro 3D: mostra a frente e, ao revelar,
  /// gira e mostra o verso.
  Widget _cartaoVirando(Cartao cartao) {
    return AnimatedBuilder(
      animation: _virar,
      builder: (context, _) {
        final angulo = _virar.value * math.pi;
        final mostraVerso = _virar.value >= 0.5;

        Widget conteudo = _ladoDoCartao(
          mostraVerso ? cartao.verso : cartao.frente,
          verso: mostraVerso,
        );

        // Depois de passar da metade, o verso fica espelhado.
        // Um segundo giro de 180° o deixa legível.
        if (mostraVerso) {
          conteudo = Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(math.pi),
            child: conteudo,
          );
        }

        // Perspectiva (0.001) dá o efeito de profundidade no giro
        final transformacao = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(angulo);

        return Transform(
          alignment: Alignment.center,
          transform: transformacao,
          child: conteudo,
        );
      },
    );
  }

  /// Um lado do cartão (frente ou verso), com rolagem para textos longos.
  Widget _ladoDoCartao(String texto, {required bool verso}) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      elevation: 3,
      color: verso ? cores.primaryContainer : cores.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              verso ? 'RESPOSTA' : 'PERGUNTA',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
                color: cores.primary,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: Text(
                    texto,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botão de avaliação (Errei / Bom / Fácil).
  Widget _botaoNota(String texto, int quality, Color cor) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: cor,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: () => _avaliar(quality),
        child: Text(texto),
      ),
    );
  }
}
