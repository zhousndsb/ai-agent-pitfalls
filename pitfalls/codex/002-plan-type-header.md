# Requests are treated as unentitled

## Symptom

The relay receives the request, forwards it upstream, and gets a refusal that reads like the
account has no subscription - while the same account works in the web UI.

## Root cause

Some upstream routes gate on a **plan header** rather than on the token alone. The Codex client
sends it; if your relay strips unknown headers (or you rebuilt the request), the header is lost
and the upstream sees "unknown plan".

The header name is `x-codex-plan-type`. Its value is the subscription tier, e.g. `plus`.

## Fix

Forward it, and set it explicitly when the client did not send one:

```python
PLAN = os.environ.get("CODEX_PLAN_TYPE", "plus")

headers = {
    "authorization": f"Bearer {token}",
    "content-type": "application/json",
    "x-codex-plan-type": PLAN,
}
```

Two rules that matter more than the header itself:

- **Forward unknown headers** instead of rebuilding a whitelist. A whitelist silently drops the
  next entitlement header too.
- Log the *presence* of entitlement headers, never their values - plan and org IDs are
  identifiers.

## Verify

Send one request and confirm the upstream returns a normal completion rather than an
entitlement error. Then send one with the header removed - if it fails, the header really is the
gate and you are now handling it deliberately.

## Applies to

Relays and adapters in front of the Codex API. Header value depends on the account tier
(`plus`, `pro`, `team`, `enterprise`).
