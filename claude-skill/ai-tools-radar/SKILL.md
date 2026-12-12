---
name: ai-tools-radar
description: Scan new AI tools, MCP servers, Claude skills, n8n nodes and Claude/n8n/Hermes releases from the last 7 days, scored for Atul's stack. Use on "tool radar", "naye AI tools", "/radar".
---

# AI Tools Radar

Finds what is new in the last 7 days (or N days if asked) from FREE official sources, filters it for
Atul's stack and gives max 5 picks + "updates that affect you". It only SUGGESTS. It never installs.

## Rules (read first)

- **Never install, clone, run or connect any tool you found.** No `npm i`, no `pip install`, no adding MCP
  servers, no running a repo's code. Atul installs MCPs himself, by hand, because of security risk.
- VALIDATE FIRST: every pick needs a real URL from the fetched data. Never invent a tool, star count,
  price or feature. If data is missing write "pata nahi".
- Be harsh. Most weeks only 1-3 tools deserve a slot. Fewer than 5 picks is fine. Zero is fine.
- Hinglish (Roman Hindi + English tech words), short lines, no fluff.

## Step 1 - Fetch

**A. If `scripts/radar_fetch.py` exists next to this file and you can run code with internet:**

```bash
python3 <skill_dir>/scripts/radar_fetch.py --days 7 --max 40 [--exclude owner/repo,owner/repo2]
```
Pass `--exclude` with every tool Atul earlier marked "not relevant" (from your memory, if any).
Output is JSON: `candidates` (pre-filtered, deduped), `releases`, `claude_changelog`, `errors`.

**B. Otherwise (no script, or code sandbox has no internet) fetch these URLs yourself** with your web
fetch tool (use the date 7 days ago for `SINCE` / `DATE`):

1. MCP registry (official): `https://registry.modelcontextprotocol.io/v0/servers?updated_since=SINCE_ISO&limit=100`
   (keep servers whose `_meta...publishedAt` is in the window)
2. GitHub new repos: `https://api.github.com/search/repositories?q=topic:mcp-server+created:>DATE+stars:>=15&sort=stars&per_page=15`
   and the same with `topic:claude-skills`, `topic:claude-code`, `topic:n8n`
3. Anthropic official: `https://api.github.com/orgs/anthropics/repos?sort=created&direction=desc&per_page=30`
4. n8n community nodes: `https://registry.npmjs.org/-/v1/search?text=keywords:n8n-community-node-package&size=100`
   (keep packages whose `date` is in the window)
5. Releases: `https://github.com/anthropics/claude-code/releases.atom`, `https://github.com/n8n-io/n8n/releases.atom`,
   `https://github.com/NousResearch/hermes-agent/releases.atom`
6. Claude changelog: `https://claude.com/changelog/rss.xml`

If a source fails, continue and list it at the end under "Source fail". Do not pretend you checked it.

## Step 2 - Score (you do this, no extra LLM call)

Read `references/stack-profile.md` if present. If not, use this short profile: Atul = Hindi AI automation
YouTuber + SahiFlow agency; stack = self-hosted n8n, Claude + skills, Hermes Telegram agent, DeepSeek via
OpenRouter, Sarvam Hindi voice, WhatsApp Cloud API, Google Drive/Sheets; buyers = freelancers, agencies,
CA firms. Skip pure dev-IDE tools, crypto, games/3D/CAD, star-farmed repos, unofficial WhatsApp gateways
(number ban risk).

Score each candidate out of 10:
- Stack fit 0-4 (plugs into n8n / Claude / Hermes / WhatsApp / Hindi directly = 3-4)
- Useful now 0-3 (saves time or makes money this month = 3; "someday" = 0-1)
- Trust 0-2 (official org or known company / active repo, license, README with docs = 2;
  `suspicious: true`, new account, no license, no docs = 0)
- Content 0-1 (could be a Hindi YouTube demo for non-coders)

Keep only score >= 6. Max 5. Prefer variety (not 5 MCP servers).

## Step 3 - Safety check per pick (from fetched data only)

One line each: official? / license / stars + forks / created date / what access it needs
(API key, OAuth, file system, shell). Flag red if it asks for shell or file-system access,
or is a remote MCP from an unknown company. Write "Install khud check karke karna" on anything red.

## Step 4 - Output (exact shape)

```
🛰️ AI Tools Radar - <date> (last 7 days)
Scanned: <n> new tools from <sources ok>. Picks: <k>.

1) <Name> - <score>/10  [MCP | Skill | n8n node | Repo | Official]
   Kya hai: <1 line>
   Atul ke liye kyon: <1 line, concrete use in his stack>
   Try kaise: <1 line, e.g. "claude.ai > Settings > Connectors > add URL" or "n8n > Community nodes > <pkg>"> (khud karna)
   Safety: <one line>  🟢/🟡/🔴
   Video idea: <yes - 1 line | no>
   Link: <url>

📢 Updates that affect you
- Claude Code <tag> (<date>): <what changed that matters, 1 line> <url>
- n8n <tag>: ... (only breaking changes, AI/agent nodes, security fixes; skip pure bug-fix lists)
- Hermes <tag>: ...
- Claude changelog: <title> <url>   (only items about API, Claude Code, skills, MCP, connectors, pricing)

Skipped: <n> (dev-only / low trust / not your stack). Source fail: <list or none>.
👎 Not relevant? Reply with numbers, e.g. "👎 2 4".
```

## Step 5 - Feedback (👎)

When Atul replies "👎 <numbers>" (or "not relevant"):
- With the script: run `python3 <skill_dir>/scripts/radar_fetch.py mark <key> --reason not_relevant`
  for each key (key = lowercase `owner/repo`, or `mcp:<name>` / `npm:<package>`).
- Without the script: save to memory "AI Tools Radar not relevant: <key>" so it goes into `--exclude`
  (or is skipped) next time. If you have no memory, tell Atul the keys to keep.
- If he says "tried" / "installed X", mark it `--reason installed` so it does not repeat.
- After every run (script mode), mark all shown picks `--reason shown` so next week shows fresh tools.
Reply in one line: "Done, ye dobara nahi dikhenge: ...".
