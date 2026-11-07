# Tarefa: telas do assistente

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico, para Android e Web.

- O app Flutter fica na pasta `recomeco/`, um nível abaixo da raiz do git. Rode todos os comandos `flutter` e `dart` a partir dela. Todos os caminhos abaixo são relativos a ela.
- As telas nunca acessam o Firebase nem o Gemini diretamente.
- A lógica já está pronta em `lib/features/assistant/`: `conversationsProvider`, `messagesProvider`, `assistantContextProvider`, `assistantControllerProvider`, `AssistantSendFailure` e `AssistantService`.
- Estilo obrigatório: cores só de `Theme.of(context).colorScheme` e textos só de `Theme.of(context).textTheme`. Pesos só 400, 500 e 600. Nada de altura fixa em contêiner com texto. Não redefina o que o tema já define.
- Use `PageContent`, `EmptyState`, `ErrorState`, `SubmitButton` e `listenAsyncErrors`, de `lib/core/widgets/`, quando couberem.

Leia antes de começar: `lib/features/assistant/`, `lib/core/router/`, `lib/core/widgets/`, `lib/core/theme/app_theme.dart`, `lib/features/relapses/presentation/relapses_tab.dart` e `test/helpers/test_app.dart`.

## Objetivo

Substituir a página provisória da aba Assistente pela lista de conversas e pela tela de chat.

## Arquivos que podem ser alterados

Alterar:

- `lib/core/router/app_routes.dart`, `lib/core/router/app_router.dart`
- `lib/features/assistant/presentation/assistant_page.dart`
- `lib/features/assistant/domain/assistant_instructions.dart` (somente a linha indicada abaixo)
- `test/features/assistant/domain/assistant_instructions_test.dart`
- `test/app_navigation_test.dart`, somente se o novo conteúdo da aba quebrar a verificação existente

Criar:

- `lib/features/assistant/presentation/chat_page.dart`
- `lib/features/assistant/presentation/assistant_notice.dart`
- `lib/features/assistant/presentation/chat_bubble.dart`
- `test/features/assistant/presentation/assistant_flow_test.dart`

Não altere nenhum outro arquivo. Em especial, não toque em `lib/core/theme/`, nos repositórios, no serviço, nos providers, no controller, em `lib/core/firebase/`, `firestore.rules`, `pubspec.yaml`, `android/`, `web/`, `CLAUDE.md` nem `prompts/`. Não adicione dependências.

## Requisitos

### Instruções ao modelo

Em `buildSystemInstruction`, acrescente uma diretriz: `Formato: escreva em texto simples, sem markdown, sem asteriscos e sem títulos.` A tela mostra o texto sem formatação. Cubra isso no teste de instruções.

### Rotas

Acrescente em `AppRoutes`:

- `assistantNew = '/assistente/nova'`
- `static String assistantChat(String id) => '/assistente/$id'`

Em `app_router.dart`, adicione como sub-rotas de `/assistente`, com `nova` antes do parâmetro:

- `nova`: `ChatPage()`
- `:id`: `ChatPage(conversationId: state.pathParameters['id'])`

Abra as duas com `context.push`.

### `AssistantNotice`

Aviso fixo, em um `Card` com `surfaceContainerHigh` e `Icons.info_outline`, em `bodySmall`, exatamente com este texto:

```text
Sou um assistente de inteligência artificial, não um profissional de saúde. As conversas são processadas pelo Gemini, do Google, e podem ser revisadas para melhorar o serviço: não compartilhe dados pessoais nem informações sensíveis. Uso para maiores de 18 anos.

Se estiver em crise, ligue para o CVV: 188, 24 horas. Em emergência médica, ligue para o SAMU: 192.
```

### `AssistantPage`

`ConsumerWidget` com `AppBar` "Assistente" e `FloatingActionButton.extended` "Nova conversa", usando `conversationsProvider`.

| Estado | Conteúdo |
|---|---|
| Carregando | `CircularProgressIndicator` centralizado |
| Erro | `ErrorState`, invalidando `conversationsProvider` |
| Sem conversas | `AssistantNotice` e `EmptyState` com `Icons.chat_bubble_outline` e `Quando bater a vontade ou surgir uma dúvida, comece uma conversa.` |
| Com conversas | Lista com largura máxima de 720 |

- Considere somente as conversas com `messageCount > 0`. Uma conversa sem mensagens não aparece.
- Cada item: `ListTile` com título, em uma linha com reticências; subtítulo com a data de `lastMessageAt`, com `formatCompactDate`, ou `Agora` quando for nula; `Icons.chevron_right`; e `Divider` entre os itens. Toque abre a conversa.
- Pressionar e segurar abre um `AlertDialog` de exclusão ("Excluir conversa?", `Esta conversa e todas as mensagens serão apagadas.`, com "Cancelar" e "Excluir"), que chama `deleteConversation`. Mostre erros com `listenAsyncErrors`.
- Deixe espaço no fim da lista para o botão flutuante.

### `ChatBubble`

`ChatBubble({required ChatMessage message})`:

