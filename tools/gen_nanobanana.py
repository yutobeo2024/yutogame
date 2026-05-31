#!/usr/bin/env python3
"""Generate concept art via Google Gemini "Nano Banana" (gemini-2.5-flash-image).

Same image API the nanobanana MCP server wraps — lets us generate assets
directly inside a Claude Code session without restarting for the MCP server.

Usage:
    set GEMINI_API_KEY=...            (PowerShell: $env:GEMINI_API_KEY="...")
    python tools/gen_nanobanana.py <batch.json> [--base <repo_root>]

batch.json = list of objects:
    [{"path": "assets/concept/environment/env_bg_pass.png", "prompt": "..."}, ...]

Paths are relative to <repo_root> (default: parent dir of this tools/ folder).
Writes raw PNGs straight into assets/concept/... per NAMING.md. Skips a file
that already exists unless its entry sets "overwrite": true.
"""
import os
import sys
import json
import pathlib
import argparse

try:
    from google import genai
    from google.genai import types
except ImportError:
    sys.exit("Missing dep. Run: python -m pip install --user google-genai pillow")

# Nano Banana model ids, best-quality first; we fall back on error.
# gemini-3-pro-image ("Nano Banana Pro") honours image_config.aspect_ratio
# (true 16:9 / 4:3 output); the flash ids ignore it and emit 1:1.
MODELS = [
    "gemini-3-pro-image",
    "gemini-3.1-flash-image",
    "gemini-2.5-flash-image",
]


def extract_image(resp):
    """Return raw image bytes from a generate_content response, or None."""
    for cand in getattr(resp, "candidates", None) or []:
        content = getattr(cand, "content", None)
        for part in (getattr(content, "parts", None) or []):
            inline = getattr(part, "inline_data", None)
            if inline and getattr(inline, "data", None):
                return inline.data
    return None


def _configs(aspect):
    """Config variants to try per model: with aspect first, then without."""
    variants = []
    if aspect:
        try:
            variants.append(types.GenerateContentConfig(
                response_modalities=["Text", "Image"],
                image_config=types.ImageConfig(aspect_ratio=aspect),
            ))
        except Exception:
            pass
    variants.append(types.GenerateContentConfig(response_modalities=["Text", "Image"]))
    return variants


def generate_one(client, prompt, out_path, aspect=None, ref=None):
    # img2img: nếu có ảnh tham chiếu -> [ảnh, prompt] để giữ nhân vật nhất quán.
    if ref:
        from PIL import Image as _PILImage
        contents = [_PILImage.open(ref), prompt]
    else:
        contents = prompt
    last = None
    for model in MODELS:
        for cfg in _configs(aspect):
            try:
                resp = client.models.generate_content(
                    model=model, contents=contents, config=cfg
                )
                data = extract_image(resp)
                if data:
                    out_path.parent.mkdir(parents=True, exist_ok=True)
                    out_path.write_bytes(data)
                    return True, model, len(data)
                last = f"{model}: no image part returned"
            except Exception as e:  # bad aspect/model → try next variant/model
                last = f"{model}: {e}"
    return False, last, 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("batch", help="path to batch JSON")
    ap.add_argument("--base", default=str(pathlib.Path(__file__).resolve().parent.parent))
    ap.add_argument("--tier", default=None,
                    help="only items whose _tier starts with this prefix (e.g. '1')")
    ap.add_argument("--force", action="store_true",
                    help="regenerate even if the output file already exists")
    args = ap.parse_args()

    key = os.environ.get("GEMINI_API_KEY")
    if not key:
        sys.exit("ERROR: GEMINI_API_KEY not set in environment.")

    base = pathlib.Path(args.base)
    items = json.loads(pathlib.Path(args.batch).read_text(encoding="utf-8"))
    if args.tier:
        items = [it for it in items if str(it.get("_tier", "")).startswith(args.tier)]
        print(f"Tier filter '{args.tier}': {len(items)} item(s)")
    client = genai.Client(api_key=key)

    ok = fail = skip = 0
    for it in items:
        rel = it["path"]
        out = base / rel
        if out.exists() and not it.get("overwrite") and not args.force:
            print(f"SKIP  {rel} (exists)")
            skip += 1
            continue
        ref = str(base / it["ref"]) if it.get("ref") else None
        good, info, size = generate_one(
            client, it["prompt"], out, aspect=it.get("aspect"), ref=ref
        )
        if good:
            print(f"OK    {rel}  [{info}, {size//1024} KB]")
            ok += 1
        else:
            print(f"FAIL  {rel}  -> {info}")
            fail += 1

    print(f"\nDONE  ok={ok} fail={fail} skip={skip}")
    sys.exit(1 if fail else 0)


if __name__ == "__main__":
    main()
