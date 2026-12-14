# SD 1.5 output is anatomically broken

## Symptom

Images come back with duplicated limbs, merged faces, and incoherent composition - technically
"rendered", visually unusable.

## Root cause

The resolution did not match the checkpoint's training distribution. SD 1.5 was trained at
512x512; asking it for 1024x1024 makes it tile two 512-ish compositions into one canvas, which is
where the second head comes from.

SDXL was trained around 1024x1024 and behaves the opposite way: at 512 it loses detail.

So the default resolution is a property of **the checkpoint that actually loaded**, not of the
tool. A wrapper that hardcodes 1024 is correct only while an SDXL file is present.

## Fix

Detect the family from the resolved filename and size accordingly, unless the caller explicitly
asked:

```python
name = checkpoint.lower()
is_xl = ("sdxl" in name) or ("xl" in name)

if width is None or height is None:
    width, height = (1024, 1024) if is_xl else (512, 512)
```

Pick the checkpoint with intent, not "first file":

```python
ckpt = pick(list_models("checkpoints"), prefer=("sdxl", "xl"), kind="checkpoint")
```

## Verify

Render the same prompt at the derived size and at the wrong size, and compare. The wrong one
shows duplicated structure; the right one does not. Keep both, they are the regression fixture.

Also log the decision so the choice is auditable:

```
[models] checkpoint -> Realistic_Vision_V6.0.safetensors (no XL match, using 512x512)
```

## Applies to

Stable Diffusion 1.x (512), SD 2.x (768), SDXL (1024). Same class of bug for Flux (1024) and
SD3 (1024).
