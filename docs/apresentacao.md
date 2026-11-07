# Apresentação do Recomeço

Roteiro para 12 a 15 minutos, em português do Brasil. A divisão sugerida é de cerca de 10 minutos de slides e 4 a 5 minutos de demonstração ao vivo.

## Roteiro de slides

### Slide 1 — O problema (45 s)

- Parar de fumar é um processo com recaídas, não uma linha reta.
- A recaída costuma ser vivida como fracasso, e isso afasta a pessoa do cuidado.
- Falta acompanhamento acessível entre uma consulta e outra.
- Muitos apps de saúde parecem clínicos e cobram perfeição.

### Slide 2 — A proposta (45 s)

- O Recomeço é um app de apoio diário para quem está parando de fumar.
- Mede progresso real: dias de recomeço, cigarros evitados e economia.
- Recaída não apaga conquistas; o app convida a recomeçar.
- O assistente tem limites claros e não substitui um profissional de saúde.
- Feito para Android e Web, em português do Brasil.

### Slide 3 — Funcionalidades (1 min)

- Login com e-mail e senha, login com Google e recuperação de senha.
- Configuração inicial e perfil: data de parada, consumo e preço do maço.
- Dashboard, registro diário e recaídas com criação, edição e exclusão.
- Assistente com histórico de conversas e conquistas em aba própria.
- Aparência: sistema, claro e escuro.

### Slide 4 — Arquitetura (1 min)

- Fluxo: telas → providers/controllers → repositórios → Firebase/Gemini.
- As telas não acessam Firebase nem Gemini; os providers fazem a ponte com os repositórios.
- `domain/` é Dart puro: regras de negócio sem Flutter nem Firebase.
- Uma pasta por funcionalidade, com `data`, `domain` e `presentation`.
- Métricas e conquistas são calculadas a partir dos registros, não duplicadas no banco.

### Slide 5 — Firebase: Auth, Firestore e regras (1 min)

- Firebase Authentication para e-mail/senha e Google.
- Firestore com tudo sob `users/{uid}`: perfil, diário, recaídas, conversas, mensagens e conquistas.
- CRUD completo no diário e nas recaídas.
- Regras: cada usuário só acessa os próprios dados e os campos são validados.
- Mensagens e conquistas não podem ser editadas depois de criadas.

### Slide 6 — Gemini: fluxo, privacidade e segurança (1 min)

- Firebase AI Logic com o modelo `gemini-3.5-flash-lite`.
- App Check com reCAPTCHA Enterprise antes das chamadas.
- O app envia apenas números de progresso, resumo e últimas 12 mensagens.
- Resumo gerado a cada 10 mensagens, para manter contexto sem enviar o histórico inteiro.
- Sem diagnóstico nem remédios; CVV 188 e SAMU 192; aviso fixo; uso para maiores de 18 anos.

### Slide 7 — Conquistas (45 s)

- 25 medalhas em 6 categorias: tempo, dinheiro, cigarros evitados, constância, apoio e recomeço.
- São desbloqueadas por dados reais, não por um botão de teste.
- Ficam salvas no Firestore e não são perdidas depois de uma recaída.
- A medalha Fênix reconhece quem voltou depois de uma recaída.
- Medalhas desenhadas no app e celebração ao desbloquear.

### Slide 8 — Identidade visual "Amanhecer" (45 s)

- Direção quente e humana, não clínica.
- Fundo creme e terracota `#C8553D`; `#B5472F` onde o texto precisa de contraste.
- Fraunces nos números e títulos; Inter no corpo.
- Copy acolhedora: "dias de recomeço", sem cobrança.
- Tema claro e escuro com a mesma identidade.

### Slide 9 — Processo com agentes (45 s)

- Claude Code como arquiteto, planejador e revisor.
- DeepSeek Flash como implementador, executado pelo OpenCode.
- Cada etapa com um prompt independente em `prompts/`.
- Critérios de aceitação e testes definidos antes da implementação.
- Revisão do diff, análise estática e testes a cada etapa.

### Slide 10 — Testes e qualidade (45 s)

- 40 arquivos de teste em `test/`, entre unidade, widget e fluxo.
- Fakes de Auth, Firestore e Gemini: os testes não chamam serviços reais.
- Regras do Firestore testadas no emulador com `node --test`.
- `flutter analyze` e `flutter test` fazem parte da entrega de cada etapa.
- APK de release validado em celular real, sem o flicker do emulador.

### Slide 11 — Desafios e aprendizados (1 min)

- App Check/reCAPTCHA: o emulador é recusado; o celular real passa.
- GPU do emulador: flicker e quadros pretos que não aparecem no celular.
- Plano gratuito do Gemini: cota e revisão humana transformaram privacidade em requisito de projeto.
- Código gerado por IA precisa de revisão, análise e testes.
- Aprendizado: arquitetura e critérios claros valem mais do que prompts grandes.

