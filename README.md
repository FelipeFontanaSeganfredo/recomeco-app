# Recomeço

O Recomeço é um app Flutter de apoio a quem quer parar de fumar. Ele acompanha os dias de recomeço, o consumo diário, as recaídas e a economia, e oferece um assistente conversacional com limites claros. Foi feito para Android e Web como trabalho acadêmico da disciplina de Desenvolvimento Mobile, com entrega em 10/12/2026.

Para a apresentação: [roteiro completo](docs/apresentacao.md) e [guia do dia](docs/dia-da-apresentacao.md), com o teste geral de saúde e o checklist.

## Funcionalidades

- **Autenticação:** login e cadastro com e-mail e senha, login com Google e recuperação de senha por e-mail. Depois do login, o app encaminha para a configuração inicial ou para as abas principais.
- **Configuração inicial e perfil:** nome, data em que parou de fumar, cigarros por dia, cigarros por maço e preço do maço. O perfil pode ser editado depois, e a sessão pode ser encerrada.
- **Dashboard:** dias de recomeço, cigarros evitados, economia em reais e um gráfico dos últimos 7 dias. As métricas são calculadas a partir dos registros, não armazenadas.
- **Registro diário:** um registro por data (`yyyy-MM-dd`), com cigarros fumados, vontade de fumar de 1 a 5 (opcional) e observação (opcional). Tem criação, leitura, edição e exclusão.
- **Recaídas:** criação, leitura, edição e exclusão, com data, cigarros fumados, gatilho e observação. Só uma recaída registrada explicitamente reinicia a contagem de dias; um registro diário com cigarros não reinicia sozinho e, se o dia for posterior à data de parada, o app sugere registrar a recaída.
- **Assistente com Gemini:** conversas com o assistente, histórico de conversas salvo no Firestore, criação de nova conversa, exclusão de conversa e nova tentativa quando a resposta falha.
- **Conquistas:** 25 medalhas em 6 categorias (tempo, dinheiro, cigarros evitados, constância, apoio e recomeço). São desbloqueadas por dados reais, ficam salvas no Firestore e não são perdidas depois de uma recaída. A aba tem medalhas desenhadas no próprio app e uma celebração ao desbloquear.
- **Aparência:** escolha entre sistema, claro e escuro, salva por aparelho com `shared_preferences`.

## Requisitos da disciplina

Os requisitos obrigatórios estão definidos no [`CLAUDE.md`](CLAUDE.md).

| Requisito obrigatório | Onde está no código |
|---|---|
| App construído com Flutter | [`recomeco/`](recomeco/) é o app Flutter; dependências e versões em [`recomeco/pubspec.yaml`](recomeco/pubspec.yaml) |
| Firebase Authentication para autenticação | [`recomeco/lib/features/auth`](recomeco/lib/features/auth) — repositório, controllers e telas de login, cadastro e recuperação |
| Firestore com CRUD completo | CRUD completo no diário ([`firestore_daily_log_repository.dart`](recomeco/lib/features/consumption/data/firestore_daily_log_repository.dart)) e nas recaídas ([`firestore_relapse_repository.dart`](recomeco/lib/features/relapses/data/firestore_relapse_repository.dart)). O perfil é lido e atualizado ([`firestore_profile_repository.dart`](recomeco/lib/features/profile/data/firestore_profile_repository.dart)); conversas e mensagens são criadas, lidas e excluídas ([`firestore_conversation_repository.dart`](recomeco/lib/features/assistant/data/firestore_conversation_repository.dart)); conquistas são criadas e lidas ([`firestore_achievement_repository.dart`](recomeco/lib/features/achievements/data/firestore_achievement_repository.dart)), e as regras permitem excluí-las, mas não editá-las |
| Pelo menos uma funcionalidade adicional relevante | Assistente com Gemini em [`recomeco/lib/features/assistant`](recomeco/lib/features/assistant) e conquistas em [`recomeco/lib/features/achievements`](recomeco/lib/features/achievements) |
| Integração com Gemini como funcionalidade de IA | [`gemini_assistant_gateway.dart`](recomeco/lib/features/assistant/data/gemini_assistant_gateway.dart), com o modelo definido em um único lugar |
| Persistência no Firestore dos dados da funcionalidade adicional, incluindo o histórico de conversas de IA | [`firestore_conversation_repository.dart`](recomeco/lib/features/assistant/data/firestore_conversation_repository.dart) grava conversas e as mensagens na subcoleção `messages`; o resumo também fica na conversa |

## Tecnologias

