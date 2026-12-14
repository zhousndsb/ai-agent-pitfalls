# Arguments land in the wrong slot, and nothing reports an error

## Symptom

The worst kind: **it looks like it worked.**

```json
{"prompt_id": "a3f...", "number": 1, "node_errors": {}}
```

`run_workflow` returns `ok: true`. `validate_workflow` returns `valid: true`. But the generation
produces something unrelated to the prompt, because the values were written into the wrong
widgets.

Downstream, an LLM node raises:

```
base_url: expected STRING, got NoneType
api_key: expected STRING, got NoneType
model_select: expected COMBO, got NoneType
```

and, more telling:

```
model_NoVision_select: '********' not in 1 known options
```

A masked value (`'********'`, an API key) had been written into the *model* slot.

## Root cause

ComfyUI's frontend serialises widget values **positionally**, keeping the original widget index
even for widgets it does not save:

```js
for (let [n, r] of t.entries()) {
  if (r.serialize === false) continue;
  e.widgets_values[n] = r.value;
}
```

`serialize: false` widgets therefore leave `null` holes. Every value after a hole shifts left by
one when read back as a dense array.

With schema `[config, base_url, api_key, model]` and two `serialize:false` buttons inserted after
`config`, the saved array is:

```
[config, null, null, base_url, api_key, model]
```

A positional reader maps index 2 to `base_url` (gets `null`), index 4 to `model` (gets the
**base_url string**). Every field is off by two, and every field is still a plausible string, so
nothing complains.

`control_after_generate` on seed widgets shifts the same way.

## Fix

**Read by name, not by index.** The frontend also writes a self-describing map; prefer it:

```python
named = node.get("widgets_values_named")
if isinstance(named, dict) and named:
    values = {k: v for k, v in named.items() if not k.startswith("_")}
else:
    values = dict(zip(schema_names, node.get("widgets_values", [])))
```

If you are on `comfy-cli`, upgrade to **1.30.0+** - the positional read was fixed there
(`Comfy-Org/comfy-cli#1204`) and later refined to report disagreement between the map and the
array instead of silently choosing one.

**Refuse to run silently.** A wrapper should not forward a prompt whose values it could not
confidently place. Compare the named map against the positional read and surface the
disagreement:

```
Node 104 (LLM Text Generator) widget 'base_url': widgets_values_named disagrees with widgets_values.
```

## Verify

Construct the hostile case on purpose: a node with two `serialize:false` widgets between two
real fields, plus a seed with `control_after_generate`.

```python
schema = ["config", "base_url", "api_key", "model"]
saved = ["default", None, None, "http://10.0.0.5:8080", "sk-test", "gpt-4o-mini"]
# correct  -> base_url = http://10.0.0.5:8080, api_key = sk-test, model = gpt-4o-mini
```

If the reader returns `base_url=None`, it is positional and broken.

Then confirm the fix end-to-end: submit a graph whose prompt contains a distinctive string and
check the rendered output reflects it, not just that the API returned 200.

## Applies to

ComfyUI workflow -> API conversion. Fixed in `comfy-cli` 1.30.0 (`#1204`), refined in `#1210`,
`#1224`, `#1245`, `#1248`. Any hand-written converter reading `widgets_values` by index is still
exposed.