### Slide 12 — Encerramento (30 s)

- O Recomeço cobre o fluxo completo: autenticação, registros, assistente e conquistas.
- Privacidade e segurança foram decididas desde o início.
- Limitações conhecidas estão documentadas no README.
- Demonstração ao vivo.
- Perguntas.

## Roteiro da demonstração ao vivo

Tempo sugerido: cerca de 4 min 40 s. Use o APK de release em um celular real com internet e uma conta de teste já configurada. Antes de começar, deixe o console do Firebase aberto em outra aba e tenha uma conversa antiga salva como reserva.

1. **Login (20 s).** Abra o app e mostre a tela de login. Entre com e-mail e senha. Mencione que também há login com Google, criação de conta e recuperação de senha.
2. **Dashboard (30 s).** Na aba Início, mostre os dias de recomeço, a data desde quando a contagem corre, os cigarros evitados, a economia e o gráfico dos últimos 7 dias. Explique que dias sem registro contam como dias sem cigarros e que as métricas são calculadas a partir dos registros.
3. **Criar registro e registrar recaída pela sugestão (70 s).** Vá em Registros > Diário > Registrar. Escolha uma data posterior à data de parada e ainda sem recaída registrada, informe alguns cigarros, uma vontade de 1 a 5 e uma observação. Salve. Quando aparecer "Registrar como recaída?", explique a diferença entre um dia com cigarros e uma recaída explícita e toque em "Registrar recaída". No formulário "Nova recaída", complete o gatilho e a observação e salve.
4. **Editar o registro diário (25 s).** Volte ao Diário, toque no registro criado, mostre a tela "Editar registro", altere a vontade ou a observação e salve. Mostre que existe "Excluir registro", mas não exclua durante a apresentação.
5. **Aba Recaídas (15 s).** Abra a aba Recaídas e mostre a recaída criada. Toque nela para mostrar "Editar recaída" e mencione a exclusão.
6. **Conversar com o assistente (40 s).** Abra a aba Assistente, toque em "Nova conversa" e envie uma pergunta curta, por exemplo: "Estou com vontade de fumar depois do almoço. O que posso fazer?". Mostre a resposta e o aviso fixo no topo do chat, com os limites, o CVV 188, o SAMU 192 e a indicação de 18+.
7. **Mostrar o histórico (10 s).** Volte para a lista de conversas. Mostre a conversa criada e abra novamente para provar que as mensagens ficaram salvas. Mencione que a exclusão é feita com toque longo, mas não exclua.
8. **Abrir as conquistas (20 s).** Vá na aba Conquistas. Mostre o total de desbloqueadas, as categorias e as barras de progresso. Aponte a Fênix e explique que ela é desbloqueada ao recomeçar depois de uma recaída.
9. **Trocar o tema (20 s).** Vá em Perfil > ícone de configurações > Aparência. Troque para Escuro, depois Claro e volte para Sistema. Explique que a escolha fica salva por aparelho com `shared_preferences`.
10. **Mostrar os dados no console do Firestore (30 s).** Abra o console do Firebase, entre em Firestore e mostre `users/{uid}` com o perfil, `dailyLogs/{data}`, `relapses/{id}`, `conversations/{id}` com a subcoleção `messages` e `achievements/{achievementId}`. Se houver tempo, abra a aba de regras e mostre que o acesso é por `uid`.

## Desafios e aprendizados reais

### App Check e reCAPTCHA no Android

O App Check pelo reCAPTCHA Enterprise está em Preview no Android. No emulador, a atestação nova falha com `403 App attestation failed`, como a documentação prevê; por isso o emulador precisa do build de debug com o token de debug registrado. No celular real, o APK de release funcionou com o enforcement ligado, limiar de risco no padrão 0,5 e token novo depois de limpar os dados do app.

**Aprendizado:** atestação depende do ambiente. O mesmo código passa no celular e falha no emulador, e a equipe precisa saber distinguir falha de configuração de limitação do ambiente.

### GPU do emulador

O emulador apresentou flicker e quadros pretos por causa do modo de GPU do computador. No Xiaomi 12T Pro (Android 14), o mesmo APK de release rodou sem esse problema.

**Aprendizado:** nem todo defeito visual é bug do app; vale testar em hardware real antes de mexer na interface.

### Privacidade no plano gratuito do Gemini

Os termos do plano gratuito permitem revisão humana e melhoria do produto, pedem que nenhuma informação pessoal seja enviada e exigem usuários maiores de 18 anos. Isso mudou o desenho do assistente: ele recebe apenas números de progresso, o resumo e as mensagens; o app não acrescenta nome, e-mail nem identificador. O aviso fixo no chat explica o processamento, a revisão e os limites, e pede que a pessoa não escreva dados pessoais.