| Tecnologia | Versão | Por que é usada |
|---|---|---|
| Flutter | 3.47.6, canal stable (revisão `5fc346839b5d0eef006ed8404392afb4dfae428d` registrada no [`.metadata`](recomeco/.metadata)) | Interface para Android e Web com um só código |
| Dart | SDK `^3.13.5` ([`pubspec.yaml`](recomeco/pubspec.yaml)) | Linguagem do app e das regras de negócio |
| Firebase Authentication (`firebase_auth`) | `^7.0.1` | Login com e-mail e senha, login com Google e recuperação de senha |
| Cloud Firestore (`cloud_firestore`) | `^7.1.0` | Persistência do perfil, diário, recaídas, conversas, mensagens e conquistas, com atualização em tempo real |
| Firebase AI Logic (`firebase_ai`) | `^5.1.0` | Chamadas ao Gemini sem colocar chave de API no app |
| App Check (`firebase_app_check`) | `^0.5.1` | Atestação das chamadas ao Gemini, com reCAPTCHA Enterprise em release e provedor de debug em desenvolvimento |
| Riverpod (`flutter_riverpod`) | `^3.4.3` | Providers e controllers para estado, injeção de dependências e testabilidade, sem geração de código |
| go_router | `^18.1.3` | Rotas, redirecionamento por sessão e abas com estado preservado |
| shared_preferences | `^2.5.6` | Preferência de aparência salva por aparelho |
| Firebase Core (`firebase_core`) | `^5.1.0` | Inicialização do Firebase antes do app |

## Arquitetura

O fluxo é sempre **telas → providers/controllers → repositórios → Firebase/Gemini**:

```mermaid
flowchart LR
  T[Telas<br/>presentation] --> C[Providers e controllers]
  C --> R[Repositórios<br/>data]
  R --> F[(Firebase<br/>Authentication e Firestore)]
  R --> G[Firebase AI Logic<br/>Gemini]
  C --> D[Regras de negócio<br/>domain em Dart puro]
  R --> D
```

- As telas não acessam Firebase nem Gemini: os providers injetam as instâncias e o acesso a dados fica nos repositórios em `data/`.
- Tudo em `domain/` é Dart puro: sem Flutter, sem Firebase e sem `firebase_ai`. É onde ficam modelos, validadores, cálculo de progresso, sugestão de recaída, catálogo de conquistas e instruções do assistente.
- Os repositórios convertem exceções do Firebase em falhas com mensagens em português para o usuário.
- As métricas do dashboard e o progresso das conquistas são calculados a partir dos registros; não são duplicados no banco.
- A estrutura é por funcionalidade, dentro de [`recomeco/lib/`](recomeco/lib/):

```text
recomeco/lib/
  core/                    # tema, rotas, erros, formatação, relógio e widgets compartilhados
  features/
    auth/                  # data, domain, presentation
    profile/               # data, domain, presentation
    dashboard/             # domain e presentation (não tem repositório: calcula a partir dos registros)
    consumption/           # data, domain, presentation
    relapses/              # data, domain, presentation
    assistant/             # data, domain, presentation
    achievements/          # data, domain, presentation
    settings/              # data, domain, presentation
```

## Modelo de dados

Tudo fica dentro do usuário no Firestore:

```text
users/{uid}
  displayName, email, quitDate, cigarettesPerDay, cigarettesPerPack, pricePerPack, createdAt, updatedAt
users/{uid}/dailyLogs/{yyyy-MM-dd}
  date, cigarettesSmoked, cravingLevel?, note?, createdAt, updatedAt
users/{uid}/relapses/{id}
  occurredAt, cigarettesSmoked, trigger?, note?, createdAt, updatedAt
users/{uid}/conversations/{id}
  title, summary, messageCount, createdAt, lastMessageAt
users/{uid}/conversations/{id}/messages/{id}
  role (user|model), text, createdAt
users/{uid}/achievements/{achievementId}
  unlockedAt
```

Resumo das regras de segurança em [`recomeco/firestore.rules`](recomeco/firestore.rules):

- Cada usuário só lê, cria, atualiza ou exclui documentos cujo `uid` seja o da própria sessão.
- Os campos são validados: tipos, tamanhos, intervalos de valores, datas e timestamps de criação e atualização.
- Em `dailyLogs`, o campo `date` é o texto `yyyy-MM-dd` e precisa ser igual ao ID do documento.
- No perfil, os campos de parada e consumo são opcionais até a configuração inicial terminar.
- Mensagens e conquistas não podem ser editadas depois de criadas: as regras permitem criar, ler e excluir, mas não atualizar.
- Conversas só podem ser atualizadas mantendo o `createdAt` original; mensagens novas precisam usar o horário do servidor.

## Assistente e privacidade

