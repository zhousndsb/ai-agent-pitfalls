# `expected str, bytes or os.PathLike object, not NoneType`

## Symptom

A prompt submission fails during graph validation, pointing at a loader node rather than at the
value you passed:

```
TypeError: expected str, bytes or os.PathLike object, not NoneType
# node: CLIPLoader
```

The model name you *thought* you passed is not in the error at all.

## Root cause

The tool picked the model file itself instead of using the one you meant. `text_encoders/` held
several files:

```
qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors
umt5_xxl_fp8_e4m3fn_scaled.safetensors
```

"Take the first file in the directory" returned `qwen3vl...`. The Wan workflow's `CLIPLoader`
expects a T5-family encoder, got a vision-language model, resolved to `None`, and the loader
raised on the empty path.

The general shape: **a directory listing is not a capability check.** Any code that picks "the
first match" will eventually pick the wrong match, and the failure surfaces far from the choice.

## Fix

Match by intent first, fall back only if nothing matched:

```python
def pick(candidates, prefer=(), kind="file"):
    for pattern in prefer:
        hits = [c for c in candidates if pattern in c.lower()]
        if hits:
            return hits[0]
    if candidates:
        return candidates[0]
    raise LookupError(f"no {kind} available; install one under models/{kind}s/")
```

Callers then state what they actually need:

```python
clip = pick(
    list_models("text_encoders"),
    prefer=("umt5", "t5xxl", "t5"),
    kind="text_encoder",
)
```

Skip placeholder entries before matching - ComfyUI ships literal `put_*_here.txt` markers that
happily match every pattern.

## Verify

Log the choice and the reason, at info level:

```
[models] text_encoder -> umt5_xxl_fp8_e4m3fn_scaled.safetensors (matched 'umt5')
```

Then submit the smallest runnable graph and confirm it produces output rather than a loader
error. A successful submission with an empty image means the model is wrong in a *different*
way - check step count next.

## Applies to

Any ComfyUI wrapper that resolves model names from `object_info` / directory listings. Same class
of bug applies to `checkpoints`, `loras`, `vae`.
