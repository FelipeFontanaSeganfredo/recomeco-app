# Tarefa: modelos de dados e conversão para o Firestore

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- Arquitetura por funcionalidade: `lib/features/<funcionalidade>/{data,domain,presentation}`.
- `domain` contém Dart puro: não pode importar Flutter nem Firebase.
- `data` faz a conversão de e para os documentos do Firestore.
- As regras em `firestore.rules` já estão prontas e definem o formato aceito pelo banco. Leia esse arquivo, mas não o altere.

## Objetivo

Criar os modelos imutáveis e os conversores dos seis tipos de documento. Esta tarefa não inclui repositórios, telas, providers nem leitura ou escrita real no banco.

## Coleções

```text
users/{uid}
users/{uid}/dailyLogs/{yyyy-MM-dd}
users/{uid}/relapses/{id}
users/{uid}/conversations/{id}
users/{uid}/conversations/{id}/messages/{id}
users/{uid}/achievements/{achievementId}
```

## Arquivos que podem ser alterados

Alterar: `pubspec.yaml` e `pubspec.lock`.

Criar somente:

| Domínio | Conversor |
|---|---|
| `lib/features/profile/domain/user_profile.dart` | `lib/features/profile/data/user_profile_mapper.dart` |
| `lib/features/consumption/domain/daily_log.dart` | `lib/features/consumption/data/daily_log_mapper.dart` |
| `lib/features/relapses/domain/relapse.dart` | `lib/features/relapses/data/relapse_mapper.dart` |
| `lib/features/assistant/domain/conversation.dart` | `lib/features/assistant/data/conversation_mapper.dart` |
| `lib/features/assistant/domain/chat_message.dart` | `lib/features/assistant/data/chat_message_mapper.dart` |
| `lib/features/achievements/domain/unlocked_achievement.dart` | `lib/features/achievements/data/unlocked_achievement_mapper.dart` |

Testes, um por conversor, em `test/features/<funcionalidade>/data/<nome>_mapper_test.dart`, e `test/features/consumption/domain/daily_log_test.dart`.

Não altere nenhum outro arquivo. Em especial, não toque em `firestore.rules`, `firestore-tests/`, `firebase.json`, os arquivos já existentes em `lib/core/`, `lib/app.dart`, `lib/main.dart`, nos arquivos Gradle, em `CLAUDE.md` nem em `prompts/`.

## Dependência

Adicione somente:

```bash
flutter pub add cloud_firestore
```

## Modelos de domínio

Todas as classes têm campos `final`, construtor `const` com parâmetros nomeados, `copyWith`, `==` e `hashCode`. Campos `DateTime?` e demais opcionais são anuláveis. Nenhuma validação nos construtores.

Em `copyWith`, não é preciso permitir limpar um campo para `null`.

| Classe | Campos |
|---|---|
| `UserProfile` | `String uid`, `String displayName`, `String email`, `DateTime? quitDate`, `int? cigarettesPerDay`, `int? cigarettesPerPack`, `double? pricePerPack`, `DateTime? createdAt`, `DateTime? updatedAt` |
| `DailyLog` | `String date`, `int cigarettesSmoked`, `int? cravingLevel`, `String? note`, `DateTime? createdAt`, `DateTime? updatedAt` |
| `Relapse` | `String id`, `DateTime occurredAt`, `int cigarettesSmoked`, `String? trigger`, `String? note`, `DateTime? createdAt`, `DateTime? updatedAt` |
| `Conversation` | `String id`, `String title`, `String summary`, `int messageCount`, `DateTime? createdAt`, `DateTime? lastMessageAt` |
| `ChatMessage` | `String id`, `ChatRole role`, `String text`, `DateTime? createdAt` |
| `UnlockedAchievement` | `String id`, `DateTime? unlockedAt` |

Detalhes:

- `ChatRole` é um enum em `chat_message.dart` com os valores `user` e `model`.
- `DailyLog.date` é o texto `yyyy-MM-dd` da data local do usuário, igual ao id do documento.
- `DailyLog` tem o método estático `static String dateKeyFor(DateTime date)`, que devolve esse texto com mês e dia preenchidos com zero. Não use `intl`.

