# Tools

Small, dependency-free helpers referenced by the entries.

| Script | Purpose | Entry |
| --- | --- | --- |
| `check-ps1-bom.ps1` | Find `.ps1` files with no UTF-8 BOM; `-Fix` converts in place | [DSH-001](../pitfalls/dsh/001-powershell-utf8-bom.md) |

Each script is safe to run read-only by default. Anything that rewrites files requires an
explicit flag.
