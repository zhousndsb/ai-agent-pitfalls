# Codex cannot reach a local relay

## Symptom

Codex starts, then fails every request. Logs point at connection or handshake failures against
the configured endpoint, not at authentication.

## Root cause

Codex's default transport for a custom provider is **websockets**. A plain HTTP relay - the usual
shape when you put a local proxy or adapter in front of an upstream API - speaks HTTP and closes
or refuses the websocket upgrade.

The provider is also selected implicitly, so the base URL alone does not change the transport.

## Fix

Declare an explicit HTTP provider in `~/.codex/config.toml` and turn websockets off:

```toml
model_provider = "openai_http"

[model_providers.openai_http]
name = "openai_http"
base_url = "http://127.0.0.1:8787"
supports_websockets = false
```

`base_url` must be the relay root, without `/v1` appended by hand - the client adds the path.

## Verify

```bash
codex --version
```

then run one trivial turn and confirm the relay's access log shows a `POST` (HTTP) rather than an
upgrade attempt:

```
POST /v1/responses 200
```

Some relays log at debug only; if the log is silent, check that `supports_websockets = false` is
actually loaded by printing the effective config.

## Applies to

Codex CLI/desktop with a custom `model_provider`. Uses `~/.codex/config.toml` on all platforms.