- O app usa o Firebase AI Logic com o modelo `gemini-3.5-flash-lite`, definido em [`gemini_assistant_gateway.dart`](recomeco/lib/features/assistant/data/gemini_assistant_gateway.dart).
- O contexto enviado ao Gemini é montado em [`assistant_instructions.dart`](recomeco/lib/features/assistant/domain/assistant_instructions.dart) e contém apenas números de progresso (dias sem fumar, cigarros evitados e quantidade de recaídas), o resumo da conversa e as mensagens. O app não inclui nome, e-mail, `uid` nem outro identificador no prompt; o que a pessoa escrever no chat é enviado como mensagem, e o aviso pede que ela não compartilhe dados pessoais.
- O resumo é gerado a cada 10 mensagens (com tolerância para uma falha de resposta) e combina o resumo anterior com as últimas 12 mensagens. Cada resposta usa o resumo e as últimas 12 mensagens, não o histórico inteiro. O resumo tem no máximo 150 palavras e fica salvo na conversa, limitado a 4000 caracteres.
- Limites do assistente: não é profissional de saúde, não diagnostica, não prescreve e não indica medicamentos, doses nem reposição de nicotina. Em crise, orienta o CVV pelo telefone 188; em emergência médica, orienta o SAMU pelo telefone 192.
- Um aviso fixo aparece no topo do chat (e na aba do assistente quando não há conversas): ele diz que o assistente é de inteligência artificial e não é profissional de saúde, que as conversas são processadas pelo Gemini e podem ser revisadas para melhorar o serviço, que não se devem compartilhar dados pessoais e que o uso é para maiores de 18 anos. O mesmo aviso traz CVV 188 e SAMU 192.
- O plano gratuito do Gemini tem cota limitada e permite revisão humana do conteúdo. Por isso o app não envia dados pessoais e pede que a pessoa também não os escreva no chat.

## Segurança

- O App Check é ativado no início do app, em [`app_check_setup.dart`](recomeco/lib/core/firebase/app_check_setup.dart), antes de `runApp`. Em release, usa reCAPTCHA Enterprise no Android e na Web; o provedor de debug é usado somente quando `kDebugMode` é verdadeiro.
- As chamadas ao Gemini passam pelo Firebase AI Logic com App Check obrigatório. No desenvolvimento, o provedor de debug imprime um token no log; esse token precisa ser registrado no console do Firebase para o emulador ou o build de debug conseguir falar com o Gemini.
- O Firebase Authentication e as regras do Firestore cuidam do acesso aos dados; as telas não leem nem gravam no banco diretamente.
- As chaves de assinatura ficam fora do repositório: o [`.gitignore`](.gitignore) da raiz ignora `*.jks`, `*.keystore` e `**/android/key.properties`. O build, configurado em [`android/app/build.gradle.kts`](recomeco/android/app/build.gradle.kts), lê `android/key.properties` se ele existir e, sem ele, usa a chave de debug.
- O ID do projeto Firebase (`recomeco-app-2026`) e o nome do pacote (`com.felipeseganfredo.recomeco`) não são segredos. Senhas, tokens de debug e conteúdo de keystore não são versionados.

## Como executar

### Pré-requisitos

- Flutter 3.47.6 (canal stable) com Dart compatível com `^3.13.5`.
- Android SDK configurado para rodar no emulador ou em um celular Android.
- Firebase CLI instalado e autenticado (`firebase login`).
- Projeto Firebase `recomeco-app-2026` com Authentication, Cloud Firestore e Firebase AI Logic configurados. O app já traz [`firebase_options.dart`](recomeco/lib/firebase_options.dart) e `android/app/google-services.json`.

### Rodar o app

A partir da pasta do app:

```bash
cd recomeco
flutter pub get
flutter run
```

Para abrir no navegador durante o desenvolvimento:

```bash
flutter run -d chrome
```

### Gemini em desenvolvimento

No build de debug, o App Check usa o provedor de debug e imprime um token no log. Registre esse token no console do Firebase, em **Security > App Check > Apps > Manage debug tokens**, ou crie pelo CLI:

```bash
firebase appcheck:debugtokens:create <TOKEN> --app <ID_DO_APP> --display-name "<nome>" --project recomeco-app-2026
```

O `<ID_DO_APP>` é o do app Android ou Web no console, e o próprio log do app mostra o comando completo com esses valores.

Sem o token registrado, as chamadas ao Gemini são recusadas pelo App Check. O token é de desenvolvimento: não versione nem compartilhe.

### APK de release

```bash
cd recomeco
flutter build apk --release
```

Sem o arquivo `android/key.properties`, o build de release usa a chave de debug, o que serve para testar mas não para publicar. Para assinar com uma chave própria, crie `recomeco/android/key.properties`, fora do controle de versão, neste formato (sem valores reais neste repositório):

```properties
storePassword=<senha do keystore>
keyPassword=<senha da chave>
keyAlias=<alias da chave>
storeFile=<caminho do keystore>
```

O `.gitignore` da raiz já ignora `*.jks`, `*.keystore` e `**/android/key.properties`.

