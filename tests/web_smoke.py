"""Ciclo real da revisão PDF/XLSX, com leitura do IndexedDB e perfil isolado."""

import argparse
import json
from pathlib import Path
import time
from playwright.sync_api import sync_playwright

parser = argparse.ArgumentParser()
parser.add_argument("--browser", choices=["chromium", "firefox"], default="chromium")
parser.add_argument("--url", default="http://127.0.0.1:8060")
parser.add_argument(
    "--role", choices=["farmer", "smith", "tailor", "carpenter"], default="carpenter"
)
parser.add_argument("--storage-blocked", action="store_true")
parser.add_argument("--legacy", action="store_true")
parser.add_argument("--select-only", action="store_true")
args = parser.parse_args()
out = Path(".test-results")
out.mkdir(exist_ok=True)
catalog = {
    item["id"]: item for item in json.loads(Path("data/transactions.json").read_text())["events"]
}
READ = """() => new Promise(resolve => AureonStore.read(s => {
 const response=JSON.parse(s); if(!response.ok) throw new Error(response.error);
 resolve(response.value?JSON.parse(response.value):null);
}))"""


def saved(page):
    return page.evaluate(READ)


def wait_state(page, predicate, seconds=15):
    end = time.monotonic() + seconds
    last = None
    while time.monotonic() < end:
        last = saved(page)
        if last and predicate(last):
            return last
        page.wait_for_timeout(150)
    page.screenshot(path=str(out / f"v2-{args.browser}-failure.png"))
    raise AssertionError(f"Estado esperado não apareceu: {last}")


def choose_and_start(page):
    index = ["farmer", "smith", "tailor", "carpenter"].index(args.role)
    if index != 3:
        page.mouse.click(640, 410)
        page.wait_for_timeout(500)
        page.mouse.click(520, 449 + 22 * index)
        page.wait_for_timeout(500)
    page.mouse.click(640, 474)
    page.wait_for_timeout(300)


