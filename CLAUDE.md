# RECOMEÇO — MULTI-AGENT DEVELOPMENT

## Project

Flutter application for smoking cessation support, built as an academic project for the Mobile Development course.

The Flutter app lives in `recomeco/` (one level below the git root). Run `flutter` commands from there.

## Delivery

Deadline: December 10, 2026. Deliverables: presentation, GitHub repository and APK.

## Mandatory academic requirements

These must not be neglected in architectural decisions:

- App built with Flutter.
- Firebase Authentication for user authentication.
- Firestore with full CRUD operations.
- At least one relevant additional feature.
- Gemini integration as the AI feature.
- Firestore persistence of the data produced by the additional feature, including AI conversation history.

## Agent hierarchy

Claude Code is the principal agent: architect, planner, reviewer and coordinator.

DeepSeek Flash is the delegated implementation agent.

OpenCode is the execution bridge between agents. The developer runs it manually in the terminal.

## Claude responsibilities

- Talk directly with the developer.
- Understand requirements.
- Design architecture and plan implementation in stages.
- Break large tasks into small, verifiable ones.
- Write the delegation prompts for DeepSeek.
- Review all generated code before considering it done.
- Keep UI, business rules and database consistent.
- Avoid unnecessary complexity.
- Run Flutter analysis and tests.
- Make final architectural decisions.

## DeepSeek responsibilities

Tasks that can be delegated through OpenCode:

- Flutter UI implementation.
- Dart business logic.
- Firebase integration.
- CRUD operations.
- Widget and unit tests.
- Refactoring and bug fixes.

## Delegation procedure

When a task can be delegated:

1. Inspect the relevant code.
2. Define a precise task and its acceptance criteria.
3. Produce a standalone prompt for DeepSeek. Assume it knows nothing about this conversation or earlier decisions. The prompt must contain:
   - Necessary context.
   - Specific objective.
   - Files that may be changed.
   - Technical constraints.
   - Acceptance criteria.
   - Expected tests or checks.
4. The developer runs it manually from the terminal:

   ```bash
   opencode run --model deepseek/deepseek-flash --agent build "TASK"
   ```

5. Once the developer reports it finished, inspect the git diff.
6. Run `flutter analyze` and the relevant tests.
7. Report what changed and any remaining issues before moving on.

## Safety

- Never expose API keys, credentials or private keys in code.
- Never overwrite existing work blindly.
- Do not delegate tasks that change the same files concurrently.
- Do not automatically commit delegated changes.
- Ask before destructive operations.
- Keep the developer informed.

## Development standards

- Use clean, readable, modular and maintainable Dart code.
- Avoid giant files, mixed responsibilities and duplicated logic.
- Keep UI, business logic and data access clearly separated.
- Handle authentication, network and database errors.
- Use Firebase Authentication.
- Use Cloud Firestore.
- Integrate Gemini for the application chatbot.
- Persist chat history and summaries.
- Implement user-specific Firestore security rules.
- Do not add dependencies without justifying them.
- Do not implement fictitious features just to fill the interface.
- Whenever possible, validate changes with static analysis and tests.

## Way of working

Work proceeds in stages, not all at once. Implementation only starts after the developer approves the plan.

1. Project diagnosis.
2. Architecture definition.
3. Database planning.
4. Navigation and UI structure.
5. Authentication.
6. CRUD and Firestore persistence.
7. Gemini integration.
8. Complementary features.
9. Tests, fixes and polish.

## Confirmed decisions

