# AI Agent Toolchain Pitfalls

Real breakage from running AI tooling on Windows, not documentation excerpts.

Every entry is something that actually failed during development: wrapping ComfyUI as an MCP
server, fixing a silent argument-shift bug in `comfy-cli`, driving Blender headless, and using
Codex for day-to-day work. Each one is written as:

```
Symptom  ->  Root cause  ->  Fix  ->  Verify  ->  Applies to
```

The premise is simple: vendor docs describe an ideal machine - a clean shell, correct encoding,
direct network, one version of every dependency. Real machines are not that. A Windows console
running GBK, a corporate proxy that swallows loopback, a background job that gets killed while
its child keeps writing, `mcp` 2.x quietly renaming a class, a model directory holding five
files that all match your glob.

## Index

### DSH (agent harness on Windows)

| ID | Pitfall | One line |
| --- | --- | --- |
| [DSH-001](pitfalls/dsh/001-powershell-utf8-bom.md) | PowerShell 5.1 mangles non-ASCII scripts | It reads BOM-less `.ps1` as ANSI, not UTF-8 |
| [DSH-002](pitfalls/dsh/002-background-job-closed-stdout.md) | Killed job, then `OSError: [Errno 22]` | The child outlives its job and writes to a closed pipe |
| [DSH-003](pitfalls/dsh/003-httpx-loopback-proxy.md) | `curl` says 200, httpx says 502 | `trust_env=True` sends loopback through the system proxy |
| [DSH-004](pitfalls/dsh/004-secret-path-blocked.md) | Reading `~/.git-credentials` is blocked | Secret paths are fenced off; use the credential helper instead |
| [DSH-005](pitfalls/dsh/005-context-overflow.md) | Long sessions drift and forget constraints | History is compressed lossily; keep facts outside the window |
| [DSH-006](pitfalls/dsh/006-mcp-2x-renames.md) | `No module named 'mcp.server.fastmcp'` | `mcp` 2.x renamed `FastMCP` to `MCPServer` |

### Codex

| ID | Pitfall | One line |
| --- | --- | --- |
| [CDX-001](pitfalls/codex/001-relay-needs-http-provider.md) | Codex cannot reach a local relay | It defaults to websockets; the relay is plain HTTP |
| [CDX-002](pitfalls/codex/002-plan-type-header.md) | Requests are treated as unentitled | The relay has to forward the plan type |

### ComfyUI

| ID | Pitfall | One line |
| --- | --- | --- |
| [CFY-001](pitfalls/comfyui/001-pick-the-wrong-model.md) | `expected str, bytes or os.PathLike object, not NoneType` | First match wins, and the first match is the wrong model |
| [CFY-002](pitfalls/comfyui/002-widgets-values-shift.md) | Arguments land in the wrong slot, silently | `serialize: false` widgets leave null holes in `widgets_values` |
| [CFY-003](pitfalls/comfyui/003-wan-frame-count.md) | Wan renders black or errors out | `length` must be `4n + 1` |
| [CFY-004](pitfalls/comfyui/004-sd15-resolution.md) | SD 1.5 output is anatomically broken | It was asked for 1024x1024; 1.5 wants 512 |

### Unreal Engine

| ID | Pitfall | One line |
| --- | --- | --- |
| [UE-000](pitfalls/ue/README.md) | Placeholder | Structure is ready; entries land as they are hit |

## Contributing

Send a pitfall only if you can paste the original error text and a fix you have verified. See
[CONTRIBUTING.md](CONTRIBUTING.md). A pitfall without a reproduction is a complaint.

## License

MIT - see [LICENSE](LICENSE).
