---
name: ai-tools-radar
description: "Scan NEW AI tools, MCP servers, Claude skills, n8n community nodes + Claude/n8n/Hermes releases (last 7 days), score for Atul's stack, top 5 picks with safety check (Hinglish). Suggest only, never install."
version: 1.0.0
author: AtulKamble.Ai
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Research, Tools, MCP, n8n, Claude, Radar, Hinglish]
    category: research
    related_skills: [deep-answer]
---

# AI Tools Radar

Free official sources se pichhle 7 din ke naye AI tools nikalta hai, Atul ke stack ke hisaab se
score karta hai, max 5 picks + "updates that affect you" deta hai. **Sirf suggest karta hai.**

## When to Use

- "tool radar", "/radar", "naye AI tools kya aaye", "koi naya MCP / skill / n8n node?",
  "is hafte kya aaya", "Claude / n8n / Hermes ka naya update kya hai"
- "last 14 din" / "30 din" bole to `--days` badlo (max 30)

## When NOT to Use

- Ek specific tool ke baare mein sawaal ("X kaisa hai, lena chahiye?") -> deep-answer skill
- Tool install / setup karna -> mana karo, Atul khud karega (security)

## Rules

- **NEVER install, clone, run or connect any tool found.** No npm/pip install, no MCP add, no git clone,
  no running a repo's code, no `delegate_task` to "try it out". Atul installs MCPs by hand.
- Every pick must come from the fetched JSON with its real URL. Never invent tools, stars, prices.
- Be harsh: score >= 6 only, max 5 picks; 0-2 picks is a normal week.
- No delegate_task needed. One fetch + your own scoring. Budget ~1 minute.

## Procedure

### Step 1 - Fetch (terminal tool, NOT execute_code)

```bash
python3 ~/.hermes/skills/research/ai-tools-radar/scripts/radar_fetch.py --days 7 --max 40
```

Output = one JSON: `candidates` (deduped, pre-filtered, already-seen removed), `releases`
(claude-code, claude-agent-sdk-python, MCP spec, n8n, hermes-agent), `claude_changelog`, `errors`.

If the script is missing or python3 fails: use `web_extract` on these URLs (7-day window) and
say "fallback mode" in the output:
- `https://registry.modelcontextprotocol.io/v0/servers?updated_since=<ISO 7 days ago>&limit=100`
- `https://api.github.com/search/repositories?q=topic:mcp-server+created:><YYYY-MM-DD>+stars:>=15&sort=stars&per_page=15`
- `https://registry.npmjs.org/-/v1/search?text=keywords:n8n-community-node-package&size=100`
- `https://github.com/n8n-io/n8n/releases.atom`, `https://github.com/anthropics/claude-code/releases.atom`,
  `https://github.com/NousResearch/hermes-agent/releases.atom`, `https://claude.com/changelog/rss.xml`

### Step 2 - Score

Profile: `~/.hermes/skills/research/ai-tools-radar/references/stack-profile.md` (read it with the
file tool if available). Score /10:
- Stack fit 0-4 (n8n / Claude / Hermes / WhatsApp Cloud API / Hindi-Indic directly = 3-4)
- Useful now 0-3 (saves time or earns money this month)
- Trust 0-2 (official org / known company, licence, docs, real forks; `suspicious: true` = 0)
- Content 0-1 (Hindi YouTube demo possible for non-coders)

Auto-skip: dev-IDE-only tools, crypto, games/3D/CAD, Chinese/Korean-only docs,
unofficial WhatsApp gateways (number ban risk, say so if Atul asks).

### Step 3 - Safety line per pick

official? / licence / stars+forks / created date / access it needs (API key, OAuth, shell, files).
🔴 if it wants shell or file-system access or is a remote MCP from an unknown company.

### Step 4 - Reply (Telegram, under ~350 words, no tables)

```
🛰️ AI Tools Radar - <date> (7 din)
Scan: <n> naye tools, <sources ok> sources. Picks: <k>

1) <Name> - <score>/10 [MCP | Skill | n8n node | Repo | Official]
Kya hai: <1 line>
Aapke liye: <1 line, concrete use>
Try: <1 line> (khud karna)
Safety: <line> 🟢/🟡/🔴
Video: <yes - idea | no>
<url>

📢 Updates jo aapko affect karte hain
- n8n <tag>: <only breaking / AI-agent nodes / security> <url>
- Claude Code <tag>: ...
- Hermes <tag>: ...
- Claude changelog: <title> <url>  (API, Claude Code, skills, MCP, connectors only)

Skipped <n>. Source fail: <list or none>
👎 Not relevant? Reply "👎 2 4"
```

### Step 5 - Feedback

On "👎 <numbers>" / "not relevant", run once per key (terminal):
```bash
python3 ~/.hermes/skills/research/ai-tools-radar/scripts/radar_fetch.py mark <key> --reason not_relevant
```
key = lowercase `owner/repo`, or `mcp:<name>`, or `npm:<package>` (the `key` field in the JSON).
"installed X" -> `--reason installed`. Reply one line: "Done, ye dobara nahi aayenge: ...".
Also after every radar run, mark all shown picks `--reason shown` so next week is fresh.