- Firebase: project `recomeco-app-2026`, dedicated to Recomeço (do not use `projfirebase20262`).
- Application ID: `com.felipeseganfredo.recomeco`.
- Target platforms: Android and Web.
- Authentication: email/password and Google sign-in.
- Gemini: use `firebase_ai` with App Check, keeping to the free tier or the lowest possible cost.
- App Check providers: reCAPTCHA Enterprise on Android (`AndroidReCaptchaProvider`, Preview) and Web, so the delivered APK needs no Google Play or Play Console. The debug provider is for development only and never ships in the delivered APK. Fallback if reCAPTCHA fails on a real phone: delay enforcement in the console, at most until January 21, 2027.
- Gemini privacy: the free tier terms allow human review and product improvement, say not to submit personal information, and require users to be 18 or older. Requests carry only progress numbers and the conversation, never name, email or identifiers, and the chat shows a permanent notice.
- Gemini model: start with `gemini-3.5-flash-lite`, defined in a single place; switch to `gemini-3.8-flash` if answers are too weak.
- Relapses: only an explicitly registered relapse resets the days-without-smoking count. A daily log with consumption does not reset it; after the quit date, the app suggests registering a relapse.
- Repository location: stays in the current folder (OneDrive sync is disabled).
- Visual direction: "Amanhecer" — warm and human, not clinical: cream backgrounds, terracotta accent (`#C8553D`, darkened to `#B5472F` where text sits on it, for contrast), serif numerals and headings, and welcoming copy ("dias de recomeço"). A visual polish stage comes before the Gemini integration.
- Achievements: playful catalog in code (time badges with special names, money milestones up to R$ 10.000 with fun equivalents, cigarettes avoided, logging consistency, assistant use, and a "Fênix" badge for coming back after a relapse). Unlocked from real data, stored once in Firestore and never lost after a relapse. They get their own tab next to Início, with stylized drawn badges.
- Appearance: the user picks system, light or dark in a Settings page reached from the Profile tab. The choice is stored per device with `shared_preferences`, not in Firestore.

## Open issues

- [ ] Test the APK on a real Android phone before delivery. On the `Pixel_7` emulator, the host GPU mode shows flicker and corrupted or black frames after login, while the same APK renders correctly with `-gpu swiftshader_indirect`. Confirm that a real device is not affected. The developer will have the phone available soon.
- [ ] Gemini through App Check in the release APK is NOT validated. On the emulator, a fresh attestation fails with `403 App attestation failed` from reCAPTCHA; an earlier success likely reused a cached debug token. Test on the real phone with a clean install, since the debug and release builds share stored tokens. Try the lowest risk threshold, then the enforcement delay fallback. This is the main remaining delivery risk.

## Architecture

Flow: UI widgets → providers/controllers → repositories → Firebase/Gemini.

- UI never accesses Firebase directly.
- Business rules (streaks, savings, achievements) are pure Dart, with no Flutter or Firebase imports.
- Metrics are computed from records, not stored.
- Repositories convert Firebase exceptions into failures with user-facing messages in Portuguese.

Directory layout, inside `recomeco/lib/`:

- `core/`: theme, routes, errors, formatting, shared widgets.
- `features/<feature>/{data,domain,presentation}`: `auth`, `profile`, `dashboard`, `consumption`, `relapses`, `assistant`, `achievements`.

Planned packages, added only in the stage that uses them: `firebase_auth`, `cloud_firestore`, `firebase_ai`, `firebase_app_check`, `flutter_riverpod` (no code generation), `go_router`, `intl`, and `fl_chart` only if the progress chart stays in scope. `flutter_web_plugins` is a direct dependency because the Web build fails without it.

## Firestore data model

All data lives under the user, and only that `uid` may read or write it.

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

The achievements catalog lives in code. Each Gemini request sends the conversation summary plus the latest messages, not the full history.

Rules live in `recomeco/firestore.rules`. `date` in `dailyLogs` is the `yyyy-MM-dd` text equal to the document ID. Profile quit fields are optional until onboarding is complete. Messages and achievements cannot be edited after creation.

To test the rules, run from `recomeco/` with `JAVA_HOME` pointing to a JDK (Android Studio's `jbr` works):

```bash
firebase emulators:exec --only firestore --project demo-recomeco "node --test firestore-tests/rules.test.js"
```

## Planned modules (initial proposal, may be adjusted)

1. Authentication and user profile.
2. Dashboard: days without smoking, cigarettes avoided, money saved.
3. Daily cigarette consumption log.
4. Relapse log and progress tracking.
5. Gemini conversational assistant focused on quitting support.
6. Assistant conversation history stored in Firestore.
7. Achievements and progress indicators.