**Aprendizado:** uma restrição de termos de uso pode virar requisito de arquitetura e de interface.

### Revisão do código gerado por IA

O processo foi feito com o Claude Code planejando, escrevendo prompts e revisando, e o DeepSeek Flash implementando pelo OpenCode. Cada etapa teve critérios de aceitação e testes. O código gerado foi revisado no diff, com `flutter analyze` e testes antes de avançar.

**Aprendizado:** IA acelera a implementação, mas não substitui revisão. Sem arquitetura e critérios claros, o ganho de velocidade vira dívida técnica.

### Contexto e custo do assistente

Enviar o histórico inteiro ao Gemini aumentaria custo e exposição de dados. A solução foi enviar as últimas 12 mensagens e manter um resumo gerado a cada 10 mensagens. Se a resposta falha, a mensagem do usuário continua salva e a tela oferece "Tentar novamente" sem duplicar o texto.

**Aprendizado:** janela de contexto é uma decisão de produto, de privacidade e de custo ao mesmo tempo.

### Regras do Firestore e testes

As regras validam dono, campos, tipos, intervalos, timestamps e a imutabilidade de mensagens e conquistas. Testá-las exigiu emulador, JDK e Node.js, além do ID de projeto de demonstração `demo-recomeco`, que o emulador usa sem tocar no banco real.

**Aprendizado:** segurança de banco não se testa só pela interface; as regras precisam de testes próprios.

## Plano B para a demonstração

- **Sem internet:** mostre um vídeo gravado da demonstração com antecedência e use os testes para provar os fluxos. `flutter test` roda os fluxos com repositórios e gateway falsos, sem Firebase nem Gemini. `flutter analyze` também funciona offline depois que as dependências estão instaladas.
- **Gemini fora do ar ou com cota estourada:** abra uma conversa antiga já salva no Firestore, mostre o histórico e a mensagem de erro amigável. Explique que a mensagem do usuário não é perdida e que "Tentar novamente" refaz a chamada sem duplicar o texto. Mostre o aviso fixo e as instruções do assistente no código.
- **Console do Firebase indisponível:** mostre o modelo de dados e o arquivo `firestore.rules` no editor. Se o ambiente local tiver JDK e as dependências Node instaladas, rode o teste das regras no emulador com `firebase emulators:exec`.
- **Login ou Firestore indisponível:** use o vídeo gravado e os testes de fluxo. Não tente criar dados fictícios no palco.
- **APK com problema:** mostre o app no build de debug do emulador com o token registrado, ou use o vídeo gravado. Deixe claro o que é limitação do ambiente e o que é limitação do app.

## Perguntas prováveis da banca

**1. Por que Flutter?**
Porque permite um só código para Android e Web, com boa produtividade e um ecossistema maduro para Firebase. O projeto foi pensado para Android e Web desde o começo.

**2. Como vocês garantem que um usuário não vê os dados de outro?**
Tudo fica em `users/{uid}` e as regras do Firestore exigem que o `uid` autenticado seja o dono do documento. As telas não acessam o banco diretamente; os providers injetam os repositórios.

**3. O assistente substitui um médico?**
Não. Ele não diagnostica, não prescreve e não indica medicamentos. Em crise, orienta o CVV 188; em emergência médica, o SAMU 192. O aviso fixo no chat e as instruções do modelo deixam isso explícito.

**4. O que conta como recaída? Um dia com cigarro zera a contagem?**
Só uma recaída registrada explicitamente reinicia a contagem. Um registro diário com cigarros não reinicia sozinho; o app sugere registrar a recaída, mas a decisão é da pessoa.

**5. Como o Gemini é chamado sem expor uma chave de API?**
Pelo Firebase AI Logic, com App Check. O app não carrega chave de API do Gemini; a atestação e o projeto Firebase controlam o acesso.

**6. O que impede o assistente de inventar respostas?**
Não há garantia total. Usamos instrução de sistema com papel, tom e limites, resumo factual, envio apenas das últimas mensagens e um aviso claro. O assistente não é usado para decisões clínicas.

**7. Como o projeto foi testado?**
Com 40 arquivos de teste de unidade, widget e fluxo, usando fakes de Auth, Firestore e Gemini. As regras do Firestore são testadas no emulador. Cada etapa passou por `flutter analyze` e `flutter test`, e o APK de release foi validado em celular real.

**8. Quais são as limitações e os próximos passos?**
O App Check pelo reCAPTCHA Enterprise está em Preview no Android; o emulador é recusado e exige o build de debug. O Gemini tem cota gratuita limitada e conteúdo que pode ser revisado. A Web foi testada só em desenvolvimento. Como próximos passos, dá para ampliar a cobertura de testes, melhorar a acessibilidade e evoluir o assistente com mais personalização, sempre com revisão humana.
