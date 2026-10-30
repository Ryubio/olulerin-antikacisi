#!/usr/bin/env python3
"""
Tripo AI Asset Generation Pipeline for 'Ölülerin Antikacısı'
Official Tripo API: https://platform.tripo3d.ai
Endpoints:
  POST https://api.tripo3d.ai/v2/openapi/task
  GET  https://api.tripo3d.ai/v2/openapi/task/{task_id}
"""

import os
import sys
import json
import time
import hashlib
import argparse
from pathlib import Path
import urllib.request
import urllib.error

PROJECT_ROOT = Path(__file__).resolve().parent.parent.parent
MANIFEST_PATH = PROJECT_ROOT / "tools" / "tripo" / "asset_manifest.json"
MODELS_DIR = PROJECT_ROOT / "assets" / "models"
REPORT_PATH = PROJECT_ROOT / "tools" / "tripo" / "report.md"
ENV_PATH = PROJECT_ROOT / ".env"

TRIPO_API_URL = "https://api.tripo3d.ai/v2/openapi/task"

def load_api_key() -> str:
    # 1. Environment variable
    key = os.environ.get("TRIPO_API_KEY")
    if key and key.strip():
        return key.strip()

    # 2. .env file
    if ENV_PATH.exists():
        with open(ENV_PATH, "r", encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line.startswith("TRIPO_API_KEY="):
                    val = line.split("=", 1)[1].strip().strip('"').strip("'")
                    if val:
                        return val
    return ""

def prompt_hash(prompt: str) -> str:
    return hashlib.sha256(prompt.strip().encode("utf-8")).hexdigest()[:12]

def make_request(url: str, headers: dict, data: dict = None) -> dict:
    req_data = json.dumps(data).encode("utf-8") if data else None
    req = urllib.request.Request(url, data=req_data, headers=headers, method="POST" if data else "GET")
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            body = resp.read().decode("utf-8")
            return json.loads(body)
    except urllib.error.HTTPError as e:
        err_msg = e.read().decode("utf-8", errors="ignore")
        return {"code": e.code, "message": f"HTTP {e.code}: {err_msg}"}
    except Exception as e:
        return {"code": -1, "message": str(e)}

def download_file(url: str, dest_path: Path):
    dest_path.parent.mkdir(parents=True, exist_ok=True)
    req = urllib.request.Request(url, headers={"User-Agent": "OlulerinAntikacisi-Pipeline/1.0"})
    with urllib.request.urlopen(req, timeout=60) as resp, open(dest_path, "wb") as out_f:
        while True:
            chunk = resp.read(65536)
            if not chunk:
                break
            out_f.write(chunk)

def main():
    parser = argparse.ArgumentParser(description="Tripo AI 3D Asset Generator")
    parser.add_argument("--only", type=str, help="Generate only one specific asset ID")
    parser.add_argument("--dry-run", action="store_true", help="Preview tasks without calling Tripo API")
    parser.add_argument("--force", action="store_true", help="Force regenerate even if model exists")
    parser.add_argument("--max-items", type=int, default=50, help="Max items to process in this run")
    args = parser.parse_args()

    api_key = load_api_key()
    if not api_key and not args.dry_run:
        print("[!] No TRIPO_API_KEY found in environment or .env file.")
        print("[!] The game will seamlessly use procedural fallbacks.")
        print("[!] To generate real Tripo assets, set TRIPO_API_KEY in .env and rerun.")
        return

    if not MANIFEST_PATH.exists():
        print(f"[!] Manifest not found at {MANIFEST_PATH}")
        sys.exit(1)

    with open(MANIFEST_PATH, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    assets = manifest.get("assets", [])
    if args.only:
        assets = [a for a in assets if a.get("id") == args.only]
        if not assets:
            print(f"[!] Asset '{args.only}' not found in manifest.")
            sys.exit(1)

    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
        "User-Agent": "OlulerinAntikacisi-Pipeline/1.0"
    }

    report_lines = [
        "# Tripo AI Asset Generation Report",
        f"- Generated on: {time.strftime('%Y-%m-%d %H:%M:%S')}",
        f"- Total Manifest Items: {len(manifest.get('assets', []))}",
        f"- Dry Run: {args.dry_run}",
        "",
        "| ID | Type | Status | GLB Path | Notes |",
        "|---|---|---|---|---|"
    ]

    processed_count = 0
    for asset in assets:
        if processed_count >= args.max_items:
            break

        asset_id = asset["id"]
        asset_type = asset.get("type", "item")
        prompt = asset["prompt_en"]
        phash = prompt_hash(prompt)

        target_dir = MODELS_DIR / asset_type
        target_glb = target_dir / f"{asset_id}.glb"
        meta_file = target_dir / f"{asset_id}.meta.json"

        # Check existing
        if target_glb.exists() and meta_file.exists() and not args.force:
            try:
                with open(meta_file, "r") as mf:
                    meta = json.load(mf)
                    if meta.get("prompt_hash") == phash:
                        report_lines.append(f"| {asset_id} | {asset_type} | CACHED | `{target_glb.relative_to(PROJECT_ROOT)}` | Prompt unchanged |")
                        continue
            except Exception:
                pass

        if args.dry_run:
            print(f"[DRY-RUN] Would submit: {asset_id} -> '{prompt[:50]}...'")
            report_lines.append(f"| {asset_id} | {asset_type} | DRY-RUN | `{target_glb.relative_to(PROJECT_ROOT)}` | Poly budget: {asset.get('poly_budget')} |")
            processed_count += 1
            continue

        print(f"[*] Submitting Tripo task for: {asset_id}...")
        payload = {
            "type": "text_to_model",
            "prompt": prompt
        }
        res = make_request(TRIPO_API_URL, headers, payload)

        if res.get("code") != 0 or not res.get("data", {}).get("task_id"):
            msg = res.get("message", "Unknown error")
            print(f"  [X] Failed to create task for {asset_id}: {msg}")
            report_lines.append(f"| {asset_id} | {asset_type} | FAILED | - | {msg} |")
            processed_count += 1
            continue

        task_id = res["data"]["task_id"]
        print(f"  [+] Task ID: {task_id}. Polling status...")

        # Poll task
        glb_url = None
        for attempt in range(40):
            time.sleep(3 + attempt * 0.5)
            poll_res = make_request(f"{TRIPO_API_URL}/{task_id}", headers)
            pdata = poll_res.get("data", {})
            status = pdata.get("status")

            if status == "success":
                output = pdata.get("output", {})
                glb_url = output.get("model") or output.get("pbr_model")
                break
            elif status in ("failed", "cancelled"):
                print(f"  [X] Task {task_id} {status}.")
                break
            else:
                progress = pdata.get("progress", 0)
                print(f"  ... [{progress}%] {status}")

        if glb_url:
            print(f"  [+] Downloading model to {target_glb}...")
            try:
                download_file(glb_url, target_glb)
                meta_data = {
                    "id": asset_id,
                    "prompt": prompt,
                    "prompt_hash": phash,
                    "task_id": task_id,
                    "generated_at": time.time(),
                    "source": "Tripo AI REST API v2"
                }
                with open(meta_file, "w", encoding="utf-8") as mf:
                    json.dump(meta_data, mf, indent=2)
                report_lines.append(f"| {asset_id} | {asset_type} | DOWNLOADED | `{target_glb.relative_to(PROJECT_ROOT)}` | Success |")
            except Exception as e:
                report_lines.append(f"| {asset_id} | {asset_type} | DOWNLOAD_ERROR | - | {e} |")
        else:
            report_lines.append(f"| {asset_id} | {asset_type} | TIMEOUT/FAILED | - | No GLB returned |")

        processed_count += 1

    REPORT_PATH.parent.mkdir(parents=True, exist_ok=True)
    with open(REPORT_PATH, "w", encoding="utf-8") as rf:
        rf.write("\n".join(report_lines) + "\n")
    print(f"\n[OK] Pipeline finished. Report written to {REPORT_PATH}")

if __name__ == "__main__":
    main()
