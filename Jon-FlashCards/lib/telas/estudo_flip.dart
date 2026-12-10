import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../sm2.dart';

/// Abre a sessão de estudo com cartão que gira.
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
          EstudoFlipScreen(baralho: baralho, aoSalvar: aoSalvar, todos: todos),
    ),
  );
}

/// Sessão de estudo com cartão que gira ao tocar: pergunta <-> resposta.
class EstudoFlipScreen extends StatefulWidget {
  final Baralho baralho;
  final Future<void> Function() aoSalvar;

  /// Se true, estuda todos os cartões; se false, só os devidos hoje.
  final bool todos;

  const EstudoFlipScreen({
    super.key,
    required this.baralho,
    required this.aoSalvar,
    this.todos = false,
  });

  @override
  State<EstudoFlipScreen> createState() => _EstudoFlipScreenState();
}

class _EstudoFlipScreenState extends State<EstudoFlipScreen>
    with SingleTickerProviderStateMixin {
  late final List<String> _fila; // ids dos cartões da sessão
  int _indice = 0; // posição atual na fila
  bool _revelado = false; // já virou pelo menos uma vez?

  // 0 = mostra a pergunta, 1 = mostra a resposta
  late final AnimationController _virar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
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

  /// Gira o cartão: mostra a resposta, ou volta para a pergunta.
  void _girarCartao() {
    setState(() => _revelado = true);
    if (_virar.value >= 0.5) {
      _virar.reverse(); // estava na resposta: volta para a pergunta
    } else {
      _virar.forward(); // estava na pergunta: mostra a resposta
    }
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
                ? _mensagemFinal()
                : _corpo(total),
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
                builder: (_) => EstudoFlipScreen(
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
  Widget _mensagemFinal() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            'Sessão concluída!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
        ],
      ),
    );
  }

  /// Conteúdo da sessão: cartão que gira + botões.
  Widget _corpo(int total) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text('Cartão ${_indice + 1} de $total'),
          const SizedBox(height: 12),
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: _girarCartao,
                child: _cartaoGirando(_atual),
              ),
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
                onPressed: _girarCartao,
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

  /// Cartão que gira horizontalmente (eixo Y) ao tocar.
  Widget _cartaoGirando(Cartao cartao) {
    return AnimatedBuilder(
      animation: _virar,
      builder: (context, _) {
        final valor = _virar.value;
        final angulo = valor * math.pi;
        final mostraResposta = valor >= 0.5;

        Widget lado = _ladoDoCartao(
          mostraResposta ? 'RESPOSTA' : 'PERGUNTA',
          mostraResposta ? cartao.verso : cartao.frente,
          resposta: mostraResposta,
        );

        // Após passar de 90°, o lado da resposta fica espelhado.
        // Girar mais 180° nele o deixa legível.
        if (mostraResposta) {
          lado = Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(math.pi),
            child: lado,
          );
        }

        // Perspectiva (setEntry 3,2) dá profundidade ao giro
        final giro = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(angulo);

        return Transform(
          alignment: Alignment.center,
          transform: giro,
          child: lado,
        );
      },
    );
  }

  /// Um lado do cartão. Textos curtos ficam centralizados; textos longos
  /// começam do topo e rolam dentro do cartão.
  Widget _ladoDoCartao(String rotulo, String texto, {required bool resposta}) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      elevation: 3,
      color: resposta ? cores.primaryContainer : cores.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              rotulo,
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
                color: cores.primary,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      // Ocupa pelo menos a altura do cartão, para centralizar
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Column(
                        // Texto curto: centralizado verticalmente.
                        // Texto longo: passa da altura e começa do topo.
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            texto,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                  );
                },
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
