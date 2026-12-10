import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../armazenamento.dart';
import '../dialogos.dart';
import '../horario_lembrete.dart';
import '../models.dart';
import '../notificacoes.dart';
import 'detalhe_screen.dart';
import 'estudo_flip.dart';

/// Tela 1: lista de baralhos.
/// Esta tela é a "dona" dos dados: carrega e salva a lista de baralhos.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _uuid = const Uuid();
  List<Baralho> _baralhos = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Lê os baralhos salvos ao abrir o app.
  Future<void> _carregar() async {
    final lista = await Armazenamento.carregar();
    if (!mounted) return;
    setState(() {
      _baralhos = lista;
      _carregando = false;
    });
    await _salvar();
  }

  /// Salva os dados e reagenda o lembrete com a contagem atualizada.
  /// Também é passada para as outras telas.
  Future<void> _salvar() async {
    await Armazenamento.salvar(_baralhos);
    await Notificacoes.reagendar(_baralhos);
  }

  /// Cria um baralho novo.
  Future<void> _novoBaralho() async {
    final nome = await pedirNome(context, titulo: 'Novo baralho');
    if (nome == null || !mounted) return;
    setState(() {
      _baralhos.add(Baralho(id: _uuid.v4(), nome: nome, cartoes: <Cartao>[]));
    });
    await _salvar();
  }

  /// Renomeia um baralho.
  Future<void> _renomear(Baralho baralho) async {
    final nome = await pedirNome(
      context,
      titulo: 'Renomear baralho',
      inicial: baralho.nome,
    );
    if (nome == null || !mounted) return;
    final i = _baralhos.indexWhere((b) => b.id == baralho.id);
    setState(() => _baralhos[i] = baralho.copyWith(nome: nome));
    await _salvar();
  }

  /// Exclui um baralho (com confirmação).
  Future<void> _excluir(Baralho baralho) async {
    final ok = await confirmarExclusao(
      context,
      'Excluir "${baralho.nome}" e todos os seus cartões?',
    );
    if (!ok || !mounted) return;
    setState(() => _baralhos.removeWhere((b) => b.id == baralho.id));
    await _salvar();
  }

  /// Abre o detalhe do baralho e, ao voltar, atualiza os contadores.
  Future<void> _abrirDetalhe(Baralho baralho) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalheScreen(baralho: baralho, aoSalvar: _salvar),
      ),
    );
    if (mounted) setState(() {});
  }

  /// Abre a sessão de estudo e, ao voltar, atualiza os contadores.
  /// Com [todos] = true, estuda todos os cartões, mesmo os que não estão devidos.
  Future<void> _estudar(Baralho baralho, {bool todos = false}) async {
    await abrirEstudo(context, baralho, _salvar, todos: todos);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FlashCards'),
        actions: [
          IconButton(
            icon: const Icon(Icons.alarm),
            tooltip: 'Horário do lembrete',
            onPressed: _escolherHorario,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _novoBaralho,
        tooltip: 'Novo baralho',
        child: const Icon(Icons.add),
      ),
      // Rodapé fixo com o crédito
      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'Feito por Jameson Madureira',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
        ),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _baralhos.isEmpty
              ? _estadoVazio()
              : ListView.builder(
                  // Espaço embaixo para o botão "+" não cobrir o último item
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                  itemCount: _baralhos.length,
                  itemBuilder: (_, i) => _cardBaralho(_baralhos[i]),
                ),
    );
  }

  /// Deixa o usuário escolher o horário do lembrete diário.
  Future<void> _escolherHorario() async {
    final atual = await lerHorarioLembrete();
    if (!mounted) return;
    final escolhido = await showTimePicker(
      context: context,
      initialTime: atual,
      helpText: 'Horário do lembrete de revisão',
      cancelText: 'Cancelar',
      confirmText: 'Salvar',
    );
    if (escolhido == null || !mounted) return;
    await salvarHorarioLembrete(escolhido);
    await Notificacoes.reagendar(_baralhos);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Lembrete marcado para ${escolhido.format(context)}'),
      ),
    );
  }

  /// Mensagem exibida quando não há baralhos.
  Widget _estadoVazio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.style, size: 96, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'Nenhum baralho. Crie o primeiro!',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  /// Card de um baralho na lista.
  Widget _cardBaralho(Baralho b) {
    final total = b.cartoes.length;
    final rotulo = total == 1 ? 'cartão' : 'cartões';
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        title: Text(
          b.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$total $rotulo • ${b.totalDevidos} para revisar hoje'),
        onTap: () => _abrirDetalhe(b),
        trailing: PopupMenuButton<String>(
          onSelected: (acao) {
            if (acao == 'estudar') _estudar(b);
            if (acao == 'estudar_tudo') _estudar(b, todos: true);
            if (acao == 'renomear') _renomear(b);
            if (acao == 'excluir') _excluir(b);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'estudar', child: Text('Estudar')),
            PopupMenuItem(
                value: 'estudar_tudo', child: Text('Estudar todos agora')),
            PopupMenuItem(value: 'renomear', child: Text('Renomear')),
            PopupMenuItem(value: 'excluir', child: Text('Excluir')),
          ],
        ),
      ),
    );
  }
}
