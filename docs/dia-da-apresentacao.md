# Recomeço — guia do dia da apresentação

Folha única para o dia 10/12/2026. O roteiro completo dos slides, da demo e das perguntas está em [`apresentacao.md`](apresentacao.md); a documentação técnica está no [`README`](../README.md).

## 1. Teste geral de saúde (10/12/2026)

Rodado no commit `7b2e423`, o mesmo da tag `v1.0.0`.

| Verificação | Resultado |
|---|---|
| `flutter analyze` | Sem nenhum problema |
| `flutter test` | 377 testes passando, em 40 arquivos |
| Regras do Firestore no emulador | 21 testes passando |
| `flutter build web --release` | Compila sem erros; abre a tela de login sem erros no console |
| APK de release | Assinado com a chave própria (`CN=Recomeco`), 58,3 MB, versão 1.0.0+1. Nenhum código mudou depois do build |
| Celular real (Xiaomi 12T Pro, Android 14) | Login, CRUD, Gemini com App Check em enforcement e sem flicker, validados antes |

## 2. Números para citar

- **8 funcionalidades:** autenticação, perfil, dashboard, registro diário, recaídas, assistente, conquistas e aparência.
- **6 coleções no Firestore**, todas sob `users/{uid}`.
- **CRUD completo** no registro diário e nas recaídas.
- **25 conquistas** em 6 categorias, com a medalha Fênix para quem volta depois de uma recaída.
- **377 testes automatizados** e mais 21 testes das regras de segurança.
- **Cerca de 8 mil linhas** de Dart em `lib/`.
- **15 etapas** planejadas e revisadas, cada uma com um prompt em `prompts/`.
- **Modelo:** `gemini-3.5-flash-lite`, com o resumo da conversa e as últimas 12 mensagens; nada de nome, e-mail ou ID.

## 3. Checklist antes de entrar na sala

**Celular**
- [ ] APK `v1.0.0` instalado, bateria acima de 50%, modo Não perturbe ligado.
- [ ] Internet testada no local (Wi-Fi da faculdade ou 4G de reserva).
- [ ] Conta de demonstração logada, com a configuração inicial feita e alguns dias de registros.
- [ ] Uma conversa antiga salva no assistente, como reserva.
- [ ] Mensagem enviada ao assistente uns 10 minutos antes, para confirmar que o Gemini responde hoje.
- [ ] Espelhamento de tela testado no projetor, por exemplo com o `scrcpy` ou um cabo.

**Computador**
- [ ] Slides abertos.
- [ ] Console do Firebase aberto em `Firestore > users`, com a conta de demonstração encontrada.
- [ ] Repositório do GitHub e a Release `v1.0.0` abertos em outra aba.
- [ ] Vídeo de reserva da demo no computador, que funciona sem internet.
- [ ] Editor aberto em `firestore.rules` e `assistant_instructions.dart`, para o caso de perguntas.

**Entrega**
- [ ] A Release `v1.0.0` com o APK está publicada no GitHub.
- [ ] O professor tem acesso ao repositório: colaborador adicionado ou repositório público.

## 4. Demo em uma frase por passo

1. Login com e-mail e senha.
2. Início: dias de recomeço, cigarros evitados, economia e gráfico de 7 dias.
3. Registros: criar um dia com cigarros, aceitar a sugestão "Registrar como recaída?" e salvar.
4. Editar o registro criado; mostrar que dá para excluir, sem excluir.
5. Aba Recaídas: mostrar a recaída nova.
6. Assistente: nova conversa e a pergunta "Estou com vontade de fumar depois do almoço. O que posso fazer?". Apontar o aviso fixo.
7. Voltar à lista e reabrir a conversa: o histórico está salvo.
8. Conquistas: progresso, categorias e a Fênix.
9. Perfil > Configurações > Aparência: escuro, claro, sistema.
10. Console do Firestore: os mesmos dados em `users/{uid}`.

## 5. Se algo der errado

| Problema | O que fazer |
|---|---|
| Sem internet | Vídeo de reserva e os testes rodando offline (`flutter test`) |
| Gemini sem responder | Abrir a conversa antiga salva e mostrar a mensagem de erro amigável e o "Tentar novamente" |
| Login falhando | Vídeo de reserva; mostrar o código de `features/auth` |
| Celular não espelha | Demo no navegador com `flutter run -d chrome`; o token de debug do Chrome está registrado |
| Pergunta difícil | "Isso está nas limitações conhecidas do README", se estiver mesmo; senão, ser honesto |

## 6. Três frases para fechar

- "Recaída não apaga o progresso: só uma recaída registrada zera a contagem, e as conquistas ficam."
- "O Gemini recebe números de progresso e a conversa, nunca nome, e-mail ou identificador."
- "Cada linha gerada por IA passou por revisão, análise estática e testes antes de entrar."

## 7. Depois da apresentação

- Apagar os tokens de debug do App Check (emulador, navegador do Claude, CLI e Chrome).
- Guardar o backup do keystore e do `key.properties` fora do computador.
- Se o app virar produto: exclusão de conta, política de privacidade e plano pago do Gemini antes de qualquer usuário real.
