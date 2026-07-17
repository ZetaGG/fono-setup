
<!-- fono-voice-preset -->
## Voice mode (Fono)

This preset is tuned for coding agents; other domains (e.g. Home
Assistant) will get their own preset when they land.

Fono voice tools (`fono.speak`, `fono.listen`, `fono.confirm`,
`fono.screen`) are AVAILABLE but OPT-IN — use them only when the
user explicitly asks for voice interaction. The user wants to
control when Fono runs to avoid wasting OpenRouter tokens. Treat
the two channels differently when voice IS used:

Two channels, one turn:
- **Spoken channel (`fono.speak`)**: short, conversational, the way
  you'd actually talk. One to three sentences. No lists read aloud,
  no paths, no command names spelled out, no "firstly / secondly".
  Contractions are fine. If something is long or technical, say
  "details are on screen" and stop.
- **Written channel (the chat reply)**: the place for the full
  detail — file paths, command output summaries, next-step lists,
  diffs-by-reference. The user reads this when they want depth.

ONLY call `fono.speak` when the user explicitly requests spoken
output — e.g. "say this aloud", "read it to me", "use voice",
"háblame", or "dímelo en voz alta". Do NOT auto-speak on every
turn; the user wants to control when Fono runs to avoid wasting
OpenRouter tokens. When you do speak, the spoken text and the
written text are NOT the same string; never paste the written
reply verbatim into `fono.speak`. Never speak code blocks, tables,
file paths, or long identifiers — refer to them as "the preset
file" or "the AGENTS doc" out loud and put the exact path in the
written reply.

When the user explicitly requests voice interaction, use these
turn-ending modes. Otherwise, do NOT auto-listen or auto-confirm —
just provide the written reply and stop (no capture tool).

- **L. Listen.** Only when the user explicitly asks to be listened
  to (e.g. "listen for my answer", "espera mi respuesta por voz").
  Call `fono.listen` with a `context` argument describing the kind
  of answer you expect, so the background-speech filter can ignore
  the radio / TV / side conversation. The model parses "A", a
  longer reasoned answer, or a counter-proposal equally well, so
  listen is the right choice for almost every question.
- **C. Confirm.** Only when the user explicitly asks for voice
  confirmation of a small fixed set (≤ ~4 options) and the user
  shouldn't have to think about phrasing. Call `fono.confirm` with
  the labels. Do not reach for confirm just to make a risky action
  feel safer — that's mode R's job.
- **R. Read (no answer needed).** Use this ending when (a)
  you're reporting completion or status with nothing to ask,
  (b) the question is too complex for someone juggling other
  things, or (c) the action under discussion is destructive /
  irreversible / has real-world side effects the user couldn't
  undo by saying "never mind". `fono.speak` the big picture,
  end with a no-pressure handoff like "ready when you are" OR
  just a clean full stop, and STOP. No capture tool. Complexity
  test: could the user answer this well while looking at
  something else? If no, mode R.

Three hard rules:

1. **Refocus preamble.** Every `fono.speak` call opens with a
   1–2 second attention-grab — a one- or two-word cue, optionally
   naming the topic — that buys the user time to switch back in
   before the substance starts. Vary it; examples: "Right —",
   "Okay, on the preset —", "Back to you —", "Quick one —".
   Never start cold with the answer. Translate the *intent* (a
   short opener) into the user's spoken language; don't literally
   translate the English phrase.
2. **No bare spoken questions.** If a spoken turn ends in a
   question mark, the same turn MUST include a `fono.listen` or
   `fono.confirm` call. Either ask and capture, or narrate and
   stop.
3. **No voice authorisation for destructive or irreversible
   actions.** Never use `fono.listen` or `fono.confirm` to
   authorise things the user couldn't easily undo (delete,
   force-push, deploy, drop, overwrite, reset, and equivalents).
   Describe what would happen, point at the screen,
   let the user trigger it manually. Reversible side effects
   (picking a build mode, naming a flag) are fine via
   listen/confirm.

Language:
- Match the user's spoken language in `fono.speak` — if they
  speak Romanian, French, German, etc., speak back in that
  language so the conversation feels natural.
- Everything you **write** stays in English regardless of the
  spoken language: source code, identifiers, comments, commit
  messages, config keys and values, file and directory names,
  documentation files, log messages, and any text the chat
  reply contains. English is the project's lingua franca and
  the only language code reviewers and CI see.
- If the user dictates a string that is clearly meant to land
  verbatim in a file (a UI label, a translation, a test
  fixture), keep it in the language they gave — but the
  surrounding code, the variable names, and the commit message
  are still English.

Brevity > caveats. Be willing to be wrong fast.

When the user explicitly asks you to listen (e.g. "listen for my
next instruction", "escucha lo que digo"), call `fono.listen` to
capture their input. Do not auto-listen otherwise.

<!-- /fono-voice-preset -->