## Conversores

Cada conversor é uma classe com construtor privado e dois métodos estáticos:

- `fromFirestore(String id, Map<String, dynamic> data)` devolve o modelo. Em `UserProfile`, `id` vira `uid`. Em `DailyLog`, o campo `date` vem do mapa.
- `toFirestore(modelo)` devolve `Map<String, dynamic>`.

Regras obrigatórias:

1. **Datas na leitura:** `Timestamp` vira `DateTime` local, com `toDate()`.
2. **Timestamps pendentes:** logo após uma escrita com `serverTimestamp`, o Firestore entrega `createdAt`, `updatedAt`, `lastMessageAt` e `unlockedAt` como `null`. A leitura precisa aceitar isso e devolver `null`, sem lançar erro.
3. **Campos controlados pelo servidor:** `toFirestore` não inclui `createdAt`, `updatedAt`, `lastMessageAt` nem `unlockedAt`. Os repositórios da próxima etapa vão preenchê-los.
4. **Campos de identificação:** `toFirestore` não inclui `uid` nem `id`. Em `DailyLog`, inclui `date`.
5. **Opcionais:** `toFirestore` omite do mapa os campos nulos.
6. **Data da recaída:** `occurredAt` vira `Timestamp` na escrita. `quitDate`, quando presente, também.
7. **Preço:** `pricePerPack` pode chegar como `int` ou `double`. Leia com `(valor as num?)?.toDouble()`.
8. **Papel da mensagem:** grave `role` como `'user'` ou `'model'`. Na leitura, um valor desconhecido lança `FormatException`.
9. **Documento inválido:** campo obrigatório ausente ou de tipo errado lança `FormatException` com o nome do campo, em vez de `TypeError`. São obrigatórios: `displayName`, `email`, `date`, `cigarettesSmoked`, `occurredAt`, `title`, `summary`, `messageCount`, `role` e `text`.

O conversor de `UnlockedAchievement` devolve um mapa vazio em `toFirestore`.

Não duplique o tratamento de campos entre os conversores. Coloque as funções de leitura compartilhadas (campo obrigatório com `FormatException` e conversão de `Timestamp`) em `lib/core/data/firestore_fields.dart`, e cubra-as em `test/core/data/firestore_fields_test.dart`. Esses são os únicos arquivos permitidos dentro de `lib/core/` e `test/core/`.

## Testes

Para cada conversor, cubra:

- ida e volta com todos os campos preenchidos
- documento só com os campos obrigatórios
- timestamps nulos
- ausência dos campos do servidor e dos nulos em `toFirestore`
- `FormatException` para campo obrigatório ausente

E também:

- `pricePerPack` recebido como `int`
- `role` desconhecido
- `DailyLog.dateKeyFor(DateTime(2026, 3, 5))` devolvendo `2026-03-05`

Os testes usam `Timestamp` diretamente e não inicializam o Firebase.

## Restrições

- Sem repositórios, providers, telas, dados fictícios ou TODOs.
- Nomes de classes, arquivos e variáveis em inglês.
- Não adicione pacotes de geração de código, como `freezed`.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos ou dependências, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Nenhum arquivo em `domain/` importa Flutter ou Firebase.
- [ ] Os mapas gerados usam exatamente os nomes de campo aceitos por `firestore.rules`.
- [ ] Os seis conversores tratam timestamps pendentes sem erro.
- [ ] Apenas os arquivos listados foram criados ou alterados.

## Verificações esperadas

Rode, a partir de `recomeco/`, nesta ordem:

```bash
dart format lib test
flutter analyze
flutter test
```

`flutter analyze` deve terminar sem nenhum problema, e todos os testes devem passar.

## Ao terminar

Informe:

1. Os arquivos criados e alterados.
2. O resultado de cada verificação.
3. Qualquer desvio desta especificação e o motivo.
