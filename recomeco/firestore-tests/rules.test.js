import { after, before, beforeEach, describe, it } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  increment,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

const ALICE = 'alice';
const BOB = 'bob';

let env;
let aliceDb;
let bobDb;
let anonymousDb;

const profile = (overrides = {}) => ({
  displayName: 'Alice',
  email: 'alice@example.com',
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

const dailyLog = (overrides = {}) => ({
  date: '2026-11-06',
  cigarettesSmoked: 3,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

const relapse = (overrides = {}) => ({
  occurredAt: Timestamp.fromDate(new Date('2026-11-01T12:00:00Z')),
  cigarettesSmoked: 2,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

const conversation = (overrides = {}) => ({
  title: 'Nova conversa',
  summary: '',
  messageCount: 0,
  createdAt: serverTimestamp(),
  lastMessageAt: serverTimestamp(),
  ...overrides,
});

const message = (overrides = {}) => ({
  role: 'user',
  text: 'Estou com vontade de fumar.',
  createdAt: serverTimestamp(),
  ...overrides,
});

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-recomeco',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
  aliceDb = env.authenticatedContext(ALICE).firestore();
  bobDb = env.authenticatedContext(BOB).firestore();
  anonymousDb = env.unauthenticatedContext().firestore();
});

beforeEach(() => env.clearFirestore());

after(() => env.cleanup());

describe('isolamento entre usuarios', () => {
  it('o dono le e escreve o proprio perfil', async () => {
    const ref = doc(aliceDb, `users/${ALICE}`);
    await assertSucceeds(setDoc(ref, profile()));
    await assertSucceeds(getDoc(ref));
    await assertSucceeds(deleteDoc(ref));
  });

  it('outro usuario nao acessa nenhum dado', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await setDoc(doc(db, `users/${ALICE}`), { displayName: 'Alice' });
      await setDoc(doc(db, `users/${ALICE}/dailyLogs/2026-11-06`), { date: '2026-11-06' });
      await setDoc(doc(db, `users/${ALICE}/relapses/r1`), { cigarettesSmoked: 1 });
      await setDoc(doc(db, `users/${ALICE}/conversations/c1`), { title: 'x' });
      await setDoc(doc(db, `users/${ALICE}/conversations/c1/messages/m1`), { text: 'x' });
      await setDoc(doc(db, `users/${ALICE}/achievements/a1`), { unlockedAt: new Date() });
    });

    for (const path of [
      `users/${ALICE}`,
      `users/${ALICE}/dailyLogs/2026-11-06`,
      `users/${ALICE}/relapses/r1`,
      `users/${ALICE}/conversations/c1`,
      `users/${ALICE}/conversations/c1/messages/m1`,
      `users/${ALICE}/achievements/a1`,
    ]) {
      await assertFails(getDoc(doc(bobDb, path)));
      await assertFails(deleteDoc(doc(bobDb, path)));
      await assertFails(getDoc(doc(anonymousDb, path)));
    }
  });

  it('outro usuario nao cria dados no perfil alheio', async () => {
    await assertFails(setDoc(doc(bobDb, `users/${ALICE}`), profile()));
    await assertFails(
      setDoc(doc(bobDb, `users/${ALICE}/dailyLogs/2026-11-06`), dailyLog()),
    );
  });

  it('colecoes fora do modelo sao negadas', async () => {
    await assertFails(setDoc(doc(aliceDb, 'outros/x'), { a: 1 }));
    await assertFails(setDoc(doc(aliceDb, `users/${ALICE}/outros/x`), { a: 1 }));
  });
});

describe('perfil', () => {
  const ref = () => doc(aliceDb, `users/${ALICE}`);

  it('aceita perfil completo', async () => {
    await assertSucceeds(
      setDoc(
        ref(),
        profile({
          quitDate: Timestamp.now(),
          cigarettesPerDay: 20,
          cigarettesPerPack: 20,
          pricePerPack: 12.5,
        }),
      ),
    );
  });

  it('rejeita campos desconhecidos e valores invalidos', async () => {
    await assertFails(setDoc(ref(), profile({ admin: true })));
    await assertFails(setDoc(ref(), profile({ displayName: '' })));
    await assertFails(setDoc(ref(), profile({ cigarettesPerDay: 0 })));
    await assertFails(setDoc(ref(), profile({ pricePerPack: -1 })));
    await assertFails(setDoc(ref(), profile({ createdAt: Timestamp.now() })));
  });

  it('atualiza preservando createdAt', async () => {
    await setDoc(ref(), profile());
    await assertSucceeds(
      updateDoc(ref(), { cigarettesPerDay: 15, updatedAt: serverTimestamp() }),
    );
    await assertFails(updateDoc(ref(), { createdAt: serverTimestamp() }));
    await assertFails(updateDoc(ref(), { cigarettesPerDay: 10 }));
  });
});

describe('registro diario', () => {
  const ref = (id = '2026-11-06') => doc(aliceDb, `users/${ALICE}/dailyLogs/${id}`);

  it('faz o CRUD completo', async () => {
    await assertSucceeds(setDoc(ref(), dailyLog({ cravingLevel: 3, note: 'Dia dificil' })));
    await assertSucceeds(getDoc(ref()));
    await assertSucceeds(
      updateDoc(ref(), { cigarettesSmoked: 0, updatedAt: serverTimestamp() }),
    );
    await assertSucceeds(deleteDoc(ref()));
  });

  it('permite remover campos opcionais ao atualizar', async () => {
    await setDoc(ref(), dailyLog({ cravingLevel: 3, note: 'Dia dificil' }));
    await assertSucceeds(
      updateDoc(ref(), {
        cravingLevel: deleteField(),
        note: deleteField(),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it('nao recria um registro existente com set', async () => {
    await setDoc(ref(), dailyLog());
    await assertFails(setDoc(ref(), dailyLog()));
  });

  it('exige que o id e o campo date coincidam', async () => {
    await assertFails(setDoc(ref(), dailyLog({ date: '2026-11-07' })));
    await assertFails(setDoc(ref('hoje'), dailyLog({ date: 'hoje' })));
  });

  it('rejeita valores invalidos', async () => {
    await assertFails(setDoc(ref(), dailyLog({ cigarettesSmoked: -1 })));
    await assertFails(setDoc(ref(), dailyLog({ cigarettesSmoked: 2.5 })));
    await assertFails(setDoc(ref(), dailyLog({ cravingLevel: 6 })));
    await assertFails(setDoc(ref(), dailyLog({ note: 'x'.repeat(501) })));
  });
});

describe('recaidas', () => {
  const ref = () => doc(aliceDb, `users/${ALICE}/relapses/r1`);

  it('faz o CRUD completo', async () => {
    await assertSucceeds(setDoc(ref(), relapse({ trigger: 'Estresse' })));
    await assertSucceeds(getDoc(ref()));
    await assertSucceeds(
      updateDoc(ref(), { cigarettesSmoked: 4, updatedAt: serverTimestamp() }),
    );
    await assertSucceeds(deleteDoc(ref()));
  });

  it('rejeita valores invalidos', async () => {
    await assertFails(setDoc(ref(), relapse({ cigarettesSmoked: 0 })));
    await assertFails(setDoc(ref(), relapse({ occurredAt: 'ontem' })));
  });
});

describe('conversas e mensagens', () => {
  const convRef = () => doc(aliceDb, `users/${ALICE}/conversations/c1`);
  const msgRef = () => doc(aliceDb, `users/${ALICE}/conversations/c1/messages/m1`);

  it('cria, atualiza e exclui conversa', async () => {
    await assertSucceeds(setDoc(convRef(), conversation()));
    await assertSucceeds(
      updateDoc(convRef(), {
        summary: 'Resumo da conversa',
        messageCount: 2,
        lastMessageAt: serverTimestamp(),
      }),
    );
    await assertFails(updateDoc(convRef(), { createdAt: serverTimestamp() }));
    await assertSucceeds(deleteDoc(convRef()));
  });

  it('grava a mensagem e atualiza a conversa no mesmo lote', async () => {
    await setDoc(convRef(), conversation());
    const batch = writeBatch(aliceDb);
    batch.set(msgRef(), message());
    batch.update(convRef(), {
      messageCount: increment(1),
      lastMessageAt: serverTimestamp(),
    });
    await assertSucceeds(batch.commit());
  });

  it('aceita mensagens do usuario e do modelo', async () => {
    await assertSucceeds(setDoc(msgRef(), message()));
    await assertSucceeds(
      setDoc(doc(aliceDb, `users/${ALICE}/conversations/c1/messages/m2`), message({ role: 'model' })),
    );
  });

  it('rejeita papel desconhecido e texto vazio', async () => {
    await assertFails(setDoc(msgRef(), message({ role: 'system' })));
    await assertFails(setDoc(msgRef(), message({ text: '' })));
  });

  it('mensagens nao podem ser editadas', async () => {
    await setDoc(msgRef(), message());
    await assertFails(updateDoc(msgRef(), { text: 'alterado' }));
    await assertSucceeds(deleteDoc(msgRef()));
  });
});

describe('conquistas', () => {
  const ref = () => doc(aliceDb, `users/${ALICE}/achievements/primeiro_dia`);

  it('desbloqueia uma unica vez, sem edicao', async () => {
    await assertSucceeds(setDoc(ref(), { unlockedAt: serverTimestamp() }));
    await assertFails(updateDoc(ref(), { unlockedAt: serverTimestamp() }));
  });

  it('rejeita data manual e campos extras', async () => {
    await assertFails(setDoc(ref(), { unlockedAt: Timestamp.now() }));
    await assertFails(setDoc(ref(), { unlockedAt: serverTimestamp(), extra: 1 }));
  });
});
