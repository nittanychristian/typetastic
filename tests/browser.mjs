import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { mkdir } from "node:fs/promises";
import { pathToFileURL } from "node:url";

if (!process.env.PLAYWRIGHT_MODULE)
  throw new Error("Run browser tests through nix develop on Linux.");
const { chromium } = await import(
  pathToFileURL(process.env.PLAYWRIGHT_MODULE).href
);
const port = "8193";
const server = spawn(process.execPath, ["scripts/serve.mjs"], {
  env: { ...process.env, PORT: port },
  stdio: "pipe",
});
await new Promise((resolve, reject) => {
  server.stdout.once("data", resolve);
  server.once("error", reject);
  server.once("exit", (code) => reject(new Error(`Server exited: ${code}`)));
});
const browser = await chromium.launch({ headless: true });
const errors = [];
try {
  const page = await browser.newPage({
    viewport: { width: 1440, height: 1100 },
  });
  page.on("pageerror", (error) => errors.push(error.message));
  await page.goto(`http://127.0.0.1:${port}`);
  await page.getByRole("heading", { name: "Choose a game" }).waitFor();
  await page.locator(".hero-pip").evaluate((image) => image.decode());
  assert.ok(
    await page.locator(".hero-pip").evaluate((image) => image.naturalWidth > 0),
  );
  assert.ok(
    await page
      .locator(".welcome p")
      .evaluate(
        (element) => parseFloat(getComputedStyle(element).fontSize) >= 16,
      ),
  );
  assert.ok(
    await page
      .locator(".activity-copy p")
      .first()
      .evaluate(
        (element) => parseFloat(getComputedStyle(element).fontSize) >= 16,
      ),
  );
  assert.ok(
    await page
      .locator(".big-play")
      .evaluate((element) => element.getBoundingClientRect().height >= 44),
  );
  assert.equal(await page.locator('[data-mode="1"]').isDisabled(), true);
  assert.equal(await page.locator('[data-mode="6"]').isDisabled(), true);
  await mkdir("test-results", { recursive: true });
  await page.screenshot({
    path: "test-results/mission-control.png",
    fullPage: true,
  });

  async function begin(mode) {
    await page.locator(`[data-mode="${mode}"]`).click();
    await page.locator("[data-target]").waitFor();
    return page.locator("[data-target]").getAttribute("data-target");
  }
  async function typePrompt(prompt) {
    await page.keyboard.type(prompt, { delay: 2 });
    await page.locator(".result-card").waitFor();
  }
  async function back() {
    await page.getByRole("button", { name: "Back to games" }).click();
  }

  await page.locator("[data-next-play]").click();
  await page.locator("[data-target]").waitFor();
  let prompt = await page.locator("[data-target]").getAttribute("data-target");
  await page.keyboard.press("x");
  assert.equal(await page.locator(".prompt .typed").count(), 0);
  await page.keyboard.down("f");
  await page.keyboard.down("f");
  await page.keyboard.up("f");
  await page.locator(".prompt .typed").first().waitFor();
  assert.equal(await page.locator(".prompt .typed").count(), 1);
  await page.keyboard.press("Escape");
  await page.getByRole("heading", { name: "Time for a wiggle!" }).waitFor();
  await page.keyboard.type("fj");
  assert.equal(await page.locator(".prompt .typed").count(), 1);
  await page.getByRole("button", { name: "Keep playing" }).click();
  await page.locator('[data-typing="active"]').waitFor();
  await typePrompt(prompt.slice(1));
  await page.emulateMedia({ reducedMotion: "reduce" });
  assert.equal(
    await page
      .locator(".celebration-stars")
      .evaluate((element) => getComputedStyle(element).animationName),
    "none",
  );
  await page.emulateMedia({ reducedMotion: "no-preference" });
  await page.locator(".result-pip").evaluate(async (image) => {
    await image.decode();
    await Promise.all(
      document.getAnimations().map((animation) => animation.finished),
    );
  });
  await page.screenshot({
    path: "test-results/celebration.png",
    fullPage: true,
  });
  await page.locator("[data-next-play]").click();
  await page
    .getByRole("heading", { name: "Bubble Pop", exact: true })
    .waitFor();
  prompt = await page.locator("[data-target]").getAttribute("data-target");
  await typePrompt(prompt);
  await back();
  assert.equal(await page.locator('[data-mode="1"]').isDisabled(), false);
  for (const mode of [2, 3, 4, 5]) {
    prompt = await begin(mode);
    if (mode === 2)
      await page.screenshot({
        path: "test-results/crystal-dig.png",
        fullPage: true,
      });
    await typePrompt(prompt);
    await back();
  }
  assert.equal(await page.locator('[data-mode="6"]').isDisabled(), false);
  prompt = await begin(6);
  assert.equal(await page.locator(".keyboard").count(), 0);
  await page.keyboard.type(
    "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
  );
  await typePrompt(prompt);
  await page
    .getByRole("heading", { name: "You’re getting stronger!" })
    .waitFor();
  await back();
  assert.equal(
    await page.getByRole("button", { name: /02 Home row heroes/ }).isDisabled(),
    true,
  );
  prompt = await begin(6);
  await typePrompt(prompt);
  await page.getByRole("heading", { name: "You’re a typing star!" }).waitFor();
  await back();
  assert.equal(
    await page.getByRole("button", { name: /02 Home row heroes/ }).isDisabled(),
    false,
  );
  await page.reload();
  await page.locator('[data-mode="0"]').waitFor();
  assert.match(
    await page.locator(".mission-description h2").innerText(),
    /Home row heroes/,
  );

  await page.getByRole("button", { name: "Settings" }).click();
  await page.locator('[data-setting="name"]').fill("Agent Echo");
  await page.getByRole("button", { name: "Add player" }).click();
  assert.equal(
    await page.getByRole("button", { name: /02 Home row heroes/ }).isDisabled(),
    true,
  );
  await page.getByRole("button", { name: "Settings" }).click();
  await page.locator('[data-setting="speed"]').fill("15");
  await page.locator('[data-setting="accuracy"]').fill("90");
  await page.reload();
  await page.getByRole("button", { name: "Settings" }).click();
  assert.equal(await page.locator('[data-setting="speed"]').inputValue(), "15");
  assert.equal(
    await page.locator('[data-setting="accuracy"]').inputValue(),
    "90",
  );
  await page.locator('[data-setting="profile"]').selectOption("1");
  assert.equal(
    await page.getByRole("button", { name: /02 Home row heroes/ }).isDisabled(),
    false,
  );

  await page.setViewportSize({ width: 390, height: 844 });
  assert.equal(
    await page.evaluate(
      () => document.documentElement.scrollWidth <= innerWidth,
    ),
    true,
  );
  await page.screenshot({ path: "test-results/mobile.png", fullPage: true });

  // Accuracy alone cannot pass a challenge when the speed goal is missed.
  await page.setViewportSize({ width: 1440, height: 1100 });
  await page.getByRole("button", { name: "Settings" }).click();
  await page.locator('[data-setting="speed"]').fill("120");
  await page.getByRole("button", { name: "Play", exact: true }).click();
  await page.getByRole("button", { name: /01 Meet F and J/ }).click();
  await page
    .getByRole("heading", { name: "Meet F and J", exact: true })
    .waitFor();
  prompt = await begin(6);
  await page.keyboard.type(prompt, { delay: 130 });
  await page
    .getByRole("heading", { name: "You’re getting stronger!" })
    .waitFor();
  assert.equal(
    await page.locator(".session-stats .stat strong").nth(1).innerText(),
    "100%",
  );

  // Reproduce the reported S/L lesson, then play its focused activities.
  await page.evaluate(() => {
    const store = JSON.parse(localStorage.getItem("typetastic.v1"));
    const player = store.profiles.find(
      (profile) => profile.id === store.active,
    );
    player.completed = ["1:6", "2:6"];
    player.goalWpm = 8;
    localStorage.setItem("typetastic.v1", JSON.stringify(store));
  });
  await page.reload();
  await page
    .getByRole("heading", { name: "Find your rhythm", exact: true })
    .waitFor();
  prompt = await begin(0);
  const newKeysStart = prompt.indexOf("s");
  const practiceStart = prompt.indexOf("sds lkl");
  assert.ok(newKeysStart > 0 && practiceStart > newKeysStart);
  assert.equal(
    prompt
      .slice(newKeysStart)
      .split(" ")
      .some((word) => /^[fj]+$/.test(word)),
    false,
  );
  await page.keyboard.type(prompt.slice(0, newKeysStart), { delay: 2 });
  await page.getByText("02 / New keys", { exact: true }).waitFor();
  await page.keyboard.type(prompt.slice(newKeysStart, practiceStart), {
    delay: 2,
  });
  await page.getByText("03 / Practice time", { exact: true }).waitFor();
  await typePrompt(prompt.slice(practiceStart));
  await back();
  const distributions = [];
  for (const mode of [1, 2, 3, 4, 5, 6]) {
    prompt = await begin(mode);
    const words = prompt.split(" ");
    const focused =
      words.filter((word) => /[sl]/.test(word)).length / words.length;
    const s = [...prompt].filter((key) => key === "s").length;
    const l = [...prompt].filter((key) => key === "l").length;
    assert.ok(s >= 4 && l >= 4);
    assert.ok(focused >= (mode === 1 ? 0.5 : 0.75));
    assert.equal(
      words.some((word) => /^[fj]+$/.test(word)),
      false,
    );
    distributions.push({ mode, s, l, focusPercent: Math.round(focused * 100) });
    if (mode === 2)
      await page.screenshot({
        path: "test-results/sl-practice.png",
        fullPage: true,
      });
    if (mode === 6) console.log("S/L challenge:", prompt);
    await typePrompt(prompt);
    await back();
  }
  console.log("S/L distributions:", JSON.stringify(distributions));
  await page.reload();
  await page
    .getByRole("heading", { name: "Pinky power", exact: true })
    .waitFor();

  // A late-curriculum fixture exercises real Shift/symbol keyboard events.
  await page.evaluate(() => {
    const store = JSON.parse(localStorage.getItem("typetastic.v1"));
    const agent = store.profiles.find((profile) => profile.id === store.active);
    agent.completed = [
      ...Array.from({ length: 15 }, (_, index) => `${index + 1}:6`),
      "16:0",
    ];
    agent.goalWpm = 8;
    localStorage.setItem("typetastic.v1", JSON.stringify(store));
  });
  await page.reload();
  await page
    .getByRole("heading", { name: "Symbol safari", exact: true })
    .waitFor();
  prompt = await begin(5);
  assert.equal(await page.locator(".keyboard .next-key").count(), 2);
  assert.match(await page.locator(".finger-hint").innerText(), /Shift/);
  await page.screenshot({
    path: "test-results/circuit-link.png",
    fullPage: true,
  });
  await typePrompt(prompt);
  await page.getByRole("heading", { name: "Woo-hoo! You did it!" }).waitFor();

  await page.evaluate(() => localStorage.setItem("typetastic.v1", "{broken"));
  await page.reload();
  await page.getByRole("heading", { name: "Choose a game" }).waitFor();
  assert.equal(await page.locator('[data-mode="0"]').isDisabled(), false);
  assert.match(await page.locator("footer").innerText(), /Storage unavailable/);

  const blocked = await browser.newContext();
  await blocked.addInitScript(() => {
    Object.defineProperty(window, "localStorage", {
      get() {
        throw new Error("Storage blocked");
      },
    });
  });
  const blockedPage = await blocked.newPage();
  await blockedPage.goto(`http://127.0.0.1:${port}`);
  await blockedPage.locator('[data-mode="0"]').click();
  assert.match(
    await blockedPage.locator("footer").innerText(),
    /Storage unavailable/,
  );
  await blocked.close();
  assert.deepEqual(errors, []);
  console.log(
    "Browser checks passed: learning loop, accuracy/speed gates, locks, pause, input, Shift/symbols, profiles, settings, reload, storage failures, mobile layout.",
  );
} finally {
  await browser.close();
  server.kill();
}
