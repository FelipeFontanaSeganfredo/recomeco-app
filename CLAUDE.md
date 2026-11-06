# RECOMEÇO — MULTI-AGENT DEVELOPMENT

## Project

Flutter application for smoking cessation support, built as an academic project for the Mobile Development course.

The Flutter app lives in `recomeco/` (one level below the git root). Run `flutter` commands from there.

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

- Firebase: use a new project dedicated to Recomeço, not `projfirebase20262`.
- Target platforms: Android and Web.
- Authentication: email/password and Google sign-in.
- Gemini: use `firebase_ai` with App Check, keeping to the free tier or the lowest possible cost.
- Relapses: only an explicitly registered relapse resets the days-without-smoking count. A daily log with consumption does not reset it; after the quit date, the app suggests registering a relapse.
- Repository location: stays in the current folder (OneDrive sync is disabled).

## Planned modules (initial proposal, may be adjusted)

1. Authentication and user profile.
2. Dashboard: days without smoking, cigarettes avoided, money saved.
3. Daily cigarette consumption log.
4. Relapse log and progress tracking.
5. Gemini conversational assistant focused on quitting support.
6. Assistant conversation history stored in Firestore.
7. Achievements and progress indicators.
