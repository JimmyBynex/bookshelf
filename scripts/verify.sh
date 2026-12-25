#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${1:-http://localhost:8765}"

echo "==> 1. Checking LLM endpoints UTF-8 & HTTP 200..."
for ep in llms.txt llms-full.txt catalog.json; do
  headers=$(curl -sS -D - -o /dev/null "$BASE_URL/$ep")
  echo "$headers" | grep -qi "200 OK" || { echo "FAIL: $ep not 200"; exit 1; }
  echo "$headers" | grep -qi "charset=utf-8" || { echo "FAIL: $ep missing charset=utf-8"; exit 1; }
done
echo "    OK: llms.txt, llms-full.txt, catalog.json (200 + UTF-8)"

echo "==> 2. Running ego-browser automated visual & geometry regression checks..."
ego-browser nodejs <<EOF
const BASE = "${BASE_URL}/prototype/";
const task = await createTaskSpace("bookshelf-regression-check");
const page = task.page("p1");

const failures = [];
const assert = (cond, msg) => {
  if (!cond) failures.push(msg);
  else console.log("    PASS:", msg);
};

try {
  // ---------- Desktop 1440x900 ----------
  await page.cdp("Emulation.setDeviceMetricsOverride", {
    width: 1440, height: 900, deviceScaleFactor: 2, mobile: false
  });
  await page.goto(BASE + "?book=3");
  await page.evaluate(() => {
    window.__errs = [];
    window.addEventListener("error", (e) => window.__errs.push(e.message));
    window.addEventListener("unhandledrejection", (e) => window.__errs.push(String(e.reason)));
  });
  await page.waitForTimeout(1000);

  const deskShelf = await page.evaluate(() => {
    const dbg = window.__bookshelfDebug;
    const c = document.getElementById("webglCanvas");
    return {
      ready: c.classList.contains("is-ready"),
      state: dbg.getState(),
      left1: dbg.getBookTextures(1),
      center: dbg.getBookTextures(2),
      right1: dbg.getBookTextures(3),
      right2: dbg.getBookTextures(4),
      restCollisions: dbg.checkShelfCollisions(),
      errs: window.__errs
    };
  });

  assert(deskShelf.errs.length === 0, "Desktop zero JS errors (" + deskShelf.errs.join("; ") + ")");
  assert(deskShelf.ready, "Desktop first-paint canvas ready");
  assert(deskShelf.center.hasFront && deskShelf.center.hasSpine && deskShelf.center.hasBack, "Active book has front + spine + back textures");
  assert(deskShelf.right1.hasBack && deskShelf.right2.hasBack, "Right-side shelf books have back covers loaded");
  assert(deskShelf.left1.hasFront && deskShelf.left1.hasSpine, "Left-side shelf books have front + spine loaded");
  assert(deskShelf.restCollisions.length === 0, "Desktop resting shelf zero 3D collisions");

  // First-screen full coverage, viewport overscan & title clearance on 1440x900 AND short/wide 1600x740
  const edgeCov1440 = await page.evaluate(() => window.__bookshelfDebug.getViewportCoverage());
  assert(edgeCov1440.missingVisible.length === 0, "1440px viewport + overscan books all visible (no edge pop)");
  assert(edgeCov1440.missingTex.length === 0, "1440px first-screen all visible books textured without swiping (" + edgeCov1440.missingTex.join(",") + ")");
  assert(edgeCov1440.titleClearancePx >= 18, "1440x900 book sits cleanly below title ribbon (gap " + edgeCov1440.titleClearancePx + "px)");

  await page.cdp("Emulation.setDeviceMetricsOverride", {
    width: 1600, height: 740, deviceScaleFactor: 2, mobile: false
  });
  await page.waitForTimeout(800);
  const edgeCov1600 = await page.evaluate(() => window.__bookshelfDebug.getViewportCoverage());
  assert(edgeCov1600.missingVisible.length === 0, "1600x740 wide/short screen overscan books all visible (no edge pop)");
  assert(edgeCov1600.missingTex.length === 0, "1600x740 wide/short screen all visible books textured without swiping (" + edgeCov1600.missingTex.join(",") + ")");
  assert(edgeCov1600.titleClearancePx >= 14, "1600x740 wide/short screen book never overlaps title ribbon (gap " + edgeCov1600.titleClearancePx + "px)");
  await page.cdp("Emulation.setDeviceMetricsOverride", {
    width: 1440, height: 900, deviceScaleFactor: 2, mobile: false
  });
  await page.waitForTimeout(150);

  // Mid-turn 3D OBB collision & zero-wobble constant-span sweep (2.0..3.0 + 3-book ripple)
  const midTurnHits = [];
  const outerSpans = [];
  for (const pos of [2.0, 2.25, 2.5, 2.75, 3.0]) {
    await page.evaluate((p) => window.__bookshelfDebug.setShelfPos(p), pos);
    await page.waitForTimeout(40);
    const res = await page.evaluate(() => ({
      hits: window.__bookshelfDebug.checkShelfCollisions(),
      span: window.__bookshelfDebug.getBookSpan(0, 6)
    }));
    if (res.hits.length) midTurnHits.push({ pos, hits: res.hits });
    outerSpans.push(res.span);
  }
  await page.evaluate(() => window.__bookshelfDebug.setShelfPos(3.0, { 2: 0.3, 3: 0.4, 4: 0.3 }));
  await page.waitForTimeout(30);
  const rippleRes = await page.evaluate(() => ({
    hits: window.__bookshelfDebug.checkShelfCollisions(),
    span: window.__bookshelfDebug.getBookSpan(0, 6)
  }));
  if (rippleRes.hits.length) midTurnHits.push({ pos: "3-book-ripple", hits: rippleRes.hits });
  outerSpans.push(rippleRes.span);

  const spanDrift = Math.max(...outerSpans) - Math.min(...outerSpans);
  assert(midTurnHits.length === 0, "Desktop mid-turn & 3-book ripple zero 3D OBB collisions");
  assert(spanDrift < 0.002, "Surrounding books rock-steady constant span during turn & ripple (drift " + spanDrift.toFixed(4) + ")");
  await page.evaluate(() => window.__bookshelfDebug.setShelfPos(2));
  await page.waitForTimeout(120);

  // Enter detail -> verify title centered directly above oil painting & 52 entries built
  await page.click("css=#anchorDetailBtn");
  await page.waitForTimeout(1350);
  const deskDetail = await page.evaluate(() => {
    const dbg = window.__bookshelfDebug;
    const s = document.getElementById("stageSlot").getBoundingClientRect();
    const n = document.querySelector(".ribbon-item.is-active .ribbon-name").getBoundingClientRect();
    return {
      state: dbg.getState(),
      entries: document.querySelectorAll(".detail-book-entry").length,
      titleDiffPx: Math.abs((n.left + n.width / 2) - (s.left + s.width / 2)),
      errs: window.__errs
    };
  });
  assert(deskDetail.state.state === "settled", "Desktop enters settled detail state");
  assert(deskDetail.entries === 52, "All 52 detail book entries built lazily");
  assert(deskDetail.titleDiffPx < 1.5, "Desktop detail title centered above oil painting (diff " + deskDetail.titleDiffPx.toFixed(2) + "px)");

  // Exit detail -> verify clean return to shelf & siblings risen back
  await page.click("css=#backBtn");
  await page.waitForTimeout(1850);
  const afterClose = await page.evaluate(() => window.__bookshelfDebug.getState());
  assert(afterClose.state === "shelf" && afterClose.heroMode === "shelf" && afterClose.sibMode === "up", "Desktop exits cleanly back to shelf (all books risen)");

  // ---------- Mobile 390x844 ----------
  await page.cdp("Emulation.setDeviceMetricsOverride", {
    width: 390, height: 844, deviceScaleFactor: 2, mobile: true
  });
  await page.goto(BASE + "?book=3");
  await page.evaluate(() => {
    window.__errs = [];
    window.addEventListener("error", (e) => window.__errs.push(e.message));
  });
  await page.waitForTimeout(1000);

  const mobMidHits = [];
  for (const pos of [2.0, 2.25, 2.5, 2.75]) {
    await page.evaluate((p) => window.__bookshelfDebug.setShelfPos(p), pos);
    await page.waitForTimeout(80);
    const hits = await page.evaluate(() => window.__bookshelfDebug.checkShelfCollisions());
    if (hits.length) mobMidHits.push({ pos, hits });
  }
  const mobCheck = await page.evaluate(() => ({
    right1: window.__bookshelfDebug.getBookTextures(3),
    errs: window.__errs
  }));
  assert(mobCheck.errs.length === 0, "Mobile zero JS errors");
  assert(mobCheck.right1.hasBack, "Mobile right-side shelf book has back cover loaded");
  assert(mobMidHits.length === 0, "Mobile resting & mid-turn zero 3D collisions");
} finally {
  await task.finish({ keep: [] });
}

if (failures.length) {
  console.error("REGRESSION FAILURES:\n - " + failures.join("\n - "));
  process.exit(1);
}
console.log("ALL REGRESSION CHECKS PASSED!");
EOF
