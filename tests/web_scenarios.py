"""Verifica chuva, preços compostos e dia 30 na UI, usando saves de teste validados."""

import json
from pathlib import Path
import time
from playwright.sync_api import sync_playwright

OUT = Path(".test-results")
fixtures = json.loads((OUT / "revision-fixtures.json").read_text())
READ = """()=>new Promise(r=>AureonStore.read(s=>{let a=JSON.parse(s);r(JSON.parse(a.value))}))"""
WRITE = """data=>new Promise(r=>AureonStore.write(JSON.stringify(data),s=>r(JSON.parse(s))))"""
roles = ["farmer", "smith", "tailor", "carpenter"]


def wait_saved(page, predicate):
    end = time.monotonic() + 12
    last = None
    while time.monotonic() < end:
        last = page.evaluate(READ)
        if predicate(last):
            return last
        page.wait_for_timeout(100)
    page.screenshot(path=str(OUT / "v2-scenario-failure.png"))
    raise AssertionError(last)


with sync_playwright() as p:
    browser = p.firefox.launch(headless=True, firefox_user_prefs={"webgl.force-enabled": True})
    page = browser.new_page(viewport={"width": 1280, "height": 800})
    errors = []
    page.on(
        "console", lambda message: errors.append(message.text) if message.type == "error" else None
    )
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto("http://127.0.0.1:8060", timeout=90000)
    page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
    results = []
    for name in [role + "-rain" for role in roles] + ["buy-15", "buy-20", "sell-20", "finish-30"]:
        # Pausar antes de substituir o save impede a gravação periódica da cena anterior.
        if results:
            page.mouse.click(1210, 760)
            page.wait_for_timeout(400)
            page.evaluate(READ)
        before = fixtures[name]
        assert page.evaluate(WRITE, before)["ok"]
        page.reload(timeout=90000)
        page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
        assert page.evaluate(READ) == before
        page.wait_for_timeout(250)
        page.mouse.click(640, 536)
        page.wait_for_timeout(350)
        if name == "finish-30":
            page.mouse.click(1080, 672)
            after = wait_saved(page, lambda save: save["state"]["status"] == "won")
            assert after["state"]["day"] == 30
            page.screenshot(path=str(OUT / "v2-finish-day30.png"))
        elif name.startswith("buy-"):
            page.mouse.click(1080, 590)
            page.wait_for_timeout(300)
            page.screenshot(path=str(OUT / f"v2-quote-{name}.png"))
            page.keyboard.press("Enter")
            after = wait_saved(
                page, lambda save: "carpenter-farmer-08" in save["state"]["completed"]
            )
            expected = 60 if name == "buy-15" else 66
            assert after["state"]["money"] == before["state"]["money"] - expected
            assert after["state"]["ledger"][-1]["market_price"] == 60
        else:
            page.locator("#canvas").focus()
            page.mouse.click(100, 700)
            page.keyboard.down("w")
            page.wait_for_timeout(500)
            page.keyboard.up("w")
            page.mouse.click(1080, 276)
            page.wait_for_timeout(300)
            page.mouse.click(1080, 590)
            page.wait_for_timeout(300)
            page.keyboard.press("Enter")
            pending = next(
                id
                for role in roles
                if role in before["state"]["intentions"]
                for id in before["state"]["intentions"][role]
            )
            after = wait_saved(page, lambda save: pending in save["state"]["completed"])
            if name == "sell-20":
                assert after["state"]["money"] == before["state"]["money"] + 54
                assert after["state"]["ledger"][-1]["tax"] == 6
            elif name != "carpenter-rain":
                assert after["state"]["resources"] == before["state"]["resources"] == 10000
            else:
                assert after["state"]["resources"] < before["state"]["resources"]
        results.append(name)
        print("WEB SCENARIO: " + name + " passou", flush=True)
    assert not errors, errors
    (OUT / "v2-scenarios-report.json").write_text(
        json.dumps(
            {"browser": browser.version, "cases": results, "console_errors": errors}, indent=2
        )
    )
    browser.close()
