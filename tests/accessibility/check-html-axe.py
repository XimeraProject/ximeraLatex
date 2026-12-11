#!/usr/bin/env python3
"""Broad axe-core scan of retained, offline HTML; not WCAG certification."""
import argparse
from functools import partial
import hashlib
from http.server import ThreadingHTTPServer
import importlib.util
import json
from pathlib import Path
import sys
from threading import Thread
from urllib.parse import urlsplit

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("browser_helpers", HERE / "check-html-browser.py")
helpers = importlib.util.module_from_spec(spec)
spec.loader.exec_module(helpers)
VERSION = "4.10.3"
TAGS = ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "wcag22aa", "best-practice"]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def audit(browser, path, axe):
    original = digest(path)
    server = ThreadingHTTPServer(("127.0.0.1", 0),
        partial(helpers.QuietHandler, directory=str(path.parent)))
    thread = Thread(target=server.serve_forever, daemon=True)
    thread.start()
    host = "127.0.0.1:" + str(server.server_port)
    context = None
    blocked, errors = [], []
    try:
        context = browser.new_context(service_workers="block")
        def route_request(route):
            url = urlsplit(route.request.url)
            if (url.scheme, url.netloc) == ("http", host):
                route.continue_()
            else:
                blocked.append(route.request.url)
                route.abort()
        context.route("**/*", route_request)
        page = context.new_page()
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        response = page.goto("http://" + host + "/" + path.name, wait_until="load", timeout=30000)
        if response is None or not response.ok:
            raise RuntimeError("Local HTML response failed")
        page.add_script_tag(path=str(axe))
        result = page.evaluate("""async tags => {
            return await axe.run(document, {runOnly: {type: 'tag', values: tags}});
        }""", TAGS)
        if result["testEngine"]["version"] != VERSION:
            raise ValueError("Unexpected axe runtime version")
        if digest(path) != original:
            raise ValueError("HTML changed during inspection")
        violations = result["violations"]
        return {"status": "violations" if violations else "no_violations_reported",
                "html_sha256": original, "axe": result,
                "blocked_external_requests": blocked, "page_errors": errors,
                "scope": "initial offline document state; external runtime blocked"}
    finally:
        if context is not None:
            context.close()
        server.shutdown()
        server.server_close()
        thread.join(timeout=5)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("directories", nargs="+", type=Path)
    ap.add_argument("--axe", required=True, type=Path, help="Pinned npm axe-core package directory")
    ap.add_argument("--output", required=True, type=Path)
    args = ap.parse_args()
    try:
        package = args.axe.resolve()
        metadata = json.loads((package / "package.json").read_text())
        if metadata.get("name") != "axe-core" or metadata.get("version") != VERSION:
            raise ValueError("Require axe-core@" + VERSION)
        axe = package / "axe.min.js"
        axe_hash = digest(axe)
        from playwright.sync_api import sync_playwright
        from importlib.metadata import version
    except (OSError, ValueError, ImportError) as exc:
        print("Prerequisite unavailable:", exc, file=sys.stderr)
        return 2
    report = {"axe_version": VERSION, "axe_sha256": axe_hash, "tags": TAGS,
              "playwright_version": version("playwright"), "cases": {}}
    cases = [(HERE / "html-fixtures/native-browser-control.html", None, True),
             (HERE / "html-fixtures/native-popover-control.html", None, True)]
    for directory in args.directories:
        directory = directory.resolve()
        static = json.loads((directory / "html-semantics.json").read_text())
        for backend in ("direct", "baked"):
            cases.append((directory / backend / "probe.html",
                          static.get(backend, {}).get("html_sha256"), False))
    try:
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(headless=True)
            report["chromium_version"] = browser.version
            try:
                for path, expected, control in cases:
                    try:
                        if not control and (not expected or digest(path) != expected):
                            raise ValueError("Missing/mismatched retained HTML evidence")
                        item = audit(browser, path, axe)
                    except Exception as exc:
                        item = {"status": "unavailable", "reason": str(exc)}
                    item["native_control"] = control
                    report["cases"][str(path)] = item
                    a = item.get("axe", {})
                    summary = {"violations": [{"id": r["id"], "impact": r["impact"],
                                               "nodes": len(r["nodes"])} for r in a.get("violations", [])],
                               "incomplete": [r["id"] for r in a.get("incomplete", [])],
                               "passes": len(a.get("passes", [])),
                               "inapplicable": len(a.get("inapplicable", []))}
                    print(path, item["status"], json.dumps(summary),
                          item.get("reason", ""), flush=True)
            finally:
                browser.close()
    except Exception as exc:
        report["launch_error"] = str(exc)
    args.output.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n")
    print("Axe report:", args.output)
    statuses = [r["status"] for r in report["cases"].values()]
    if "launch_error" in report or not statuses or "unavailable" in statuses:
        return 2
    # Both existing native controls deliberately include an unnamed image.
    # Preserve their raw violations; a known-negative control is not a
    # product regression or a reason to suppress that rule in generated HTML.
    return int(any(r["status"] == "violations" for r in report["cases"].values()
                   if not r["native_control"]))


if __name__ == "__main__":
    sys.exit(main())
