"use client";

import { useMemo, useState, type FormEvent } from "react";
import { degrees, PDFDocument, rgb, StandardFonts, type PDFFont, type PDFPage } from "pdf-lib";

type AgeBand = "baby" | "toddler" | "preschool";
type World = "nature" | "ocean" | "vehicles" | "magic" | "space" | "neighborhood";
type Feeling = "afraid" | "sad" | "angry" | "worried" | "left-out";
type Theme = "bedtime" | "peer-hurt" | "new-sibling" | "separation" | "transition" | "friendship" | "sharing" | "anger" | "general";
type ReadingMode = "gentle" | "playful" | "emphasis" | "pause";
type FeedbackTopic = "what-worked" | "unclear" | "idea" | "problem";
type FeedbackStatus = "idle" | "sending" | "sent" | "redirected" | "error";

type Preset = {
  id: string;
  title: string;
  prompt: string;
  feeling: Feeling;
  ages: AgeBand[];
};

type Story = {
  title: string;
  theme: Theme;
  pages: { text: string; cue: string; mode: ReadingMode }[];
  parentPlan: { title: string; body: string }[];
  prompt: string;
  activity: string;
};

const ageBands: { id: AgeBand; label: string; note: string }[] = [
  { id: "baby", label: "0–2 years", note: "A few rhythmic words, repetition, and your reassuring voice." },
  { id: "toddler", label: "2–3 years", note: "Short, concrete sentences about what happens and what comes next." },
  { id: "preschool", label: "4–5 years", note: "A clear little plot, familiar details, and simple problem-solving." },
];

const worlds: { id: World; label: string; icon: string }[] = [
  { id: "nature", label: "Nature", icon: "●" },
  { id: "ocean", label: "Ocean", icon: "≈" },
  { id: "vehicles", label: "Transportation", icon: "◆" },
  { id: "magic", label: "Magic", icon: "✦" },
  { id: "space", label: "Space", icon: "✺" },
  { id: "neighborhood", label: "Neighborhood", icon: "⌂" },
];

const feedbackTopics: { id: FeedbackTopic; label: string }[] = [
  { id: "what-worked", label: "Something I liked" },
  { id: "unclear", label: "Something felt unclear" },
  { id: "idea", label: "I have an idea" },
  { id: "problem", label: "Something did not work" },
];

const presets: Preset[] = [
  { id: "bedtime", title: "My child is afraid of the dark", prompt: "My child is afraid of the dark and calls for me at bedtime. I want them to feel safe and settle with a simple bedtime plan.", feeling: "afraid", ages: ["baby", "toddler", "preschool"] },
  { id: "goodbye", title: "My child cries when I leave", prompt: "My child cries and holds on when I leave them with another caregiver. I want our goodbyes to feel predictable and safe.", feeling: "sad", ages: ["baby", "toddler", "preschool"] },
  { id: "new-place", title: "My child is nervous about preschool", prompt: "My child is nervous about starting preschool and does not know what will happen. I want to help them understand the first parts of the day.", feeling: "worried", ages: ["toddler", "preschool"] },
  { id: "big-feeling", title: "My child gets angry when plans change", prompt: "My child gets very angry when the plan changes. I want to help them keep their body safe and understand the limit.", feeling: "angry", ages: ["toddler", "preschool"] },
  { id: "sharing", title: "My child does not want to share toys", prompt: "My child does not want to share toys and becomes upset when another child reaches for them. I want to help them take turns without forcing or shaming them.", feeling: "angry", ages: ["toddler", "preschool"] },
  { id: "left-out", title: "My child was left out of a game", prompt: "My child wanted to play, but the other children did not include them. I want to help them know what to say and where to find support.", feeling: "left-out", ages: ["preschool"] },
  { id: "new-baby", title: "My child is getting a new sibling", prompt: "A new baby is coming and my child wonders if there will still be special time for them. I want to prepare them for what will change and what will stay the same.", feeling: "worried", ages: ["toddler", "preschool"] },
  { id: "hurt-at-care", title: "Another child hit my child", prompt: "Another child hit my child at childcare, and my child feels unsafe about going back. I want to know how to respond and help them ask an adult for safety.", feeling: "afraid", ages: ["toddler", "preschool"] },
];

const worldSettings: Record<World, string> = {
  nature: "a green woodland path",
  ocean: "a lively coral reef",
  vehicles: "a cheerful town of winding roads",
  magic: "a bright little kingdom",
  space: "a small ship among the stars",
  neighborhood: "a familiar little neighborhood",
};

