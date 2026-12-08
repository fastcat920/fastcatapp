#!/usr/bin/env python3
"""Capture isolated native iOS previews; never log in or submit business data."""
import argparse
import os
import pathlib
import subprocess
import time

parser = argparse.ArgumentParser()
parser.add_argument("device")
parser.add_argument("output")
parser.add_argument("--language", default="en")
parser.add_argument("--state", default="normal", choices=["normal", "config-loading", "config-error", "nodes-loading", "latency-testing", "update-failed", "connected", "empty", "error", "highest", "no-withdraw", "diagnostic-results", "large", "optional", "invalid", "reset-step"])
parser.add_argument("--settle", type=float, default=3)
parser.add_argument("--pages", nargs="+", default=["home", "login", "nodes", "store", "invite", "account-root", "account", "wallet", "password", "email", "gift", "transfer", "deposit", "delete", "new-ticket", "coupons", "balance", "traffic", "tickets", "ticket", "withdraw", "tools", "startup", "dns", "routing", "diagnostics", "streaming", "guide", "article", "purchase", "order", "devices", "cycle", "qr"])
args = parser.parse_args()
output = pathlib.Path(args.output)
output.mkdir(parents=True, exist_ok=True)
for page in args.pages:
    scenarios = {"home": "home", "home-error": "home-error", "connected": "connected", "login": "login", "nodes": "nodes", "store": "store", "invite": "invite", "account-root": "account", "account-expired": "account-expired", "account-no-plan": "account-no-plan"}
    env = dict(os.environ, SIMCTL_CHILD_FASTCAT_UI_SCENARIO=scenarios.get(page, "home"))
    env["SIMCTL_CHILD_FASTCAT_UI_STATE"] = args.state
    env.pop("SIMCTL_CHILD_FASTCAT_UI_PAGE", None)
    if page not in scenarios:
        env["SIMCTL_CHILD_FASTCAT_UI_PAGE"] = page
    subprocess.run(["xcrun", "simctl", "launch", "--terminate-running-process", args.device, "com.fastcat.app", "-AppleLanguages", f"({args.language})"], env=env, check=True, stdout=subprocess.DEVNULL)
    # Full-screen node navigation can still be transitioning after cold launch.
    time.sleep(max(8 if page == "nodes" else 1, args.settle))
    subprocess.run(["xcrun", "simctl", "io", args.device, "screenshot", str(output / f"{page}.png")], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print(f"Captured {page}", flush=True)
