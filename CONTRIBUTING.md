# Contributing

## What belongs here

A pitfall is accepted when all four are true:

1. It **actually happened** - you hit it, you kept the error text.
2. The error text is **quoted verbatim** - not paraphrased, not "some error about paths".
3. The fix is **verified** - you ran it and the symptom stopped.
4. The scope is **stated** - which OS, which version, which package.

A pitfall without a reproduction is a complaint, and complaints belong in an issue tracker.

## Entry format

Copy `pitfalls/dsh/001-powershell-utf8-bom.md` as the template. Keep the five sections:

```markdown
# <short title>

## Symptom
The literal error, in a fenced block.

## Root cause
Why the machine does this. Two or three sentences, mechanism not vibes.

## Fix
Copy-pasteable. Prefer a diff or a complete snippet over prose.

## Verify
The command that proves it is fixed, and what correct output looks like.

## Applies to
OS / version / package range. Say "unknown" rather than guessing.
```

## Naming

`pitfalls/<toolchain>/<NNN>-<slug>.md`, three-digit zero-padded, slug in lowercase kebab-case.
Numbers are assigned in merge order and never reused.

## No secrets

Error text often carries paths, tokens, and hostnames. Scrub before you paste:

```
C:\Users\<you>\...          instead of a real user name
https://<user>:<pass>@host  for credential-bearing URLs
10.0.0.x                    for anything internal
```

A PR that leaks a credential gets reverted, not amended.
