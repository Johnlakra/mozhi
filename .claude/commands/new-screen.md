---
description: Scaffold a new screen that follows Mozhi's conventions. Usage: /new-screen <feature> <ScreenName>
argument-hint: <feature> <ScreenName>
---
Create a new screen for feature `$1` named `$2`.

- Put it at `lib/features/$1/$2_screen.dart`.
- Use only design-system widgets + theme tokens (no raw hex).
- Use `ScriptText` for any Malayalam; keep Malayalam in Baloo Chettan 2.
- Wire state through a Riverpod provider; no business logic in the widget.
- If it has any 🔊 / 🎤 control, build it to hide/disable when voice is off or
  unavailable (use `audioAvailableProvider`); never block the screen on audio.
- Register the route in `lib/core/router/app_router.dart`.
- Add a minimal widget test in `test/`.
- Encouraging copy; no hard gates. Run `flutter analyze` before stopping.