function themeFromSituation(situation: string): Theme {
  const value = situation.toLowerCase();
  if (/hit|hurt|beat|bully/.test(value)) return "peer-hurt";
  if (/new baby|brother|sister|sibling|pregnan/.test(value)) return "new-sibling";
  if (/share|sharing|take turns|turn-taking/.test(value)) return "sharing";
  if (/sleep|bed|dark|night/.test(value)) return "bedtime";
  if (/leave|away|goodbye|separation/.test(value)) return "separation";
  if (/new place|preschool|school|starting|first day/.test(value)) return "transition";
  if (/friend|left out|include|play/.test(value)) return "friendship";
  if (/angry|tantrum|plan changes|body safe/.test(value)) return "anger";
  return "general";
}

function feelingFromSituation(situation: string): Feeling {
  const value = situation.toLowerCase();
  if (/angry|tantrum|rage|frustrat|shout|kick/.test(value)) return "angry";
  if (/left out|exclude|lonely|sad|grief|died|missing/.test(value)) return "sad";
  if (/worried|nervous|change|new baby|sibling|separation|leave/.test(value)) return "worried";
  if (/friend|include|play/.test(value)) return "left-out";
  return "afraid";
}

function titleFor(theme: Theme, name: string) {
  const titles: Record<Theme, string> = {
    bedtime: `${name} and the Bedtime Plan`,
    "peer-hurt": `${name} Gets Help at Childcare`,
    "new-sibling": `${name} Makes Room for the Baby`,
    separation: `${name} Knows When Grown-Up Returns`,
    transition: `${name}'s First Day Plan`,
    friendship: `${name} Finds a Place to Play`,
    sharing: `${name} and the Turn-Taking Plan`,
    anger: `${name} Makes the Body Safe`,
    general: `${name} and What Happened Today`,
  };
  return titles[theme];
}

