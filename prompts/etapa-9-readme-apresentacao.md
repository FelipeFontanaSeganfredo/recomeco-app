# Tarefa: README e roteiro da apresentação

## Contexto

Recomeço é um app Flutter de apoio a quem quer parar de fumar, feito como trabalho acadêmico da disciplina de Desenvolvimento Mobile. A entrega é em 10/12/2026 e inclui uma apresentação, o repositório no GitHub e um APK.

- O repositório tem o app Flutter em `recomeco/`, as diretrizes do projeto em `CLAUDE.md` e os prompts de cada etapa em `prompts/`.
- Esta tarefa é só de documentação: **não altere nenhum código.**
- **Tudo o que você escrever precisa ser verdade no código atual.** Leia antes de descrever. Se não conseguir confirmar algo, não escreva.

Leia antes de começar: `CLAUDE.md`, `recomeco/pubspec.yaml`, `recomeco/firestore.rules`, `recomeco/lib/` (estrutura e os arquivos principais de cada funcionalidade), `recomeco/test/` (para saber o que é testado), `recomeco/firestore-tests/` e a lista de arquivos em `prompts/`.

## Arquivos que podem ser alterados

- `README.md` (raiz do repositório): substitua o conteúdo atual.
- `recomeco/README.md`: substitua o texto padrão do Flutter por um parágrafo curto que aponte para o README da raiz.
- `docs/apresentacao.md`: crie.

Não altere nenhum outro arquivo.

## Requisitos

### `README.md`, em português do Brasil

Seções, nesta ordem:

1. **Recomeço:** uma frase sobre o que o app faz e para quem.
2. **Funcionalidades:** autenticação (e-mail e senha, Google, recuperação de senha), configuração inicial e perfil, dashboard (dias de recomeço, cigarros evitados, economia, últimos 7 dias), registro diário (CRUD), recaídas (CRUD e sugestão a partir do registro diário), assistente com Gemini e histórico de conversas, conquistas (25 medalhas em 6 categorias), aparência (sistema, claro e escuro).
3. **Requisitos da disciplina:** uma tabela com cada requisito obrigatório do `CLAUDE.md` e onde ele está no código, com links relativos para as pastas.
4. **Tecnologias:** Flutter e Dart, com as versões do `pubspec.yaml` e do `.metadata` quando houver, além de Firebase Authentication, Cloud Firestore, Firebase AI Logic (Gemini), App Check com reCAPTCHA Enterprise, Riverpod, go_router e shared_preferences. Para cada um, uma linha dizendo por que é usado.
5. **Arquitetura:** o fluxo telas → providers/controllers → repositórios → Firebase/Gemini; a regra de que `domain/` é Dart puro; e a estrutura de pastas por funcionalidade. Use um diagrama em texto ou em Mermaid.
6. **Modelo de dados:** as coleções do Firestore, como no `CLAUDE.md`, e um resumo das regras de segurança: cada usuário só acessa os próprios dados, os campos são validados, e mensagens e conquistas não podem ser editadas.
7. **Assistente e privacidade:** o que é enviado ao Gemini (só números de progresso e a conversa, nunca nome, e-mail ou identificadores), o resumo da conversa, os limites do assistente (sem diagnóstico nem remédios, indicação do CVV 188 e do SAMU 192), o aviso fixo no chat e o uso para maiores de 18 anos.
8. **Segurança:** App Check obrigatório no Gemini, provedor de debug só em desenvolvimento, e chaves de assinatura fora do repositório.
9. **Como executar:**
   - pré-requisitos: Flutter, Android SDK e Firebase CLI
   - `flutter pub get` e `flutter run`
   - Gemini em desenvolvimento: o app imprime um token de debug do App Check, que precisa ser registrado no console do Firebase (Security > App Check > Apps > Manage debug tokens) ou com `firebase appcheck:debugtokens:create`
   - APK de release: `flutter build apk --release`. Sem o arquivo `android/key.properties`, o build usa a chave de debug. Explique o formato do arquivo, com as chaves `storePassword`, `keyPassword`, `keyAlias` e `storeFile`, **sem nenhum valor real**.
10. **Testes:** os comandos `flutter analyze`, `flutter test` e o teste das regras do Firestore, exatamente como no `CLAUDE.md`. Conte quantos arquivos de teste existem, usando os arquivos reais, sem inventar números.
11. **Desenvolvimento com agentes:** como o projeto foi feito: Claude Code como arquiteto, planejador e revisor; DeepSeek Flash como implementador pelo OpenCode; cada etapa com um prompt em `prompts/`, com link para a pasta. Liste as etapas a partir dos nomes dos arquivos de `prompts/`.
12. **Limitações conhecidas:** App Check pelo reCAPTCHA Enterprise no Android em Preview; emulador Android recusado pelo reCAPTCHA, por isso é preciso usar o build de debug nele; plano gratuito do Gemini, com cota limitada e conteúdo que pode ser revisado pelo Google; Web testada só em desenvolvimento.

### `docs/apresentacao.md`

Roteiro de 12 a 15 minutos, em português, com:

1. **Slides**, de 10 a 12, cada um com título, 3 a 5 tópicos curtos e o tempo sugerido. Inclua: problema, proposta, funcionalidades, arquitetura, Firebase (Auth, Firestore, regras), Gemini (fluxo, privacidade, segurança), conquistas, identidade visual "Amanhecer", processo com agentes, testes e qualidade, desafios e aprendizados, encerramento.
2. **Roteiro da demonstração ao vivo**, passo a passo, cobrindo: login, dashboard, criar e editar um registro diário, registrar uma recaída a partir da sugestão, conversar com o assistente, mostrar o histórico, abrir as conquistas, trocar o tema e mostrar os dados no console do Firestore.
3. **Desafios e aprendizados reais**, usando os fatos do `CLAUDE.md` e dos prompts. Por exemplo: App Check e reCAPTCHA (o emulador é recusado e o celular real passa), a GPU do emulador, a privacidade no plano gratuito do Gemini, e a revisão do código gerado por IA.
4. **Plano B** para a demonstração, caso não haja internet ou o Gemini falhe: o que mostrar em vez disso.
5. **Perguntas prováveis da banca**, de 6 a 8, com respostas curtas.

## Restrições

- Português do Brasil, com tom claro e direto.
- Não invente funcionalidades, números, capturas de tela, links ou resultados.
- Nenhum segredo: sem senhas, tokens de debug nem conteúdo de `key.properties`. O ID do projeto Firebase e o nome do pacote podem aparecer.
- Não altere código, testes, configuração nem `CLAUDE.md`.
- Não faça `git commit`, `git add` nem qualquer outra operação que altere o histórico.

## Critérios de aceitação

- [ ] Cada afirmação técnica pode ser conferida no código.
- [ ] Os comandos de execução e de teste funcionam como escritos.
- [ ] Nenhum segredo aparece.
- [ ] Apenas os três arquivos permitidos foram criados ou alterados.

## Verificações esperadas

Confira que os links relativos do README apontam para caminhos existentes. Não é preciso rodar o Flutter.

## Ao terminar

Informe:

1. Os arquivos criados e alterados.
2. Qualquer ponto que você não conseguiu confirmar no código e por isso deixou de fora.
