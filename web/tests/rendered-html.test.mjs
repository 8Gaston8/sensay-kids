import assert from "node:assert/strict";
import { access, readFile } from "node:fs/promises";
import test from "node:test";

const root = new URL("../", import.meta.url);

async function render() {
  const workerUrl = new URL("../dist/server/index.js", import.meta.url);
  workerUrl.searchParams.set("test", `${process.pid}-${Date.now()}`);
  const { default: worker } = await import(workerUrl.href);
  return worker.fetch(
    new Request("https://sensay-test.example/", { headers: { accept: "text/html" } }),
    { ASSETS: { fetch: async () => new Response("Not found", { status: 404 }) } },
    { waitUntil() {}, passThroughOnException() {} },
  );
}

test("server-renders the complete Sensay Kids tester", async () => {
  const response = await render();
  assert.equal(response.status, 200);
  assert.match(response.headers.get("content-type") ?? "", /^text\/html\b/i);

  const html = await response.text();
  assert.match(html, /A clearer way through everyday moments/);
  assert.match(html, /Guidance for parents\. A story to share with kids\./);
  assert.match(html, /No login/);
  assert.match(html, /Create today(?:’|&#x27;)s guidance and story/);
  assert.match(html, /watermark on every page/);
  assert.match(html, /Transportation/);
  assert.match(html, /0–2 years/);
  assert.match(html, /Get a clear parent plan/);
  assert.match(html, /Describe the moment/);
  assert.match(html, /what happened, and what would you like to happen next/);
  assert.doesNotMatch(html, /What feeling is closest/);
  assert.doesNotMatch(html, /5 minutes|five-minute story ritual/i);
  assert.match(html, /My child does not want to share toys/);
  assert.match(html, /My child is afraid of the dark/);
  assert.match(html, /Help us improve Sensay Kids/);
  assert.match(html, /Write your feedback/);
  assert.match(html, /Please do not include your child(?:’|&#x27;)s full name or private details/);
  assert.match(html, /Story details stay in your browser/);
  assert.doesNotMatch(html, /Nothing is uploaded/);
  assert.match(html, /Sensay Kids/);
  assert.doesNotMatch(html, /Sansay Kids/);
  assert.doesNotMatch(html, /Sensei Kids/);
  assert.doesNotMatch(html, /codex-preview|SkeletonPreview|react-loading-skeleton/);
});

test("ships the dedicated social card and removes starter assets", async () => {
  await access(new URL("../public/og.png", import.meta.url));
  for (let index = 1; index <= 6; index += 1) {
    await access(new URL(`../public/story-scenes/scene-${index}.png`, import.meta.url));
  }
  await assert.rejects(access(new URL("../app/_sites-preview/SkeletonPreview.tsx", import.meta.url)));
  await assert.rejects(access(new URL("../public/favicon.svg", import.meta.url)));
  assert.ok(root);
});

test("keeps the story reader simple and unambiguous", async () => {
  const page = await readFile(new URL("../app/page.tsx", import.meta.url), "utf8");
  const styles = await readFile(new URL("../app/globals.css", import.meta.url), "utf8");
  assert.match(page, /Character voice/);
  assert.match(page, /ask gently/i);
  assert.match(page, /try together/i);
  assert.doesNotMatch(page, /Your plan before the story/);
  assert.doesNotMatch(styles, /text-decoration-style:wavy/);
  assert.doesNotMatch(page, /className="ritual"|five-minute story ritual/i);
  assert.doesNotMatch(styles, /\.ritual/);
});
