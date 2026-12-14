# `curl` gets 200 from localhost, httpx gets 502

## Symptom

A local service answers fine from the shell:

```powershell
curl.exe http://127.0.0.1:8188/system_stats
# {"system":{...}}   HTTP 200
```

The same URL from Python fails:

```
ComfyError: GET /system_stats -> HTTP 502
```

## Root cause

`httpx` (and `requests`) default to `trust_env=True`, which means they honour `HTTP_PROXY`,
`HTTPS_PROXY`, and `ALL_PROXY`. Most proxy setups do **not** exclude loopback unless told to, so
the request for `127.0.0.1:8188` is handed to the proxy at, say, `127.0.0.1:7892`.

The proxy cannot reach "127.0.0.1" meaningfully - from its point of view that is itself - and
returns `502 Bad Gateway`. `curl` behaves differently: it has built-in loopback handling and
skips the proxy for local addresses.

This is why the bug looks impossible: one tool proves the server is up, the other insists it is
gateway-down.

## Fix

Turn off environment trust for clients that only ever talk to localhost:

```python
import httpx

client = httpx.AsyncClient(base_url="http://127.0.0.1:8188", timeout=60.0, trust_env=False)
```

If the client must reach the internet too, keep `trust_env=True` and add a `NO_PROXY` entry
instead:

```
NO_PROXY=127.0.0.1,localhost,::1
```

`trust_env=False` is the safer default for an MCP server or a local wrapper: it makes the
process' behaviour independent of whatever proxy the user happens to have exported.

## Verify

Point the client at a known-bad port. With `trust_env=False` you should get a connection
refused, not a 502:

```python
try:
    await client.get("http://127.0.0.1:1/")   # nothing listens here
except httpx.ConnectError as exc:
    print("connect error, as expected:", exc)   # NOT HTTPStatusError(502)
```

A 502 means something is still proxying.

## Applies to

`httpx` and `requests` on any OS, whenever `HTTP_PROXY`/`HTTPS_PROXY`/`ALL_PROXY` is set without
`NO_PROXY` covering loopback. Common with Clash, V2Ray, and corporate MITM proxies.
