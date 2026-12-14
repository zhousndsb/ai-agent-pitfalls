# Long sessions drift, then forget the constraints

## Symptom

Late in a long session the agent:

- re-derives paths and versions it was told an hour ago, and gets them wrong
- proposes a fix that contradicts a constraint stated early ("no new dependencies")
- re-runs a probe that already answered the question
- answers a *summary* of the original request instead of the request

Nothing errors. The output just gets subtly worse, which is harder to notice than a crash.

## Root cause

Tool output is the bulk of a long context, and it is consumed exactly once. A 4,000-line
`pytest` run, a full file dump, a 500-line build log - after you have extracted the one line
that matters, the rest is dead weight occupying the window.

When the window fills, older content gets compressed. Compression is **lossy by design**: a
summary keeps conclusions but drops the exact strings, and exact strings are what the work
needs - a path with a line number, an error message, a version tuple.

So the failure mode is not "the model got dumber", it is "the ground truth became a paraphrase".

## Fix

Move the durable facts out of the window and re-read them.

**1. Keep a facts file, not a memory.** One short file the agent re-reads after every compaction:

```markdown
# project/NOTES.md
- repo: C:\work\thing        branch: fix/x
- python: 3.11.9 (system), 3.13.11 (bundled in the app)
- test command: PYTHONPATH=src pytest -q   (23 known Windows failures)
- do not add: new runtime deps
```

**2. Compress tool output at the source.** Extract, do not dump:

```bash
pytest -q 2>&1 | tail -25
curl -s api/repos/x | python -c "import sys,json; d=json.load(sys.stdin); print(d['pushed_at'], d['archived'])"
```

**3. Read files in ranges.** `read(offset=120, limit=80)` instead of the whole 3,000-line file.
Re-read a range after an edit, do not trust the diff in your head.

**4. Re-state the constraint at the point of use.** Before writing code, quote the rule being
honoured. It costs one line and catches drift immediately.

## Verify

Two checks that catch drift before the user does:

- Ask the session to state the current branch, the test command, and one hard constraint. If any
  of them is a paraphrase rather than the literal string, the context has degraded.
- After a compaction, diff the facts file against what the session believes. Mismatches are the
  drift.

## Applies to

Any long-running agent session. Worse on small context windows, present on all of them - the
compression step is the same mechanism.
