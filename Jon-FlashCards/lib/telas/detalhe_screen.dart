import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../dialogos.dart';
import '../models.dart';
import 'estudo_flip.dart';

/// Tela 2: gerenciar os cartões de um baralho.
class DetalheScreen extends StatefulWidget {
  final Baralho baralho;

  /// Função da Home que salva todos os dados.
  final Future<void> Function() aoSalvar;

  const DetalheScreen({
    super.key,
    required this.baralho,
    required this.aoSalvar,
  });

  @override
  State<DetalheScreen> createState() => _DetalheScreenState();
}

class _DetalheScreenState extends State<DetalheScreen> {
  final _uuid = const Uuid();

  List<Cartao> get _cartoes => widget.baralho.cartoes;

  /// Cria um cartão novo.
  Future<void> _novoCartao() async {
    final textos = await pedirCartao(context, titulo: 'Novo cartão');
    if (textos == null || !mounted) return;
    setState(() {
      _cartoes.add(Cartao.novo(
        id: _uuid.v4(),
        frente: textos[0],
        verso: textos[1],
      ));
    });
    await widget.aoSalvar();
  }

  /// Edita frente/verso, mantendo os dados de repetição do cartão.
  Future<void> _editar(Cartao cartao) async {
    final textos = await pedirCartao(
      context,
      titulo: 'Editar cartão',
      frente: cartao.frente,
      verso: cartao.verso,
    );
    if (textos == null || !mounted) return;
    final i = _cartoes.indexWhere((c) => c.id == cartao.id);
    setState(() {
      _cartoes[i] = cartao.copyWith(frente: textos[0], verso: textos[1]);
    });
    await widget.aoSalvar();
  }

  /// Exclui um cartão (com confirmação).
  Future<void> _excluir(Cartao cartao) async {
    final ok = await confirmarExclusao(context, 'Excluir este cartão?');
    if (!ok || !mounted) return;
    setState(() => _cartoes.removeWhere((c) => c.id == cartao.id));
    await widget.aoSalvar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // O botão voltar aparece automaticamente na AppBar
      appBar: AppBar(title: Text(widget.baralho.nome)),
      floatingActionButton: FloatingActionButton(
        onPressed: _novoCartao,
        tooltip: 'Novo cartão',
        child: const Icon(Icons.add),
      ),
      body: _cartoes.isEmpty
          ? Center(
              child: Text(
                'Nenhum cartão. Toque em + para adicionar.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: _cartoes.length,
              itemBuilder: (_, i) => _itemCartao(_cartoes[i]),
            ),
      // Botão grande fixo na parte de baixo
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () =>
                abrirEstudo(context, widget.baralho, widget.aoSalvar).then((_) {
              if (mounted) setState(() {});
            }),
            child: const Text('Iniciar Estudo'),
          ),
        ),
      ),
    );
  }

  /// Item da lista: frente e verso truncados + menu Editar/Excluir.
  Widget _itemCartao(Cartao c) {
    return Card(
      child: ListTile(
        title: Text(c.frente, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(c.verso, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: PopupMenuButton<String>(
          onSelected: (acao) {
            if (acao == 'editar') _editar(c);
            if (acao == 'excluir') _excluir(c);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'editar', child: Text('Editar')),
            PopupMenuItem(value: 'excluir', child: Text('Excluir')),
          ],
        ),
      ),
    );
  }
}
