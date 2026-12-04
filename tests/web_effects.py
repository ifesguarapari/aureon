"""Benchmark de efeitos no Firefox e retomada offline após cache da PWA.
Servidor local em 8060, perfil de navegador isolado.
"""

from playwright.sync_api import sync_playwright
import json
import statistics
from pathlib import Path

READ = "()=>new Promise(r=>AureonStore.read(s=>r(JSON.parse(s))))"
FRAMES = """()=>new Promise(resolve=>{let t=performance.now(),a=[];function f(now){a.push(now-t);t=now;if(a.length<31)requestAnimationFrame(f);else resolve(a.slice(1))}requestAnimationFrame(f)})"""
with sync_playwright() as p:
    b = p.firefox.launch(headless=True, firefox_user_prefs={"webgl.force-enabled": True})
    context = b.new_context(viewport={"width": 1280, "height": 800})
    page = context.new_page()
    page.goto("http://127.0.0.1:8060", timeout=90000)
    page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
    initial = page.evaluate(READ)
    assert initial["ok"], initial
    page.mouse.click(640, 474)
    page.wait_for_timeout(1000)
    page.keyboard.press("Enter")
    page.bring_to_front()
    page.locator("#canvas").focus()
    baseline = page.evaluate(FRAMES)
    page.screenshot(path=".test-results/optimized-world.png")
    data = page.evaluate(READ)
    saved = json.loads(data["value"])
    saved["settings"]["reduced_effects"] = True
    page.evaluate(
        """data=>new Promise(r=>AureonStore.write(JSON.stringify(data),s=>r(s)))""", saved
    )
    page.reload(timeout=90000)
    page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
    data = page.evaluate(READ)
    assert json.loads(data["value"])["settings"]["reduced_effects"]
    page.wait_for_timeout(300)
    page.mouse.click(640, 536)
    page.bring_to_front()
    page.locator("#canvas").focus()
    reduced = page.evaluate(FRAMES)
    details = page.evaluate(
        """()=>{let gl=document.createElement('canvas').getContext('webgl2');let d=gl.getExtension('WEBGL_debug_renderer_info');return {visibility:document.visibilityState,focused:document.hasFocus(),renderer:d?gl.getParameter(d.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER)}}"""
    )
    await_ready = page.evaluate("()=>navigator.serviceWorker.ready.then(()=>true)")
    context.set_offline(True)
    page.reload(timeout=90000)
    page.wait_for_function('typeof AureonStore==="object"', timeout=90000)
    assert page.evaluate(READ)["ok"]
    result = {
        "browser": b.version,
        "normal_raf_ms": statistics.median(baseline),
        "reduced_raf_ms": statistics.median(reduced),
        "details": details,
        "offline_reload": True,
        "reduced_settings_restored": True,
    }
    Path(".test-results/effects-benchmark.json").write_text(json.dumps(result, indent=2))
    print(json.dumps(result), flush=True)
    b.close()