function storyParts(theme: Theme, name: string, feeling: Feeling) {
  const parts: Record<Theme, { opening: string; consequence: string; words: string; first: string; second: string; ending: string; prompt: string; activity: string }> = {
    bedtime: {
      opening: `It was bedtime. The light went out, and the room looked different.`,
      consequence: `${name} called for the grown-up instead of lying alone with the dark.`,
      words: "Please stay close while I settle.",
      first: "they chose one song and one goodnight phrase.",
      second: `the door stayed a little open while ${name} held something familiar.`,
      ending: `The room was still dark, but it was familiar again. ${name} rested with the bedtime plan nearby.`,
      prompt: "Which part of our bedtime plan helps most?",
      activity: "Choose one song, one goodnight phrase, and where the grown-up will be. Keep the order the same for several nights.",
    },
    "peer-hurt": {
      opening: `Another child hit ${name} at childcare. Hitting was not okay.`,
      consequence: `${name} moved away and looked for a safe grown-up. Safety came first.`,
      words: "Stop. I need a grown-up.",
      first: "they told the teacher exactly what happened.",
      second: `the adults made a plan to keep ${name} safe. The adults—not ${name}—were responsible for stopping the hitting.`,
      ending: `${name} knew the words to use and which grown-up would help.`,
      prompt: "Which grown-up should help you if this happens again?",
      activity: "Practice “Stop. I need a grown-up,” then ask childcare for a concrete safety and follow-up plan.",
    },
    "new-sibling": {
      opening: "A new baby was coming. The family was preparing tiny clothes and a little bed.",
      consequence: `${name} wondered which cuddles, games, and routines would still belong to them.`,
      words: "Will there still be special time for me?",
      first: `they talked about who would stay with ${name} when a parent went to the hospital.`,
      second: `they chose one small daily ritual that would still belong to ${name}.`,
      ending: `When the baby arrived, ${name}'s special ritual stayed part of the family day.`,
      prompt: "What special time do you want us to protect?",
      activity: "Choose a short daily connection ritual before the baby arrives. Invite helping, but never make belonging depend on it.",
    },
    separation: {
      opening: "It was time for a goodbye. The grown-up had to leave for a while.",
      consequence: `${name} held on tightly and needed to know when the grown-up would return.`,
      words: "Tell me when you are coming back.",
      first: "they made one short goodbye ritual.",
      second: "the grown-up described the return in child-sized time: after snack, after rest, or after dinner.",
      ending: "The grown-up left, the day continued, and the promised return came.",
      prompt: "What can help you remember that I come back?",
      activity: "Use one short goodbye phrase and describe the return in child-sized time, such as “after snack.”",
    },
    transition: {
      opening: `${name} arrived at a new place with unfamiliar people, rooms, and sounds.`,
      consequence: `${name} stopped at the doorway and looked carefully before going farther.`,
      words: "Show me what will happen first.",
      first: "they looked at the first three parts of the new day.",
      second: "they practiced only the first step and found the safe adult who would help.",
      ending: `${name} did the first part, then the next. The new place slowly became known.`,
      prompt: "Which first part should we practice together?",
      activity: "Draw the first three moments of the new experience and identify the safe adult at each stage.",
    },
    friendship: {
      opening: `The other children were playing, but they did not make room for ${name}.`,
      consequence: `Being left out hurt. ${name} stepped away instead of chasing the game.`,
      words: "I wanted to play, and they said no.",
      first: "they told a caring adult what had happened.",
      second: "they found one welcoming person or another place to play.",
      ending: `${name} found a safer place to play and knew whom to tell when exclusion hurt.`,
      prompt: "What did you wish the other children understood?",
      activity: "Role-play asking to join, hearing “no,” and finding a safe adult or another welcoming activity.",
    },
    sharing: {
      opening: `${name} was playing with a favorite toy when another child reached for it.`,
      consequence: `${name} held the toy tightly. The grown-up came close before anyone grabbed or shouted.`,
      words: "I am still using it. You can have a turn next.",
      first: "the grown-up named whose turn it was without forcing the toy away.",
      second: "they chose a clear finish point, then helped the next turn begin.",
      ending: `${name} learned that sharing can mean taking turns—and that a grown-up can help make the turns fair.`,
      prompt: "What could tell us that your turn is finished?",
      activity: "Practice one short turn with a timer, a finished task, or a simple phrase. Do not force an immediate handover; help both children wait safely.",
    },
    anger: {
      opening: `The plan changed. What ${name} wanted could not happen.`,
      consequence: `${name}'s hands and feet needed help becoming safe before anything else.`,
      words: "I am angry. Help me stop my body.",
      first: "they planted both feet and kept hands from hurting.",
      second: "they waited for the body to slow before using words about the changed plan.",
      ending: `The plan was still changed. ${name}'s body was safe, and the grown-up stayed for the hard part.`,
      prompt: "What helps your body feel safe again?",
      activity: "Practice a body-safe pause: feet down, hands safe, and slow breathing before discussing the limit.",
    },
    general: {
      opening: `Something difficult happened to ${name} today.`,
      consequence: `${name} stopped and found a trusted grown-up who could listen.`,
      words: "I want to tell you what happened.",
      first: "they named the most important part of what happened.",
      second: "they chose one small next action and did it side by side.",
      ending: `What happened mattered. ${name} and the grown-up took the next step together.`,
      prompt: "Which part of the plan should we practice together?",
      activity: "Retell what happened in three parts: what happened, who helped, and what you will try next.",
    },
  };
  return { ...parts[theme], validation: `It makes sense that you feel ${feeling.replace("-", " ")}. I'm here with you, and we can handle what happened together.` };
}

function parentPlanFor(theme: Theme, name: string, activity: string) {
  if (theme === "peer-hurt") return [
    { title: "Make safety concrete", body: "Listen calmly, write down what your child says, and ask the childcare team how they will prevent another incident." },
    { title: "Give simple words", body: "Practice: “Stop. I need a grown-up.” Make clear that adults—not your child—are responsible for stopping the hitting." },
    { title: "Reconnect after care", body: "Offer closeness and a familiar routine. Avoid repeated questioning once you have the information you need." },
  ];
  if (theme === "new-sibling") return [
    { title: "Explain what will actually change", body: "Describe the hospital, caregiver, visit, feeding, and homecoming only with details you know. Use child-sized time." },
    { title: "Protect one reliable ritual", body: `Choose a short daily moment that still belongs to ${name}, even when the baby needs a great deal of care.` },
    { title: "Invite, never burden", body: `Let ${name} help when they want to, but make love and belonging unconditional—not a reward for being helpful.` },
  ];
  return [
    { title: "Notice and name", body: "Begin with what happened and give the feeling simple, honest words before trying to solve it." },
    { title: "Stay close", body: "Use a calm voice and let your child feel that the relationship can hold this moment." },
    { title: "Practice one next step", body: activity },
  ];
}

