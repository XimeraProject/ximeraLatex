#!/usr/bin/env python3
"""Bounded ordinary MathJax rendering probe; not a Ximera runtime test."""
import argparse
from functools import partial
import hashlib
from http.server import ThreadingHTTPServer
import importlib.util
import json
from pathlib import Path
import sys
from threading import Thread
from urllib.parse import unquote, urlsplit

sys.dont_write_bytecode = True
here = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("browser_helpers", here / "check-html-browser.py")
helpers = importlib.util.module_from_spec(spec)
spec.loader.exec_module(helpers)

PREFIX = "https://cdn.jsdelivr.net/npm/mathjax@3/"
VERSION = "3.2.2"


def inspect(browser, path, package):
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    server = ThreadingHTTPServer(("127.0.0.1", 0),
        partial(helpers.QuietHandler, directory=str(path.parent)))
    thread = Thread(target=server.serve_forever, daemon=True)
    thread.start()
    origin = "http://127.0.0.1:" + str(server.server_port)
    blocked, local_assets, errors = [], {}, []
    context = None
    try:
        context = browser.new_context(service_workers="block")
        def route_request(route):
            url = route.request.url
            parsed = urlsplit(url)
            if (parsed.scheme, parsed.netloc) == ("http", "127.0.0.1:" + str(server.server_port)):
                route.continue_()
            elif url.startswith(PREFIX):
                relative = unquote(urlsplit(url[len(PREFIX):]).path)
                asset = (package / relative).resolve()
                if asset.is_relative_to(package) and asset.is_file():
                    local_assets[relative] = hashlib.sha256(asset.read_bytes()).hexdigest()
                    route.fulfill(path=str(asset), headers={"access-control-allow-origin": "*"})
                else:
                    blocked.append(url)
                    route.abort()
            else:
                blocked.append(url)
                route.abort()
        context.route("**/*", route_request)
        page = context.new_page()
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        response = page.goto(origin + "/" + path.name, wait_until="load", timeout=30000)
        if response is None or not response.ok:
            raise RuntimeError("Local HTML response failed")
        page.wait_for_function("!!(window.MathJax && MathJax.startup && MathJax.startup.promise)", timeout=15000)
        version = page.evaluate("async () => { await MathJax.startup.promise; return MathJax.version; }")
        if version != VERSION:
            raise ValueError("Unexpected MathJax runtime version: " + str(version))
        # The first two containers correspond to the ordinary inline and
        # display expressions in both fixtures. Do not assess later answer math.
        records = page.locator("mjx-container").evaluate_all("""nodes => nodes.map(n => {
          const math = n.querySelector('mjx-assistive-mml math');
          return {display: n.getAttribute('display'), jax: n.getAttribute('jax'),
                  assistive_tags: math ? [...math.querySelectorAll('*')].map(e => e.localName) : [],
                  assistive_text: math ? math.textContent : null,
                  assistive_mathml: math ? math.outerHTML : null,
                  errors: [...n.querySelectorAll('mjx-merror, merror')].map(e => e.textContent)};
        })""")
        first = records[0] if records else {}
        second = records[1] if len(records) > 1 else {}
        a = set(first.get("assistive_tags", []))
        b = set(second.get("assistive_tags", []))
        checks = {
            "ordinary_expressions_rendered": len(records) >= 2 and
                first.get("jax") == "CHTML" and second.get("jax") == "CHTML",
            "inline_fraction_root_power": {"mfrac", "mroot", "msup"} <= a,
            "display_sum_limits": bool(b & {"munderover", "msubsup"}) and
                "∑" in (second.get("assistive_text") or ""),
            "ordinary_math_no_error_nodes": len(records) >= 2 and
                not first.get("errors") and not second.get("errors"),
        }
        cdp = context.new_cdp_session(page)
        cdp.send("Accessibility.enable")
        cdp.send("DOM.enable")
        ax = helpers.ax_summary(cdp, "mjx-assistive-mml math")
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError("HTML changed during inspection")
        return {"status": "pass" if all(checks.values()) else "fail",
                "checks": checks, "mathjax_version": version, "html_sha256": digest,
                "ordinary_math": records[:2], "other_container_count": max(0, len(records)-2),
                "other_container_errors": [r["errors"] for r in records[2:] if r["errors"]],
                "mathml_ax_observations": ax[:2], "blocked_external_requests": blocked,
                "local_mathjax_assets": local_assets, "page_errors": errors,
                "scope": "ordinary MathJax only; answer and server runtime excluded"}
    finally:
        if context is not None:
            context.close()
        server.shutdown()
        server.server_close()
        thread.join(timeout=5)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("directories", nargs="+", type=Path)
    ap.add_argument("--mathjax", required=True, type=Path,
                    help="Pinned npm mathjax package directory")
    ap.add_argument("--output", required=True, type=Path)
    args = ap.parse_args()
    package = args.mathjax.resolve()
    try:
        metadata = json.loads((package / "package.json").read_text())
        if metadata.get("name") != "mathjax" or metadata.get("version") != VERSION:
            raise ValueError("Require mathjax@" + VERSION)
        if not (package / "es5/tex-chtml-full.js").is_file():
            raise ValueError("Missing MathJax full component")
        from playwright.sync_api import sync_playwright
        from importlib.metadata import version
    except (OSError, ValueError, ImportError) as exc:
        print("Prerequisite unavailable:", exc, file=sys.stderr)
        return 2
    report = {"package_version": VERSION, "playwright_version": version("playwright"),
              "cases": {}}
    cases = [(here / "html-fixtures/mathjax-control.html", None)]
    for directory in args.directories:
        directory = directory.resolve()
        provenance = (directory / "provenance.txt").read_text()
        if "fixture_profile=math-responses" not in provenance.splitlines():
            ap.error("Require math-responses profile: " + str(directory))
        static = json.loads((directory / "html-semantics.json").read_text())
        for backend in ("direct", "baked"):
            cases.append((directory / backend / "probe.html",
                          static.get(backend, {}).get("html_sha256")))
    try:
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(headless=True)
            report["chromium_version"] = browser.version
            try:
                for i, (path, expected) in enumerate(cases):
                    try:
                        if i and (not expected or hashlib.sha256(path.read_bytes()).hexdigest() != expected):
                            raise ValueError("Missing/mismatched retained HTML evidence")
                        result = inspect(browser, path, package)
                    except Exception as exc:
                        result = {"status": "unavailable", "reason": str(exc)}
                    report["cases"][str(path)] = result
                    print(path, result["status"], json.dumps(result.get("checks", {})),
                          result.get("reason", ""), flush=True)
            finally:
                browser.close()
    except Exception as exc:
        report["launch_error"] = str(exc)
    args.output.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n")
    print("MathJax report:", args.output)
    statuses = [r["status"] for r in report["cases"].values()]
    if "launch_error" in report or not statuses or "unavailable" in statuses:
        return 2
    # A failing ordinary native control prevents attribution to Ximera.
    if statuses[0] != "pass":
        print("Native MathJax control failed: compare dependency/configuration before attribution.")
    return int("fail" in statuses)


if __name__ == "__main__":
    sys.exit(main())
