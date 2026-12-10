import 'package:flutter/material.dart';

// Diálogos reutilizáveis. Cada um é um StatefulWidget para que o
// TextEditingController seja criado e descartado (dispose) corretamente.

/// Diálogo com um campo de texto (usado para o nome do baralho).
class _DialogoNome extends StatefulWidget {
  final String titulo;
  final String inicial;

  const _DialogoNome({required this.titulo, required this.inicial});

  @override
  State<_DialogoNome> createState() => _DialogoNomeState();
}

class _DialogoNomeState extends State<_DialogoNome> {
  late final TextEditingController _nome =
      TextEditingController(text: widget.inicial);

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _salvar() {
    final texto = _nome.text.trim();
    if (texto.isEmpty) return; // não aceita nome vazio
    Navigator.pop(context, texto);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: TextField(
        controller: _nome,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Nome do baralho'),
        onSubmitted: (_) => _salvar(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Salvar')),
      ],
    );
  }
}

/// Diálogo com dois campos: frente e verso do cartão.
class _DialogoCartao extends StatefulWidget {
  final String titulo;
  final String frente;
  final String verso;

  const _DialogoCartao({
    required this.titulo,
    required this.frente,
    required this.verso,
  });

  @override
  State<_DialogoCartao> createState() => _DialogoCartaoState();
}

class _DialogoCartaoState extends State<_DialogoCartao> {
  late final TextEditingController _frente =
      TextEditingController(text: widget.frente);
  late final TextEditingController _verso =
      TextEditingController(text: widget.verso);
  String? _erro;

  @override
  void dispose() {
    _frente.dispose();
    _verso.dispose();
    super.dispose();
  }

  void _salvar() {
    final f = _frente.text.trim();
    final v = _verso.text.trim();
    if (f.isEmpty || v.isEmpty) {
      setState(() => _erro = 'Preencha a frente e o verso.');
      return;
    }
    Navigator.pop(context, [f, v]);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _frente,
              autofocus: true,
              minLines: 3,
              maxLines: null, // cresce conforme o texto
              decoration: const InputDecoration(
                labelText: 'Frente',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _verso,
              minLines: 3,
              maxLines: null, // cresce conforme o texto
              decoration: InputDecoration(
                labelText: 'Verso',
                border: const OutlineInputBorder(),
                errorText: _erro,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Salvar')),
      ],
    );
  }
}

/// Pede um nome ao usuário. Retorna null se ele cancelar.
Future<String?> pedirNome(
  BuildContext context, {
  required String titulo,
  String inicial = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogoNome(titulo: titulo, inicial: inicial),
  );
}

/// Pede frente e verso. Retorna [frente, verso] ou null se cancelar.
Future<List<String>?> pedirCartao(
  BuildContext context, {
  required String titulo,
  String frente = '',
  String verso = '',
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) =>
        _DialogoCartao(titulo: titulo, frente: frente, verso: verso),
  );
}

/// Pergunta se o usuário confirma a exclusão. Retorna true/false.
Future<bool> confirmarExclusao(BuildContext context, String mensagem) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Confirmar exclusão'),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}