function createStory(name: string, age: AgeBand, world: World, situation: string, feeling: Feeling): Story {
  const theme = themeFromSituation(situation);
  const part = storyParts(theme, name, feeling);
  const setting = worldSettings[world];
  let pages: Story["pages"];

  if (age === "baby") {
    pages = [
      { text: part.opening.split(".")[0] + ".", cue: "Slow and simple", mode: "gentle" },
      { text: `${name} looks for the grown-up.`, cue: "Pause and look", mode: "pause" },
      { text: `I am here, ${name}.`, cue: "Warm, steady emphasis", mode: "emphasis" },
      { text: `One small step. Grown-up helps.`, cue: "Add a gentle rhythm", mode: "playful" },
      { text: `Together. Safe. Grown-up stays close.`, cue: "Softly repeat", mode: "gentle" },
    ];
  } else if (age === "toddler") {
    pages = [
      { text: part.opening, cue: "Tell it plainly", mode: "gentle" },
      { text: part.consequence, cue: "Pause for a breath", mode: "pause" },
      { text: `${name} said, “${part.words}”`, cue: "Playful character voice", mode: "playful" },
      { text: "The grown-up came close. “I hear you. I'm staying close.”", cue: "Warm, steady emphasis", mode: "emphasis" },
      { text: `First, ${part.first}`, cue: "Slow and clear", mode: "gentle" },
      { text: `Then, ${part.second}`, cue: "Slow and clear", mode: "gentle" },
      { text: part.ending, cue: "End with confidence", mode: "emphasis" },
    ];
  } else {
    pages = [
      { text: `In ${setting}, ${part.opening.charAt(0).toLowerCase() + part.opening.slice(1)}`, cue: "Begin like a classic story", mode: "gentle" },
      { text: part.consequence, cue: "Pause and notice", mode: "pause" },
      { text: `${name} explained exactly what happened: “${part.words}”`, cue: "Playful character voice", mode: "playful" },
      { text: `The grown-up listened. “${part.validation}”`, cue: "Warm, steady emphasis", mode: "emphasis" },
      { text: `They made a plan. First, ${part.first}`, cue: "Slow and clear", mode: "gentle" },
      { text: `Next, ${part.second}`, cue: "Slow and clear", mode: "gentle" },
      { text: "They practiced the plan once, while everything was calm and the grown-up was nearby.", cue: "Invite a small action", mode: "playful" },
      { text: part.ending, cue: "Brighter voice", mode: "emphasis" },
    ];
  }

  return { title: titleFor(theme, name), theme, pages, parentPlan: parentPlanFor(theme, name, part.activity), prompt: part.prompt, activity: part.activity };
}

function wrapText(text: string, font: PDFFont, size: number, width: number) {
  const words = text.replace(/[“”]/g, '"').replace(/[’]/g, "'").replace(/—/g, "-").split(/\s+/);
  const lines: string[] = [];
  let line = "";
  for (const word of words) {
    const candidate = line ? `${line} ${word}` : word;
    if (font.widthOfTextAtSize(candidate, size) <= width) line = candidate;
    else { if (line) lines.push(line); line = word; }
  }
  if (line) lines.push(line);
  return lines;
}

function addWatermark(page: PDFPage, font: PDFFont) {
  page.drawText("SENSAY KIDS TEST EDITION", {
    x: 230, y: 260, size: 36, font, color: rgb(0.81, 0.38, 0.35),
    opacity: 0.13, rotate: degrees(36),
  });
  page.drawText("Sensay Kids · guidance for parents and a story for kids", {
    x: 50, y: 30, size: 9, font, color: rgb(0.38, 0.41, 0.4), opacity: 0.8,
  });
}

function assetPath(path: string) {
  return `${import.meta.env.BASE_URL}${path.replace(/^\//, "")}`;
}

