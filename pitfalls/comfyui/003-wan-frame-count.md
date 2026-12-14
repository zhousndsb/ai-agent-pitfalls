# Wan renders black, or the sampler errors

## Symptom

Two presentations of one problem:

- `EmptyHunyuanLatentVideo` / `KSampler` raises on `length`
- it accepts the value and returns frames that are black, or a single frame repeated

## Root cause

Wan's temporal VAE compresses time by 4. `length` must therefore be `4n + 1` - 1, 5, 9, ... 81.
A value like 80 or 100 is off by one from the model's expectation; depending on the build this
either errors or silently produces degenerate output.

Related: a *runnable* length is not a *usable* one. `length=33` at 16 fps is 2 seconds of video
that a 1.3B model with 8 steps has not converged on - the frames are legitimate output, just
undiffused. That looks identical to "the model is broken".

## Fix

Derive the length, never hand-write it:

```python
def video_length(frames: int) -> int:
    return max(1, (frames // 4) * 4 + 1)
```

And budget steps separately from length. For Wan 1.3B, a usable 832x480 clip is roughly
`length=81` (5s @ 16fps) with `steps >= 20`, `cfg ~6.0`, `uni_pc` + `simple`, `shift 8.0`.

## Verify

```python
assert (length - 1) % 4 == 0
```

Then look at the output, not at the API response. A submission returning `ok: true` with a
uniformly pale frame is a convergence problem, not a success. Check:

- frame count matches what you asked for
- consecutive frames differ (a static clip means the sampler did nothing)

## Applies to

Wan 2.1 / 2.2 text-to-video and image-to-video in ComfyUI. Any pipeline driving
`EmptyHunyuanLatentVideo`.
