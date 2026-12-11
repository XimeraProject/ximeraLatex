#!/usr/bin/env python3
"""Offline Chromium AX-tree and keyboard checks for retained generated HTML.

Requires Python Playwright and a compatible Chromium. This is an automated
browser probe, not screen-reader testing or a deployed Ximera runtime audit.
"""
import argparse
from functools import partial
import hashlib
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import sys
from threading import Thread
from urllib.parse import urlsplit


class QuietHandler(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def ax_property(node, key):
    return node.get(key, {}).get("value")


def ax_summary(cdp, selector):
    root = cdp.send("DOM.getDocument", {"depth": 0})["root"]["nodeId"]
    ids = cdp.send("DOM.querySelectorAll", {"nodeId": root, "selector": selector})["nodeIds"]
    tree = cdp.send("Accessibility.getFullAXTree")["nodes"]
    by_backend = {n.get("backendDOMNodeId"): n for n in tree
                  if n.get("backendDOMNodeId") is not None}
    result = []
    for node_id in ids:
        backend = cdp.send("DOM.describeNode", {"nodeId": node_id})["node"]["backendNodeId"]
        ax = by_backend.get(backend)
        result.append({"backend_node": backend, "present": ax is not None,
                       "ignored": ax.get("ignored") if ax else None,
                       "role": ax_property(ax, "role") if ax else None,
                       "name": ax_property(ax, "name") if ax else None})
    return result


def disclosure(page, label):
    return page.locator("summary").filter(has_text=label)


def observe_tab_order(page, targets):
    seen = set()
    order = []
    for _ in range(40):
        page.keyboard.press("Tab")
        order.append(page.evaluate("""() => {
            const el = document.activeElement;
            return {tag: el.tagName, text: (el.textContent || '').trim().slice(0, 100),
                    aria_label: el.getAttribute('aria-label')};
        }"""))
        for name, locator in targets.items():
            if locator.count() == 1 and locator.evaluate("(el) => el === document.activeElement"):
                seen.add(name)
        if len(seen) == len(targets):
            break
    return order, seen


def toggle_disclosure(locator):
    if locator.count() != 1:
        return {"status": "fail", "reason": "Expected one summary"}
    initial = locator.evaluate("(el) => el.parentElement.open")
    locator.focus()
    locator.press("Enter")
    after_enter = locator.evaluate("(el) => el.parentElement.open")
    locator.press("Space")
    after_space = locator.evaluate("(el) => el.parentElement.open")
    focused = locator.evaluate("(el) => el === document.activeElement")
    return {"status": "pass" if not initial and after_enter and not after_space else "fail",
            "initial": initial, "after_enter": after_enter,
            "after_space": after_space, "focus_retained": focused}


def toggle_note(locator):
    if locator.count() != 1:
        return {"status": "fail", "reason": "Expected one footnote button"}

    def state():
        return locator.evaluate("""el => {
            const id = el.getAttribute('aria-controls') || el.getAttribute('popovertarget');
            const target = id && document.getElementById(id);
            return {expanded: el.getAttribute('aria-expanded'),
                    visible: !!(target && target.getClientRects().length &&
                        getComputedStyle(target).visibility !== 'hidden')};
        }""")
    initial = state()
    locator.focus()
    locator.press("Enter")
    opened = state()
    locator.press("Space")
    closed = state()
    focused = locator.evaluate("(el) => el === document.activeElement")
    good = initial == {"expanded": "false", "visible": False} and \
           opened == {"expanded": "true", "visible": True} and \
           closed == {"expanded": "false", "visible": False}
    return {"status": "pass" if good else "fail", "initial": initial,
            "after_enter": opened, "after_space": closed, "focus_retained": focused}


def toggle_popover(locator, page):
    """Use native popover state, not an explicit aria-expanded attribute."""
    if locator.count() != 1:
        return {"status": "fail", "reason": "Expected one popover trigger"}

    def state():
        return locator.evaluate("""el => {
            const target = document.getElementById(el.getAttribute('popovertarget'));
            return {valid: !!target && target.getAttribute('popover') === 'auto',
                    open: !!target && target.matches(':popover-open'),
                    visible: !!target && !!target.getClientRects().length};
        }""")
    initial = state()
    locator.focus()
    locator.press("Enter")
    opened = state()
    locator.press("Space")
    closed = state()
    locator.press("Enter")
    reopened = state()
    page.keyboard.press("Escape")
    escaped = state()
    focused = locator.evaluate("(el) => el === document.activeElement")
    hidden = {"valid": True, "open": False, "visible": False}
    shown = {"valid": True, "open": True, "visible": True}
    good = initial == hidden and opened == shown and closed == hidden and \
           reopened == shown and escaped == hidden and focused
    return {"status": "pass" if good else "fail", "initial": initial,
            "after_enter": opened, "after_space": closed,
            "reopened": reopened, "after_escape": escaped, "focus_retained": focused}


def inspect(page, context, profile):
    cdp = context.new_cdp_session(page)
    cdp.send("Accessibility.enable")
    cdp.send("DOM.enable")
    images = ax_summary(cdp, '[role="img"]')
    summaries = ax_summary(cdp, "summary")
    buttons = ax_summary(cdp, 'button[aria-label^="Footnote "]')
    expected_count = 3 if profile.startswith("native") else 2

    def named(index, marker):
        return len(images) > index and images[index]["present"] and \
            not images[index]["ignored"] and images[index]["role"] == "image" and \
            images[index]["name"] == marker

    checks = {"image_count": len(images) == expected_count,
              "legacy_computed_name": named(0, "LegacyDescriptionMarker"),
              "modern_computed_name": named(1, "ModernDescriptionMarker")}
    if profile.startswith("native"):
        checks["negative_missing_label_control"] = len(images) == 3 and \
            not (images[2]["name"] or "").strip()

    targets = {"alt_disclosure": disclosure(page, "Show Alt Text")}
    if profile != "image-labels":
        targets["foldable"] = disclosure(page, "ExplanationMarker")
        targets["footnote"] = page.locator('button[aria-label="Footnote 1"]')
    order, seen = observe_tab_order(page, targets)
    interactions = {}
    for key, locator in targets.items():
        if key == "footnote":
            interactions[key] = (toggle_popover(locator, page) if profile in ("online-popover", "native-popover")
                                 else toggle_note(locator))
        else:
            interactions[key] = toggle_disclosure(locator)
        checks[key + "_tab_reachable"] = key in seen
        checks[key + "_keyboard_toggle"] = interactions[key]["status"] == "pass"
    # A focusable summary can still be ignored in the browser AX tree.
    checks["summary_ax_exposure"] = len(summaries) == (1 if profile == "image-labels" else 2) and \
        all(n["present"] and not n["ignored"] and bool(n["name"]) for n in summaries)
    if profile != "image-labels":
        checks["footnote_ax_exposure"] = len(buttons) == 1 and \
            buttons[0]["present"] and not buttons[0]["ignored"] and \
            buttons[0]["role"] == "button" and buttons[0]["name"] == "Footnote 1"

    return {"status": "pass" if all(checks.values()) else "fail", "checks": checks,
            "images_closed": images, "summaries_closed": summaries,
            "footnote_buttons_closed": buttons, "tab_order": order,
            "interactions": interactions}


def run_page(browser, path, profile):
    # Only this disposable localhost server is reachable. No external assets,
    # MathJax CDN, production scripts, grading or course server are required.
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    server = ThreadingHTTPServer(("127.0.0.1", 0),
                                 partial(QuietHandler, directory=str(path.parent)))
    thread = Thread(target=server.serve_forever, daemon=True)
    thread.start()
    origin = "http://127.0.0.1:" + str(server.server_port)
    context = None
    blocked, errors = [], []
    try:
        context = browser.new_context(service_workers="block")
        def route_request(route):
            url = urlsplit(route.request.url)
            if (url.scheme, url.netloc) == ("http", "127.0.0.1:" + str(server.server_port)):
                route.continue_()
            else:
                blocked.append(route.request.url)
                route.abort()
        context.route("**/*", route_request)
        page = context.new_page()
        page.on("pageerror", lambda exc: errors.append(str(exc)))
        response = page.goto(origin + "/" + path.name, wait_until="load", timeout=30000)
        if response is None or not response.ok:
            raise RuntimeError("Local HTML response failed")
        result = inspect(page, context, profile)
        result.update(html_sha256=digest, blocked_external_requests=blocked,
                      page_errors=errors)
        if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
            raise RuntimeError("HTML changed during inspection")
        return result
    finally:
        if context is not None:
            context.close()
        server.shutdown()
        server.server_close()
        thread.join(timeout=5)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("directories", nargs="+", type=Path)
    ap.add_argument("--output", required=True, type=Path)
    ap.add_argument("--executable", help="Optional explicit Chromium executable")
    args = ap.parse_args()
    try:
        from playwright.sync_api import sync_playwright
    except ImportError:
        print("Playwright unavailable. Use a dedicated Python venv.", file=sys.stderr)
        return 2
    from importlib.metadata import version
    report = {"playwright_version": version("playwright"), "cases": {}}
    cases = [(Path(__file__).resolve().parent / "html-fixtures/native-browser-control.html", "native", None)]
    for directory in args.directories:
        directory = directory.resolve()
        static = json.loads((directory / "html-semantics.json").read_text())
        provenance = (directory / "provenance.txt").read_text()
        profiles = [line.split("=", 1)[1] for line in provenance.splitlines()
                    if line.startswith("fixture_profile=")]
        profile = profiles[0] if profiles else "online-semantics"
        if profile not in ("online-semantics", "image-labels", "online-popover"):
            ap.error("Unexpected fixture profile: " + profile)
        if profile == "online-popover" and not any(c[1] == "native-popover" for c in cases):
            cases.append((Path(__file__).resolve().parent / "html-fixtures/native-popover-control.html", "native-popover", None))
        for backend in ("direct", "baked"):
            cases.append((directory / backend / "probe.html", profile,
                          static.get(backend, {}).get("html_sha256")))
    try:
        with sync_playwright() as playwright:
            options = {"executable_path": args.executable} if args.executable else {}
            browser = playwright.chromium.launch(headless=True, **options)
            report["chromium_version"] = browser.version
            try:
                for path, profile, expected_hash in cases:
                    try:
                        if not profile.startswith("native") and (not expected_hash or
                                hashlib.sha256(path.read_bytes()).hexdigest() != expected_hash):
                            raise ValueError("Missing/mismatched retained HTML evidence")
                        result = run_page(browser, path, profile)
                    except Exception as exc:
                        result = {"status": "unavailable", "reason": str(exc)}
                    result["profile"] = profile
                    report["cases"][str(path)] = result
                    print(str(path), json.dumps(result, ensure_ascii=False), flush=True)
            finally:
                browser.close()
    except Exception as exc:
        report["launch_error"] = str(exc)
    args.output.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print("Browser report:", args.output)
    statuses = [r["status"] for r in report["cases"].values()]
    return 2 if "launch_error" in report or not statuses or "unavailable" in statuses else int("fail" in statuses)


if __name__ == "__main__":
    sys.exit(main())
