# FlashCards

Aplicativo Android de repetição espaçada, desenvolvido em Flutter. Funciona offline e agenda revisões com base em um algoritmo SM-2 simplificado, com lembrete diário no horário escolhido pelo usuário.

## Funcionalidades

- Criação, edição e exclusão de baralhos e cartões (frente e verso).
- Sessão de estudo com cartões devidos na data atual.
- Estudo de todos os cartões quando não há revisões do dia.
- Cartão que gira na horizontal para mostrar a resposta.
- Avaliação em três níveis (Errei, Bom, Fácil) com recálculo da próxima revisão.
- Lembrete diário calculado pelo primeiro dia com cartão devido.

## Arquitetura

O projeto segue uma arquitetura em camadas, executada no dispositivo:

- `lib/telas/`: camada de apresentação (lista de baralhos, detalhe e estudo).
- `lib/models.dart` e `lib/sm2.dart`: camada de domínio (cartões, baralhos e algoritmo).
- `lib/armazenamento.dart`, `lib/notificacoes.dart` e `lib/horario_lembrete.dart`: camada de infraestrutura (persistência e notificações).

## Tecnologias

- Flutter e Dart
- shared_preferences (persistência local)
- uuid (identificadores)
- flutter_local_notifications e timezone (lembretes)

## Como executar

```bash
flutter pub get
flutter run
```

Para gerar o APK de release:

```bash
flutter build apk --release
```

## Autor

Jameson da Silva Madureira (matrícula 04113356), Análise e Desenvolvimento de Sistemas, UNAMA.
