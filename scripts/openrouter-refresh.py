#!/usr/bin/env python3
"""Keep OpenCode's OpenRouter model list in sync with OpenRouter's free models.

Rule: every non-free model gets {"disabled": true}; free models stay enabled
(they are enabled by not being listed). Only providers.openrouter.models in the
global config is touched. Stale entries are never removed, so a model missing
from the API can't get re-enabled by accident. The file is replaced atomically,
and nothing is written if the API data or the config looks wrong.

Usage: openrouter-refresh.py [--dry-run]
"""
import json
import os
import sys
import tempfile
import urllib.request

CONFIG = os.path.expanduser("~/.config/opencode/opencode.jsonc")
API = "https://openrouter.ai/api/v1/models"
MAX_ENABLED = 50   # my own cap on enabled models
MIN_CATALOG = 100  # sanity check: OpenRouter lists far more than this


def fetch_models():
    req = urllib.request.Request(API, headers={"User-Agent": "openrouter-refresh"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)["data"]


def is_zero(value):
    try:
        return value not in (None, "") and float(value) == 0
    except (TypeError, ValueError):
        return False


def is_free(model):
    pricing = model.get("pricing") or {}
    return model["id"].endswith(":free") or (
        is_zero(pricing.get("prompt")) and is_zero(pricing.get("completion"))
    )


def show(label, ids):
    print(f"{label} ({len(ids)}): {', '.join(ids) if ids else 'none'}")


def main():
    dry_run = "--dry-run" in sys.argv

    models = fetch_models()
    if len(models) < MIN_CATALOG:
        sys.exit(f"abort: OpenRouter returned only {len(models)} models, expected {MIN_CATALOG}+. Config untouched.")

    free = sorted(m["id"] for m in models if is_free(m))
    paid = sorted(m["id"] for m in models if not is_free(m))
    if not free or len(free) > MAX_ENABLED:
        sys.exit(f"abort: {len(free)} free models, expected 1-{MAX_ENABLED}. Config untouched.")

    with open(CONFIG) as f:
        cfg = json.load(f)  # comments or invalid JSON raise here, so nothing gets written
    section = cfg.setdefault("providers", {}).setdefault("openrouter", {}).setdefault("models", {})

    newly_disabled, newly_enabled = [], []

    for mid in paid:
        entry = section.get(mid)
        if not (isinstance(entry, dict) and entry.get("disabled") is True):
            newly_disabled.append(mid)
            base = entry if isinstance(entry, dict) else {}
            section[mid] = {**base, "disabled": True}

    for mid in free:
        entry = section.get(mid)
        if isinstance(entry, dict) and "disabled" in entry:
            newly_enabled.append(mid)
            entry.pop("disabled")
            if not entry:
                del section[mid]

    show("Enabled now (free)", free)
    show("Newly disabled (paid)", newly_disabled)
    show("Newly enabled (became free)", newly_enabled)

    if not (newly_disabled or newly_enabled):
        print("Config already in sync. Nothing written.")
        return
    if dry_run:
        print("Dry run. Nothing written.")
        return

    cfg["providers"]["openrouter"]["models"] = dict(sorted(section.items()))
    out = json.dumps(cfg, separators=(",", ":"), ensure_ascii=False)
    json.loads(out)  # final sanity check before touching the real file

    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(CONFIG), prefix=".opencode-", suffix=".tmp")
    try:
        with os.fdopen(fd, "w") as f:
            f.write(out)
        os.chmod(tmp, os.stat(CONFIG).st_mode & 0o777)
        os.replace(tmp, CONFIG)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise
    print("Config updated.")


if __name__ == "__main__":
    main()