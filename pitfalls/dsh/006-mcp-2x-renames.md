# `No module named 'mcp.server.fastmcp'` on mcp 2.x

## Symptom

A server written against `mcp` 1.x fails to import after the package updates:

```
ModuleNotFoundError: No module named 'mcp.server.fastmcp'. This is mcp 2.x,
where FastMCP was renamed to MCPServer
```

Two follow-on surprises once the import is fixed:

- `init.serverInfo` is `None` - the attribute is `init.server_info` now
- tool annotations moved under a `types.ToolAnnotations` model

## Root cause

`mcp` 2.x renamed the high-level server class and normalised the handshake attribute names to
snake_case. The old module path was removed rather than aliased, so any code doing
`from mcp.server.fastmcp import FastMCP` breaks at import time.

A hard pin (`mcp==1.x`) looks like the fix, but it freezes the server out of protocol fixes and
out of hosts that require 2.x.

## Fix

Support both paths, and construct through whichever exists:

```python
try:                                     # mcp 1.x
    from mcp.server.fastmcp import FastMCP as _Server
except ImportError:                       # mcp 2.x
    from mcp.server.mcpserver import MCPServer as _Server

mcp = _Server("my-server")
```

Read the handshake tolerantly, because tests written for 1.x assert on the old name:

```python
def server_name(init) -> str | None:
    info = getattr(init, "server_info", None) or getattr(init, "serverInfo", None)
    return getattr(info, "name", None) if info is not None else None
```

Pin a floor rather than an exact version, so 2.x is allowed but 1.x is not silently chosen:

```
mcp>=1.2.0
```

## Verify

```bash
python -c "import mcp; print(mcp.__version__)"
python -m my_server --help
```

Then a real stdio handshake - the tool list must come back non-empty:

```python
tools = await session.list_tools()
print(sorted(t.name for t in tools.tools))
# ['generate_image', 'list_models', ...]
```

If `list_tools()` returns an empty list while the decorators exist, the class you constructed is
not the one the decorators registered against.

## Applies to

`mcp` Python SDK. 1.x uses `mcp.server.fastmcp.FastMCP`; 2.x uses `mcp.server.mcpserver.MCPServer`.
