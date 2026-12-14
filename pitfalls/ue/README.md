# Unreal Engine

This section is a placeholder, and deliberately says so rather than padding itself with
second-hand advice.

The rule for this repository is that an entry must be a failure that actually happened, with the
literal error text and a verified fix. Nothing on the UE toolchain has been run under that
standard yet, so there are no entries.

## What will land here

The intended shape is a headless/DCC integration pipeline, where the interesting failures are:

- **UnrealBuildTool vs. an installed toolchain** - MSVC version mismatches that report as
  unrelated compile errors in engine headers.
- **Headless commandlets** - `-nullrhi` vs `-unattended` interaction, and which of the two
  actually suppresses a modal.
- **Asset import determinism** - the same FBX importing to different scales depending on
  `unit scale` and `convert scene unit` together.
- **Live Coding and hot reload** - when a change silently does not take effect because the module
  was not recompiled.
- **Python (`unreal`) vs. Blueprint parity** - editor-only APIs that do not exist in a
  commandlet.

## Contributing an entry here

A UE entry is only useful with the engine version and the exact command line, because both
change behaviour:

```markdown
## Applies to
UE 5.4.2, Windows, MSVC 14.38, headless commandlet
```

Open a PR with the five-section format from the repository [CONTRIBUTING.md](../../CONTRIBUTING.md).
Until then this page stays honest about having nothing.