with sync_playwright() as p:
    launch = {"headless": True}
    if args.browser == "chromium":
        launch["args"] = ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
    else:
        launch["firefox_user_prefs"] = {"webgl.force-enabled": True}
    browser = getattr(p, args.browser).launch(**launch)
    context = browser.new_context(viewport={"width": 1280, "height": 800})
    page = context.new_page()
    errors, external = [], []
    page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on(
        "request",
        lambda request: external.append(request.url)
        if not request.url.startswith(args.url)
        else None,
    )
    if args.storage_blocked:
        page.add_init_script("""(() => {
         const open=IDBFactory.prototype.open;
         IDBFactory.prototype.open=function(name,...options){
          if(name==='aureon-local') throw new DOMException('Blocked for test','SecurityError');
          return open.call(this,name,...options);
         };
        })()""")
    page.goto(args.url, timeout=90000)
    page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
    page.wait_for_timeout(500)
    if args.storage_blocked:
        response = page.evaluate("()=>new Promise(r=>AureonStore.read(s=>r(JSON.parse(s))))")
        assert not response["ok"]
        choose_and_start(page)
        page.wait_for_timeout(750)
        page.keyboard.press("Enter")
        page.screenshot(path=str(out / "v2-storage-blocked.png"))
        assert not errors, errors
        print("BROWSER: armazenamento bloqueado tratado", flush=True)
        browser.close()
        raise SystemExit(0)
    assert saved(page) is None
    if args.legacy:
        legacy = {
            "schema_version": 1,
            "state": {"day": 8},
            "best_score": 15,
            "settings": {"volume": 0.4, "muted": True, "reduced_effects": True},
        }
        page.evaluate(
            "data=>new Promise(r=>AureonStore.write(JSON.stringify(data),s=>r(s)))", legacy
        )
        page.reload(timeout=90000)
        page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
        assert saved(page)["schema_version"] == 1
        page.wait_for_timeout(400)
    print("BROWSER: escolher " + args.role, flush=True)
    choose_and_start(page)
    if args.legacy:
        page.wait_for_timeout(250)
        page.keyboard.press("Enter")  # confirmação de substituição com backup
    first = wait_state(
        page, lambda data: data["schema_version"] == 2 and data["state"]["role"] == args.role
    )
    assert first["state"]["money"] == 2500 and first["state"]["events"] == ["intro"]
    assert sum(first["state"]["npc_money"].values()) + first["state"]["money"] == 10000
    page.keyboard.press("Enter")  # tutorial do carteiro
    page.wait_for_timeout(200)
    if args.legacy:
        backup = page.evaluate("""()=>new Promise(resolve=>{
         let open=indexedDB.open('aureon-local',1);open.onsuccess=()=>{
          let q=open.result.transaction('progress').objectStore('progress').get('backup-schema-1');
          q.onsuccess=()=>resolve(JSON.parse(q.result));};})""")
        assert backup == legacy
        assert first["settings"] == legacy["settings"] and first["best_score"] == 15
    if args.select_only:
        page.wait_for_timeout(600)
        page.locator("#canvas").focus()
        page.mouse.click(100, 700)
        page.keyboard.down("ArrowRight")
        page.wait_for_timeout(800)
        page.keyboard.up("ArrowRight")
        page.mouse.click(1210, 760)
        moved = wait_state(page, lambda data: data["state"]["position"][0] > 470)
        assert moved["state"]["role"] == args.role
        page.screenshot(path=str(out / f"v2-selection-{args.role}.png"))
        assert not errors, errors
        (out / f"v2-selection-{args.role}-report.json").write_text(
            json.dumps(
                {
                    "browser": browser.version,
                    "role": args.role,
                    "control_verified": True,
                    "console_errors": errors,
                },
                indent=2,
            )
        )
        print("BROWSER: seleção e controle de " + args.role + " passaram", flush=True)
        browser.close()
        raise SystemExit(0)
    # A ação fica fixa na base do painel, independentemente da altura da descrição.
    page.mouse.click(1080, 590)
    page.wait_for_timeout(200)
    page.keyboard.press("Enter")
    purchase_id = first["state"]["purchases"][0]
    bought = wait_state(page, lambda data: purchase_id in data["state"]["completed"])
    purchase = catalog[purchase_id]
    assert bought["state"]["money"] == 2500 - purchase["price_minor"]
    assert bought["state"]["wellbeing"] == 5000 + purchase["wellbeing_units"]
    assert bought["state"]["resources"] == bought["state"]["prestige"] == 5000
    print("BROWSER: compra exata", flush=True)
    # Aproxima-se do poço; o corpo do poço impede atravessar seu centro.
    page.keyboard.down("w")
    page.wait_for_timeout(400)
    page.keyboard.up("w")
    page.mouse.move(1120, 340)
    page.mouse.wheel(0, -2000)
    page.wait_for_timeout(200)
    page.mouse.click(1080, 276)  # aba Vendas
    page.wait_for_timeout(250)
    page.screenshot(path=str(out / f"v2-{args.browser}-{args.role}-sales.png"))
    page.mouse.click(1080, 590)
    page.wait_for_timeout(200)
    page.keyboard.press("Enter")
    sale_id = next(id for queue in first["state"]["intentions"].values() for id in queue)
    sold = wait_state(page, lambda data: sale_id in data["state"]["completed"])
    sale = catalog[sale_id]
    assert sold["state"]["money"] == bought["state"]["money"] + sale["price_minor"]
    assert sold["state"]["resources"] == 5000 - sale["resource_cost_units"]
    assert sold["state"]["wellbeing"] == bought["state"]["wellbeing"]
    assert sold["state"]["prestige"] == 5000
    print("BROWSER: venda exata", flush=True)
    page.mouse.click(1080, 672)
    second = wait_state(page, lambda data: data["state"]["day"] == 2)
    assert second["state"]["events"] == ["intro", "isolation"]
    assert second["state"]["money"] == sold["state"]["money"]
    # O callback do IndexedDB pode anteceder a renderização/foco do popup nativo.
    page.wait_for_timeout(750)
    page.keyboard.press("Enter")  # notícia de isolamento
    page.wait_for_timeout(500)
    old_wish = second["state"]["purchases"][0]
    page.mouse.click(1080, 672)
    third = wait_state(page, lambda data: data["state"]["day"] == 3)
    assert old_wish in third["state"]["purchases"]
    page.reload(timeout=90000)
    page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
    assert saved(page) == third
    page.wait_for_timeout(300)
    page.mouse.click(640, 536)  # Continuar
    page.wait_for_timeout(200)
    page.screenshot(path=str(out / f"v2-{args.browser}-{args.role}-world.png"))
    assert saved(page) == third
    assert not errors, errors
    assert not external, external
    report = {
        "browser": browser.version,
        "role": args.role,
        "checks": [
            "selection",
            "tutorial",
            "buy",
            "well-sale",
            "day2",
            "pending",
            "reload",
            "continue",
        ],
        "legacy_backup": args.legacy,
        "console_errors": errors,
        "external_requests": external,
        "final_state": third,
    }
    (out / f"v2-{args.browser}-{args.role}-report.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False)
    )
    print(
        "BROWSER: ciclo, filas e retomada passaram; " + browser.version + " / " + args.role,
        flush=True,
    )
    browser.close()
