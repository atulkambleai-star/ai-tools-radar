# AI Tools Radar (Claude skill + Hermes skill)

Scans the last 7 days of FREE official sources and gives Atul max 5 tool picks for his stack
(n8n, Claude, Hermes, WhatsApp, Hindi AI) + release alerts for Claude Code, n8n and Hermes.
**Suggest only. It never installs, clones or runs any tool. MCPs are installed by hand.**

Sources: official MCP registry API, GitHub search (new repos: mcp-server, claude-skills, claude-code, n8n),
Anthropic GitHub org, npm `n8n-community-node-package`, GitHub releases (claude-code, claude-agent-sdk-python,
MCP spec, n8n, hermes-agent), claude.com/changelog RSS. No API keys. Optional `GITHUB_TOKEN` for higher rate limit.
Cost: Rs 0 for fetching; scoring is done by the model you are already chatting with.

## Layout
- `claude-skill/ai-tools-radar/` - Claude skill (SKILL.md + scripts/radar_fetch.py + references/stack-profile.md)
- `dist/ai-tools-radar.zip` - same folder zipped for claude.ai upload
- `hermes-skill/ai-tools-radar/` - Hermes skill (same script, Hermes-style SKILL.md)
- `hermes-skill/deploy.sh` - one paste on VPS 6 installs it (self-contained, no git clone needed)

## Install
- **claude.ai**: Settings > Capabilities > Skills > Upload skill > `dist/ai-tools-radar.zip`.
  Code execution must be on. If the sandbox has no internet, the skill falls back to fetching the URLs itself.
- **Claude Code**: `cp -r claude-skill/ai-tools-radar ~/.claude/skills/` (seen list kept in `~/.tool-radar/seen.json`).
- **Hermes (VPS 6)**: paste `hermes-skill/deploy.sh` in the host terminal as root. Then on Telegram: "tool radar".

## Use
"tool radar" / "/radar" / "is hafte naye AI tools?" -> digest. Reply "👎 2 4" -> those never show again.

## Script
```
python3 radar_fetch.py --days 7 --max 40 [--exclude owner/repo]   # JSON
python3 radar_fetch.py mark owner/repo --reason not_relevant|shown|installed|picked
python3 radar_fetch.py seen
```
