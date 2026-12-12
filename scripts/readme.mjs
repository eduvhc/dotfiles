#!/usr/bin/env node
// Regenerate the generated blocks in README.md from config.toml and skills-lock.json.
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const read = (file) => readFileSync(join(root, file), "utf8");

function tools() {
  const rows = [];
  let section = "";
  for (const raw of read("config.toml").split("\n")) {
    const line = raw.trim();
    if (line.startsWith("[")) section = line;
    else if (section === "[tools]") {
      const m = line.match(/^([\w-]+)\s*=\s*"([^"]*)"/);
      if (m) rows.push(`- \`${m[1]}\` — ${m[2]}`);
    }
  }
  return rows;
}

function skills() {
  const groups = {};
  for (const [name, s] of Object.entries(JSON.parse(read("skills-lock.json")).skills)) {
    (groups[s.source] ??= { commit: s.commit, names: [] }).names.push(name);
  }
  return Object.keys(groups).sort().map((src) => {
    const { commit, names } = groups[src];
    const list = wrap(names.sort().map((n) => `\`${n}\``));
    return `- **${src}** · \`${commit.slice(0, 7)}\` · ${names.length}\n${list}`;
  });
}

// Wrap a list of inline-code names into indented, comma-free lines that stay
// inside a markdown list item.
function wrap(items, width = 92) {
  const lines = [];
  let line = "  ";
  for (const item of items) {
    if (line.trim() && line.length + item.length + 1 > width) {
      lines.push(line);
      line = "  ";
    }
    line += (line.trim() ? " " : "") + item;
  }
  if (line.trim()) lines.push(line);
  return lines.join("\n");
}

function replace(text, name, lines) {
  const begin = `<!-- ${name}:begin -->`;
  const end = `<!-- ${name}:end -->`;
  const a = text.indexOf(begin);
  const b = text.indexOf(end);
  if (a < 0 || b < a) throw new Error(`README.md: missing ${begin} and ${end}`);
  return text.slice(0, a + begin.length) + "\n" + lines.join("\n") + "\n" + text.slice(b);
}

const file = join(root, "README.md");
const before = readFileSync(file, "utf8");
const after = replace(replace(before, "tools", tools()), "skills", skills());
if (after === before) {
  console.log("README.md is up to date");
} else {
  writeFileSync(file, after);
  console.log("README.md regenerated");
}