async function downloadStoryPdf(story: Story, childName: string, world: World) {
  const pdf = await PDFDocument.create();
  const regular = await pdf.embedFont(StandardFonts.Helvetica);
  const bold = await pdf.embedFont(StandardFonts.HelveticaBold);
  const serif = await pdf.embedFont(StandardFonts.TimesRomanBold);
  const pageSize: [number, number] = [792, 612];
  pdf.setTitle(story.title);
  pdf.setAuthor("Sensay Kids");
  const sceneImages = await Promise.all(
    Array.from({ length: 6 }, async (_, index) => {
      const response = await fetch(assetPath(`/story-scenes/scene-${index + 1}.png`));
      if (!response.ok) throw new Error("A story illustration could not be loaded.");
      return pdf.embedPng(await response.arrayBuffer());
    }),
  );

  const cover = pdf.addPage(pageSize);
  cover.drawRectangle({ x: 0, y: 0, width: 792, height: 612, color: rgb(0.98, 0.96, 0.91) });
  cover.drawRectangle({ x: 396, y: 0, width: 396, height: 612, color: rgb(0.74, 0.88, 0.91) });
  cover.drawCircle({ x: 704, y: 500, size: 48, color: rgb(0.91, 0.66, 0.27) });
  cover.drawCircle({ x: 555, y: 20, size: 235, color: rgb(0.50, 0.68, 0.44) });
  cover.drawCircle({ x: 605, y: 240, size: 74, color: rgb(0.81, 0.38, 0.35) });
  cover.drawCircle({ x: 580, y: 270, size: 5, color: rgb(0.19, 0.22, 0.22) });
  cover.drawCircle({ x: 630, y: 270, size: 5, color: rgb(0.19, 0.22, 0.22) });
  cover.drawRectangle({ x: 500, y: 95, width: 210, height: 68, color: rgb(1, 0.98, 0.93), rotate: degrees(-3) });
  cover.drawText("SENSAY KIDS", { x: 48, y: 540, size: 13, font: bold, color: rgb(0.81, 0.38, 0.35) });
  wrapText(story.title, serif, 34, 310).forEach((line, index) => {
    cover.drawText(line, { x: 48, y: 430 - index * 42, size: 34, font: serif, color: rgb(0.19, 0.22, 0.22) });
  });
  cover.drawText(`A ${worlds.find((item) => item.id === world)?.label.toLowerCase()} story for ${childName}`, {
    x: 48, y: 190, size: 15, font: regular, color: rgb(0.38, 0.41, 0.4),
  });
  cover.drawText("HOW TO READ   Character voice label: playful voice   |   Bold words: gentle emphasis", {
    x: 48, y: 140, size: 9.5, font: bold, color: rgb(0.81, 0.38, 0.35),
  });
  addWatermark(cover, bold);

  story.pages.forEach((storyPage, index) => {
    const page = pdf.addPage(pageSize);
    const palette = index % 3 === 0 ? rgb(0.97, 0.84, 0.76) : index % 3 === 1 ? rgb(0.82, 0.91, 0.78) : rgb(0.79, 0.91, 0.94);
    page.drawRectangle({ x: 0, y: 0, width: 792, height: 612, color: palette });
    page.drawRectangle({ x: 28, y: 24, width: 736, height: 564, color: rgb(1, 0.99, 0.96), borderColor: rgb(0.84, 0.79, 0.70), borderWidth: 1 });
    page.drawImage(sceneImages[Math.min(index, 5)], { x: 229, y: 238, width: 334, height: 334 });
    page.drawText(`${index + 1}`, { x: 744, y: 558, size: 12, font: bold, color: rgb(0.38, 0.41, 0.4) });
    const storyFont = storyPage.mode === "emphasis" ? bold : serif;
    const lines = wrapText(storyPage.text, storyFont, 24, 650);
    const startY = 180 + (lines.length < 3 ? 18 : 0);
    lines.forEach((line, lineIndex) => {
      const lineWidth = storyFont.widthOfTextAtSize(line, 24);
      page.drawText(line, { x: (792 - lineWidth) / 2, y: startY - lineIndex * 31, size: 24, font: storyFont, color: rgb(0.19, 0.22, 0.22) });
    });
    if (storyPage.mode === "playful") {
      page.drawRectangle({ x: 309, y: 203, width: 174, height: 25, color: rgb(0.96, 0.87, 0.84), borderColor: rgb(0.81, 0.38, 0.35), borderWidth: 1 });
      page.drawText("CHARACTER VOICE", { x: 342, y: 211, size: 9, font: bold, color: rgb(0.81, 0.38, 0.35) });
    }
    addWatermark(page, bold);
  });

  const guide = pdf.addPage(pageSize);
  guide.drawRectangle({ x: 0, y: 0, width: 792, height: 612, color: rgb(0.98, 0.96, 0.91) });
  guide.drawText("After the story", { x: 48, y: 525, size: 30, font: serif, color: rgb(0.19, 0.22, 0.22) });
  guide.drawText("ASK GENTLY", { x: 48, y: 455, size: 11, font: bold, color: rgb(0.81, 0.38, 0.35) });
  wrapText(story.prompt, regular, 20, 320).forEach((line, i) => guide.drawText(line, { x: 48, y: 415 - i * 27, size: 20, font: regular, color: rgb(0.19, 0.22, 0.22) }));
  guide.drawText("TRY TOGETHER", { x: 420, y: 455, size: 11, font: bold, color: rgb(0.81, 0.38, 0.35) });
  wrapText(story.activity, regular, 18, 310).forEach((line, i) => guide.drawText(line, { x: 420, y: 415 - i * 25, size: 18, font: regular, color: rgb(0.19, 0.22, 0.22) }));
  guide.drawText("Print in landscape orientation. Each sheet is one complete illustrated story page.", { x: 48, y: 90, size: 11, font: bold, color: rgb(0.38, 0.41, 0.4) });
  addWatermark(guide, bold);

  const bytes = await pdf.save();
  const blob = new Blob([bytes], { type: "application/pdf" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = `sensay-kids-${childName.toLowerCase().replace(/[^a-z0-9]+/g, "-")}-story.pdf`;
  link.click();
  URL.revokeObjectURL(url);
}

export default function Home() {
  const [name, setName] = useState("");
  const [age, setAge] = useState<AgeBand>("toddler");
  const [world, setWorld] = useState<World>("nature");
  const [customSituation, setCustomSituation] = useState("");
  const [selectedPreset, setSelectedPreset] = useState<Preset | null>(null);
  const [story, setStory] = useState<Story | null>(null);
  const [isDownloading, setIsDownloading] = useState(false);
  const [bookPageIndex, setBookPageIndex] = useState(0);
  const [feedbackTopic, setFeedbackTopic] = useState<FeedbackTopic>("idea");
  const [feedbackText, setFeedbackText] = useState("");
  const [feedbackStatus, setFeedbackStatus] = useState<FeedbackStatus>("idle");

  const availablePresets = useMemo(() => presets.filter((item) => item.ages.includes(age)), [age]);
  const situation = selectedPreset?.prompt ?? customSituation;
  const canCreate = name.trim().length > 0 && situation.trim().length >= 8;

  function choosePreset(preset: Preset) {
    setSelectedPreset(preset);
    setCustomSituation("");
    setStory(null);
  }

  function generate() {
    if (!canCreate) return;
    const inferredFeeling = selectedPreset?.feeling ?? feelingFromSituation(situation);
    const result = createStory(name.trim(), age, world, situation.trim(), inferredFeeling);
    setStory(result);
    setBookPageIndex(0);
    window.setTimeout(() => document.getElementById("your-book")?.scrollIntoView({ behavior: "smooth" }), 50);
  }

  async function download() {
    if (!story) return;
    setIsDownloading(true);
    try { await downloadStoryPdf(story, name.trim(), world); }
    finally { setIsDownloading(false); }
  }

  async function submitFeedback(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (feedbackText.trim().length < 10 || feedbackStatus === "sending") return;
    const form = new FormData(event.currentTarget);
    setFeedbackStatus("sending");
    if (window.location.hostname.endsWith(".github.io")) {
      const topic = feedbackTopics.find((item) => item.id === feedbackTopic)?.label ?? "Feedback";
      const issueUrl = new URL("https://github.com/8Gaston8/sensay-kids/issues/new");
      issueUrl.searchParams.set("title", `[Tester feedback] ${topic}`);
      issueUrl.searchParams.set("body", `${feedbackText.trim()}\n\n— Sent from the Sensay Kids GitHub Pages tester`);
      window.open(issueUrl, "_blank", "noopener,noreferrer");
      setFeedbackStatus("redirected");
      return;
    }
    try {
      const response = await fetch("/api/feedback", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          topic: feedbackTopic,
          message: feedbackText.trim(),
          source: "web",
          website: form.get("website") ?? "",
        }),
      });
      if (!response.ok) throw new Error("Feedback could not be sent");
      setFeedbackText("");
      setFeedbackStatus("sent");
    } catch {
      setFeedbackStatus("error");
    }
  }

  return (
    <main>
      <nav className="nav" aria-label="Sensay Kids home">
        <a className="brand" href="#top" aria-label="Sensay Kids home"><span className="brandMark"><i /><b /></span><span>Sensay <em>Kids</em></span></a>
        <div className="navActions"><a href="#why">How it helps</a><a href="#feedback">Help us improve</a><a className="navButton" href="#create">Get guidance</a></div>
      </nav>

      <section className="hero" id="top">
        <div className="heroCopy">
          <p className="eyebrow">Guidance for parents. A story to share with kids.</p>
          <h1>A clearer way through everyday moments.</h1>
          <p className="lede">Tell us what happened and what you hope will happen next. Sensay Kids gives you practical parent guidance, then creates a personalized story you can use with your child.</p>
          <div className="trustRow"><span>No login</span><span>No child account</span><span>Story details stay in your browser</span></div>
          <a className="primary" href="#create">Start with your situation <b>↓</b></a>
        </div>
        <div className="heroArt world-nature" aria-hidden="true">
          <div className="sun" /><div className="hill hillBack" /><div className="hill hillFront" />
          <div className="storyFriend"><i /><b /></div>
          <div className="bookShape"><small>Two kinds of help</small>A plan for you.<br />A story for them.</div>
        </div>
      </section>

      <section className="why" id="why">
        <div className="sectionIntro"><p className="eyebrow">How Sensay Kids helps</p><h2>One situation. Two ways forward.</h2><p>Whether the moment is ordinary, confusing, joyful, or challenging, you receive practical parent coaching and a child-sized story grounded in connection.</p></div>
        <div className="principles">
          <article><span>01</span><h3>Understand</h3><p>Get a clear parent plan: what to say, what to do, and what to practice.</p></article>
          <article><span>02</span><h3>Explain</h3><p>Turn the same situation into a personalized story your child can understand.</p></article>
          <article><span>03</span><h3>Read together</h3><p>Follow simple voice, emphasis, and pause cues that make the reading itself part of the support.</p></article>
        </div>
      </section>

      <section className="creator" id="create">
        <header className="creatorHeader"><p className="eyebrow">Create today’s guidance and story</p><h2>What is happening today?</h2><p>Describe any family situation you want help navigating. Everything stays inside your browser.</p></header>
        <div className="formShell">
          <section className="formStep">
            <div className="stepTitle"><span>1</span><div><h3>Meet the hero</h3><p>A name, an age, and something they already love.</p></div></div>
            <label className="field">Child’s first name or nickname<input value={name} onChange={(event) => { setName(event.target.value); setStory(null); }} placeholder="What should the hero be called?" maxLength={32} /></label>
            <fieldset><legend>Age group</legend><div className="optionGrid ageGrid">{ageBands.map((item) => <button type="button" key={item.id} className={age === item.id ? "selected" : ""} onClick={() => { setAge(item.id); setSelectedPreset(null); setStory(null); }}><strong>{item.label}</strong><small>{item.note}</small></button>)}</div></fieldset>
            <fieldset><legend>Story world</legend><p className="fieldHelp">Choose what your child already loves.</p><div className="optionGrid worldGrid">{worlds.map((item) => <button type="button" key={item.id} className={`worldChoice ${world === item.id ? "selected" : ""}`} onClick={() => { setWorld(item.id); setStory(null); }}><span>{item.icon}</span>{item.label}</button>)}</div></fieldset>
          </section>

          <section className="formStep">
            <div className="stepTitle"><span>2</span><div><h3>Describe the moment</h3><p>Use your own words: what happened, and what would you like to happen next?</p></div></div>
            <label className="field">What happened, and what do you hope will happen?<textarea value={customSituation} onChange={(event) => { setCustomSituation(event.target.value); setSelectedPreset(null); setStory(null); }} placeholder="For example: My child is afraid of the dark and calls for me at bedtime. I want them to feel safe and settle with a simple routine." rows={5} maxLength={500} /></label>
            <div className="or"><span>or start with a common situation</span></div>
            <div className="presetGrid">{availablePresets.map((preset) => <button type="button" key={preset.id} className={selectedPreset?.id === preset.id ? "selected" : ""} onClick={() => choosePreset(preset)}>{preset.title}</button>)}</div>
            <button className="createButton" type="button" disabled={!canCreate} onClick={generate}>Create my parent guidance and story <span>✦</span></button>
            {!canCreate && <p className="formHint">Add the child’s name and describe the moment—or choose a common one.</p>}
            <p className="pdfNote">Every downloaded test PDF includes a Sensay Kids watermark on every page.</p>
          </section>
        </div>
      </section>

      {story && <section className="bookResult" id="your-book">
        <div className="bookHeader"><div><p className="eyebrow">Your story is ready</p><h2>{story.title}</h2><p>Turn one page at a time and read together. Your child never has to answer a question.</p></div><button onClick={download} disabled={isDownloading}>{isDownloading ? "Preparing PDF…" : "Download watermarked PDF"} <span>↓</span></button></div>
        <div className="readingKey"><strong>How to read it</strong><span className="voiceKey">Character voice</span><small>use a playful voice</small><b>Bold words</b><small>give gentle emphasis</small></div>
        <div className="resultTitle storyTitle"><p className="eyebrow">Read together</p><h3>The story</h3></div>
        <div className="bookReaderShell">
          <button className="pageArrow" type="button" aria-label="Previous story page" disabled={bookPageIndex === 0} onClick={() => setBookPageIndex((index) => Math.max(0, index - 1))}>←</button>
          <div className="bookReader" aria-live="polite">
            <article className={`bookPage pageTone${bookPageIndex % 3}`} key={bookPageIndex}>
              <img src={assetPath(`/story-scenes/scene-${Math.min(bookPageIndex + 1, 6)}.png`)} alt="Milo and Nori in this part of the story" />
              <div className="bookPageWords">
                <span className="bookPageNumber">{String(bookPageIndex + 1).padStart(2, "0")}</span>
                {story.pages[bookPageIndex].mode === "playful" && <span className="voiceBadge">Character voice</span>}
                <p className={`reading-${story.pages[bookPageIndex].mode}`}>{story.pages[bookPageIndex].text}</p>
                <small>SENSAY KIDS TEST EDITION</small>
              </div>
            </article>
            <div className="bookProgress">Page {bookPageIndex + 1} of {story.pages.length}</div>
          </div>
          <button className="pageArrow" type="button" aria-label="Next story page" disabled={bookPageIndex === story.pages.length - 1} onClick={() => setBookPageIndex((index) => Math.min(story.pages.length - 1, index + 1))}>→</button>
        </div>
        <div className="grownupGuide"><div><span>After the story: ask gently</span><p>{story.prompt}</p></div><div><span>Try together</span><p>{story.activity}</p></div></div>
      </section>}

      <section className="feedback" id="feedback">
        <div className="feedbackIntro">
          <p className="eyebrow">Help us improve Sensay Kids</p>
          <h2>Your experience can shape what comes next.</h2>
          <p>Tell us what felt helpful, what was confusing, or what you wish the app could do. Please do not include your child’s full name or private details.</p>
          <div className="feedbackBook" aria-hidden="true"><span>We read every note.</span><i /><b /></div>
        </div>
        <form className="feedbackForm" onSubmit={submitFeedback}>
          <fieldset>
            <legend>What would you like to tell us?</legend>
            <div className="feedbackTopics">{feedbackTopics.map((topic) => <button type="button" key={topic.id} className={feedbackTopic === topic.id ? "selected" : ""} onClick={() => { setFeedbackTopic(topic.id); setFeedbackStatus("idle"); }}>{topic.label}</button>)}</div>
          </fieldset>
          <label className="field">Write your feedback<textarea value={feedbackText} onChange={(event) => { setFeedbackText(event.target.value); setFeedbackStatus("idle"); }} placeholder="For example: I liked the story pages, but I was not sure what the bold words meant." rows={6} minLength={10} maxLength={2000} required /></label>
          <label className="feedbackTrap" aria-hidden="true">Website<input name="website" tabIndex={-1} autoComplete="off" /></label>
          <button className="feedbackSubmit" type="submit" disabled={feedbackText.trim().length < 10 || feedbackStatus === "sending"}>{feedbackStatus === "sending" ? "Sending…" : "Send feedback"}</button>
          <div className="feedbackMessage" aria-live="polite">
            {feedbackStatus === "sent" && <p className="success">Thank you. Your note is safely in our hands.</p>}
            {feedbackStatus === "redirected" && <p className="success">Your feedback is ready in GitHub. Submit the new issue to send it.</p>}
            {feedbackStatus === "error" && <p className="error">We could not send that just now. Please keep your note and try again.</p>}
          </div>
        </form>
      </section>

      <section className="closing"><div className="closingFriend" aria-hidden="true"><i /></div><div><p className="eyebrow">A note for grown-ups</p><h2>You bring the connection.</h2><p>Sensay Kids offers language, simple guidance, and a story you can use together. Your attention, warmth, and repair bring them to life.</p><a className="primary" href="#create">Describe another moment</a></div></section>
      <footer><a className="brand" href="#top"><span className="brandMark"><i /><b /></span><span>Sensay <em>Kids</em></span></a><p>Sensay Kids supports connection and conversation. It is not medical or mental-health advice.</p><span>Test edition · Stories stay in your browser</span></footer>
    </main>
  );
}