- Usuário: alinhado à direita, fundo `primary`, texto `onPrimary`.
- Modelo: alinhado à esquerda, fundo `surfaceContainerHigh`, texto `onSurface`.
- `bodyLarge`, `SelectableText`, cantos de raio 16, `padding` de 12 por 16, e largura máxima de 80% da área disponível, limitada a 560.
- `Semantics` com `label` iniciando por `Você: ` ou `Assistente: `.

### `ChatPage`

`ConsumerStatefulWidget` com `String? conversationId`, opcional. `AppBar` "Assistente". Corpo em `Column`, com a lista em `Expanded` e o campo de texto embaixo, dentro de `SafeArea`.

**Estado:** guarde o id atual em um campo do `State`, começando com `widget.conversationId`.

**Lista de mensagens:**

- `ListView.builder` com `reverse: true`, para ficar sempre nas mensagens mais recentes, com largura máxima de 720.
- O `AssistantNotice` é o item mais antigo da lista, aparecendo acima da primeira mensagem, e também aparece numa conversa ainda vazia.
- Sem id, não leia `messagesProvider`; mostre só o aviso.
- Enquanto `assistantControllerProvider` estiver carregando, mostre abaixo da última mensagem uma bolha do modelo com `Escrevendo…`.
- Em erro ao carregar as mensagens, use `ErrorState`, invalidando `messagesProvider(id)`.

**Tentar novamente:** quando a última mensagem for do usuário e o controller não estiver carregando, mostre abaixo dela o texto `O assistente não respondeu.` e um `TextButton` "Tentar novamente", que chama `retry(id)`.

**Campo de texto:**

- `TextField` de várias linhas (até 4 visíveis), com `hintText: 'Escreva sua mensagem'`, `maxLength: AssistantService.maxMessageLength`, contador oculto e `textCapitalization: TextCapitalization.sentences`.
- `IconButton.filled` com `Icons.send`, `tooltip: 'Enviar'`, desativado com texto vazio, sem contexto ou com o controller carregando.
- O botão fica desativado até `ref.watch(assistantContextProvider)` ter valor. Enquanto não houver contexto, nada é enviado.

**Enviar:**

1. Guarde o texto e limpe o campo.
2. Chame `send(conversationId: _conversationId, text: texto)`.
3. Se devolver um id, guarde-o em `_conversationId` com `setState`. Isso vale também quando a resposta falhou, porque a mensagem já foi gravada.
4. Se lançar exceção, nenhuma mensagem foi gravada: devolva o texto ao campo.
5. Mostre os erros com `listenAsyncErrors`.

Confira `mounted` depois de cada `await`. Descarte os controllers no `dispose`.

### Testes

Em `assistant_flow_test.dart`, com `pumpTestApp`, `FakeConversationRepository` e `FakeAssistantGateway`, cubra:

- sem conversas, mostra o aviso e o estado vazio
- o aviso contém `CVV`, `188`, `SAMU`, `192` e `18 anos`
- conversa com `messageCount` 0 não aparece
- a lista mostra as conversas e abre a escolhida
- erro ao carregar a lista mostra a mensagem, e "Tentar novamente" recupera
- excluir pede confirmação; "Cancelar" mantém, e "Excluir" remove
- nova conversa: enviar mostra a mensagem do usuário e a resposta do modelo, e limpa o campo
- o botão de enviar fica desativado com campo vazio
- enviar numa conversa existente não cria outra
- falha do Gemini mantém a mensagem na tela e mostra "Tentar novamente"; tocar nele mostra a resposta, sem duplicar a mensagem
- a bolha `Escrevendo…` aparece durante o envio, usando um `Completer` no gateway falso, ou equivalente, para segurar a resposta
- com tela de 320×640 e `textScaler: TextScaler.linear(1.5)`, a lista e o chat não geram overflow, confirmado com `tester.takeException()` igual a `null`

Se precisar controlar o tempo da resposta, o `FakeAssistantGateway` pode ser estendido dentro do próprio arquivo de teste. Não altere o arquivo do falso.

## Restrições

- Nomes de classes, arquivos e variáveis em inglês. Textos da interface em português do Brasil.
- Sem dados fictícios, TODOs ou funcionalidades fora desta especificação.
- Os testes não chamam o Gemini nem o Firestore reais.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.
- Se uma verificação falhar e a correção exigir algo fora desta lista de arquivos, pare e descreva o problema em vez de contornar.

## Critérios de aceitação

- [ ] Criar conversa, trocar mensagens, reabrir e excluir funcionam pela interface.
- [ ] Uma falha do Gemini nunca perde nem duplica a mensagem do usuário.
- [ ] O aviso aparece na lista vazia e em toda conversa.
- [ ] Nenhuma cor fixa, e o app funciona nos temas claro e escuro.
- [ ] Apenas os arquivos listados foram criados ou alterados.

## Verificações esperadas

Rode, a partir de `recomeco/`, nesta ordem:

```bash
dart format lib test
flutter analyze
flutter test --timeout 60s
flutter build web --debug
```

Use sempre `--timeout 60s`. Se um teste travar ou o comando passar de 5 minutos sem terminar, interrompa o comando, não insista, e relate qual teste travou.

`flutter analyze` deve terminar sem nenhum problema, e os testes e o build devem passar.

## Ao terminar

Informe:

1. Os arquivos criados e alterados.
2. O resultado de cada verificação.
3. Qualquer desvio desta especificação e o motivo.