## Testes

A partir de `recomeco/`:

```bash
flutter analyze
flutter test
```

Existem **40 arquivos `*_test.dart`** em [`recomeco/test/`](recomeco/test/), entre testes de unidade, de widget e de fluxo, além de 9 helpers de teste com repositórios e gateway falsos. Os testes não chamam Firebase nem Gemini reais.

As regras do Firestore são testadas com o emulador. Rode a partir de `recomeco/`, com `JAVA_HOME` apontando para um JDK (o `jbr` do Android Studio funciona), e com as dependências de [`recomeco/firestore-tests/`](recomeco/firestore-tests/) instaladas:

```bash
firebase emulators:exec --only firestore --project demo-recomeco "node --test firestore-tests/rules.test.js"
```

O arquivo de teste é [`rules.test.js`](recomeco/firestore-tests/rules.test.js). Na primeira vez, instale as dependências Node com `npm install` dentro de `firestore-tests/`.

## Desenvolvimento com agentes

O projeto foi feito em etapas, com dois agentes e revisão humana:

- **Claude Code** foi o agente principal: arquiteto, planejador, revisor e coordenador. Definiu a arquitetura, quebrou o trabalho em etapas, escreveu os prompts, revisou o diff, rodou análise e testes e tomou as decisões finais.
- **DeepSeek Flash** foi o implementador delegado, executado pelo **OpenCode**. Implementou telas Flutter, lógica em Dart, integração com Firebase, CRUD e testes.
- Cada etapa tem um prompt independente em [`prompts/`](prompts/), com contexto, objetivo, arquivos permitidos, restrições, critérios de aceitação e verificações esperadas.

O comando de delegação usado foi:

```bash
opencode run --model deepseek/deepseek-flash --agent build "TASK"
```

Etapas registradas em [`prompts/`](prompts/):

| Etapa | Prompt |
|---|---|
| 1. Fundação do app (tema, navegação e estrutura) | [`etapa-1-fundacao.md`](prompts/etapa-1-fundacao.md) |
| 2. Modelos de dados e conversão para o Firestore | [`etapa-2-modelos.md`](prompts/etapa-2-modelos.md) |
| 3a. Autenticação com e-mail/senha e Google | [`etapa-3a-autenticacao.md`](prompts/etapa-3a-autenticacao.md) |
| 3b. Perfil do usuário e configuração inicial | [`etapa-3b-perfil.md`](prompts/etapa-3b-perfil.md) |
| 4a. CRUD do registro diário de consumo | [`etapa-4a-registro-diario.md`](prompts/etapa-4a-registro-diario.md) |
| 4b. CRUD de recaídas e sugestão a partir do registro diário | [`etapa-4b-recaidas.md`](prompts/etapa-4b-recaidas.md) |
| 5. Dashboard de progresso | [`etapa-5-dashboard.md`](prompts/etapa-5-dashboard.md) |
| 6. Identidade visual "Amanhecer" nas telas | [`etapa-6-polimento-telas.md`](prompts/etapa-6-polimento-telas.md) |
| 6b. Tela de configurações com seletor de aparência | [`etapa-6b-configuracoes.md`](prompts/etapa-6b-configuracoes.md) |
| 7a. Dados e lógica do assistente com Gemini | [`etapa-7a-logica-assistente.md`](prompts/etapa-7a-logica-assistente.md) |
| 7b. Telas do assistente | [`etapa-7b-tela-chat.md`](prompts/etapa-7b-tela-chat.md) |
| 8a. Lógica das conquistas | [`etapa-8a-logica-conquistas.md`](prompts/etapa-8a-logica-conquistas.md) |
| 8b. Aba de conquistas com medalhas desenhadas | [`etapa-8b-tela-conquistas.md`](prompts/etapa-8b-tela-conquistas.md) |
| 9. README e roteiro da apresentação | [`etapa-9-readme-apresentacao.md`](prompts/etapa-9-readme-apresentacao.md) |

## Limitações conhecidas

- O App Check pelo reCAPTCHA Enterprise no Android está em Preview.
- O emulador Android é recusado pelo reCAPTCHA (`403 App attestation failed`); nele, use o build de debug com o token de debug registrado. O APK de release com enforcement ligado foi validado em um celular real (Xiaomi 12T Pro, Android 14).
- O plano gratuito do Gemini tem cota limitada e o conteúdo pode ser revisado pelo Google. O app envia somente números de progresso, resumo e mensagens, e o chat avisa para não compartilhar dados pessoais.
- O assistente não recebe o histórico completo: usa o resumo da conversa e as últimas 12 mensagens.
- A Web foi testada apenas em desenvolvimento. Os alvos configurados no Firebase são Android e Web; iOS, macOS, Windows e Linux não estão configurados neste projeto.
