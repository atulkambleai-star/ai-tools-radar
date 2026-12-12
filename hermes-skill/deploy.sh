# ===== ai-tools-radar skill install - paste ALL of this in VPS 6 terminal (as root, on the HOST) =====
# Installs only the skill files. Does NOT install any MCP / tool. No config changes.

T=/root/.hermes/skills/research/ai-tools-radar
mkdir -p $T/scripts $T/references /root/.tool-radar

cat > $T/SKILL.md <<'SKILLEOF'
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
SKILLEOF

cat > $T/scripts/radar_fetch.py <<'PYEOF'
#!/usr/bin/env python3
"""AI Tools Radar - fetch new AI tools / MCP servers / skills / n8n nodes + release notes.

Stdlib only. Free official sources, no API keys needed (GITHUB_TOKEN optional, raises rate limit).
Every source fails soft: a failed source is listed in "errors", the rest still run.

Usage:
  python3 radar_fetch.py [--days 7] [--max 40] [--seen-file PATH] [--exclude a/b,c/d]  -> JSON on stdout
  python3 radar_fetch.py mark <key> [<key> ...] [--reason not_relevant|picked|installed]
  python3 radar_fetch.py seen                                            -> list seen keys
"""
import argparse, json, math, os, re, sys, time, urllib.parse, urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timedelta, timezone

UA = "ai-tools-radar/1.0"
DEFAULT_SEEN = os.path.expanduser("~/.tool-radar/seen.json")

# Repos whose releases matter to Atul's stack (release alerts)
RELEASE_REPOS = [
    "anthropics/claude-code",
    "anthropics/claude-agent-sdk-python",
    "modelcontextprotocol/modelcontextprotocol",
    "n8n-io/n8n",
    "NousResearch/hermes-agent",
]
# GitHub search queries (created in window); {d} = start date
GH_QUERIES = [
    "topic:mcp-server created:>{d} stars:>=15",
    "topic:claude-skills created:>{d} stars:>=10",
    "topic:claude-code created:>{d} stars:>=15",
    "topic:n8n created:>{d} stars:>=10",
    "mcp whatsapp created:>{d} stars:>=5",
    "hindi OR indic llm created:>{d} stars:>=10",
]
# Relevance keywords for Atul's stack (pre-filter only; final judgement is the LLM's)
KEYWORDS = {
    "n8n": 3, "mcp": 2, "claude": 3, "skill": 2, "whatsapp": 3, "hindi": 3, "indic": 3,
    "india": 2, "telegram": 2, "voice": 1, "tts": 1, "speech": 1, "youtube": 2, "video": 1,
    "agent": 1, "automation": 2, "workflow": 2, "gst": 3, "invoice": 2, "tally": 3,
    "sheets": 1, "crm": 1, "lead": 1, "deepseek": 2, "openrouter": 2, "hermes": 2,
    "thumbnail": 2, "subtitle": 1, "ffmpeg": 1, "supabase": 1, "postgres": 1, "scrap": 1,
    "upi": 2, "razorpay": 3, "sarvam": 3, "transcri": 1,
}
SPAM = re.compile(r"usdt|\bvcc\b|billing-guide|crack|keygen|free-download|airdrop|casino|telegram-bot-token", re.I)


def http_get(url, accept="application/json", timeout=25):
    headers = {"User-Agent": UA, "Accept": accept}
    tok = os.environ.get("GITHUB_TOKEN")
    if tok and "api.github.com" in url:
        headers["Authorization"] = "Bearer " + tok
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return r.read().decode("utf-8", "replace")


def get_json(url):
    return json.loads(http_get(url))


def parse_dt(s):
    if not s:
        return None
    s = s.strip()
    for fmt in ("%Y-%m-%dT%H:%M:%S.%fZ", "%Y-%m-%dT%H:%M:%SZ", "%a, %d %b %Y %H:%M:%S %Z",
                "%a, %d %b %Y %H:%M:%S %z", "%Y-%m-%dT%H:%M:%S%z"):
        try:
            d = datetime.strptime(s, fmt)
            return d if d.tzinfo else d.replace(tzinfo=timezone.utc)
        except ValueError:
            pass
    try:
        d = datetime.fromisoformat(s.replace("Z", "+00:00"))
        return d if d.tzinfo else d.replace(tzinfo=timezone.utc)
    except ValueError:
        return None


def gh_key(url):
    m = re.search(r"github\.com/([^/\s]+)/([^/\s#?]+)", url or "")
    if not m:
        return None
    return (m.group(1) + "/" + re.sub(r"\.git$", "", m.group(2))).lower()


def kw_score(text):
    t = (text or "").lower()
    return sum(w for k, w in KEYWORDS.items() if k in t)


# ---------------- sources ----------------

def src_mcp_registry(since, errors, pages=6):
    out, cursor = [], None
    since_s = since.strftime("%Y-%m-%dT%H:%M:%SZ")
    for _ in range(pages):
        q = {"updated_since": since_s, "limit": 100}
        if cursor:
            q["cursor"] = cursor
        try:
            d = get_json("https://registry.modelcontextprotocol.io/v0/servers?" + urllib.parse.urlencode(q))
        except Exception as e:
            errors.append("mcp_registry: %s" % e)
            break
        for item in d.get("servers", []):
            s = item.get("server", {})
            meta = (item.get("_meta") or {}).get("io.modelcontextprotocol.registry/official", {})
            if meta.get("isLatest") is False or meta.get("status") not in (None, "active"):
                continue
            pub = parse_dt(meta.get("publishedAt"))
            repo = (s.get("repository") or {}).get("url", "")
            out.append({
                "source": "mcp_registry",
                "name": s.get("title") or s.get("name"),
                "id": s.get("name"),
                "url": repo or s.get("websiteUrl") or "",
                "description": (s.get("description") or "")[:300],
                "date": meta.get("publishedAt"),
                "is_new": bool(pub and pub >= since),
                "remote": bool(s.get("remotes")),
                "key": gh_key(repo) or ("mcp:" + str(s.get("name")).lower()),
            })
        cursor = (d.get("metadata") or {}).get("nextCursor")
        if not cursor:
            break
    return out


def src_github_search(since, errors):
    out = []
    d0 = since.strftime("%Y-%m-%d")
    for q in GH_QUERIES:
        url = "https://api.github.com/search/repositories?" + urllib.parse.urlencode(
            {"q": q.format(d=d0), "sort": "stars", "order": "desc", "per_page": 15})
        try:
            d = get_json(url)
        except Exception as e:
            errors.append("github_search(%s): %s" % (q.split(" ")[0], e))
            continue
        for r in d.get("items", []):
            if r.get("fork") or r.get("archived"):
                continue
            stars, forks = r.get("stargazers_count", 0), r.get("forks_count", 0)
            out.append({
                "source": "github_search",
                "name": r["full_name"],
                "url": r["html_url"],
                "description": (r.get("description") or "")[:300],
                "date": r.get("created_at"),
                "is_new": True,
                "stars": stars,
                "forks": forks,
                "topics": r.get("topics", [])[:8],
                # many stars but almost no forks/description = often star-farmed
                "suspicious": bool((stars >= 300 and forks < max(3, stars // 200)) or not r.get("description")),
                "key": r["full_name"].lower(),
            })
        time.sleep(2)  # unauthenticated search limit = 10/min
    return out


def src_anthropic_repos(since, errors):
    out = []
    try:
        d = get_json("https://api.github.com/orgs/anthropics/repos?sort=created&direction=desc&per_page=30")
    except Exception as e:
        errors.append("anthropic_repos: %s" % e)
        return out
    for r in d:
        c = parse_dt(r.get("created_at"))
        if c and c >= since:
            out.append({
                "source": "anthropic_official",
                "name": r["full_name"], "url": r["html_url"],
                "description": (r.get("description") or "")[:300],
                "date": r.get("created_at"), "is_new": True,
                "stars": r.get("stargazers_count", 0), "official": True,
                "key": r["full_name"].lower(),
            })
    return out


def src_npm_n8n_nodes(since, errors):
    out = []
    try:
        d = get_json("https://registry.npmjs.org/-/v1/search?" + urllib.parse.urlencode(
            {"text": "keywords:n8n-community-node-package", "size": 250}))
    except Exception as e:
        errors.append("npm_n8n_nodes: %s" % e)
        return out
    for o in d.get("objects", []):
        p = o.get("package", {})
        dt = parse_dt(p.get("date") or o.get("updated"))
        if not dt or dt < since:
            continue
        repo = ((p.get("links") or {}).get("repository")) or ""
        out.append({
            "source": "n8n_community_node",
            "name": p.get("name"),
            "url": (p.get("links") or {}).get("npm") or "https://www.npmjs.com/package/" + str(p.get("name")),
            "repo": repo,
            "description": (p.get("description") or "")[:300],
            "date": p.get("date"), "version": p.get("version"),
            "weekly_downloads": (o.get("downloads") or {}).get("weekly"),
            "is_new": False,  # npm search shows last publish, not first publish
            "key": gh_key(repo) or ("npm:" + str(p.get("name")).lower()),
        })
    return out


def src_releases(since, errors):
    out = []
    for repo in RELEASE_REPOS:
        items = None
        try:
            d = get_json("https://api.github.com/repos/%s/releases?per_page=10" % repo)
            if isinstance(d, list):
                items = [(x.get("tag_name") or x.get("name"), x.get("published_at"), x.get("html_url"),
                          (x.get("body") or "")[:1500], x.get("prerelease")) for x in d]
        except Exception:
            items = None
        if items is None:  # fallback: public Atom feed
            try:
                root = ET.fromstring(http_get("https://github.com/%s/releases.atom" % repo, accept="application/atom+xml"))
                ns = {"a": "http://www.w3.org/2005/Atom"}
                items = []
                for e in root.findall("a:entry", ns):
                    link = e.find("a:link", ns)
                    content = re.sub(r"<[^>]+>", " ", (e.findtext("a:content", "", ns) or ""))
                    items.append((e.findtext("a:title", "", ns), e.findtext("a:updated", "", ns),
                                  link.get("href") if link is not None else "", content[:1500], False))
            except Exception as e:
                errors.append("releases(%s): %s" % (repo, e))
                continue
        for tag, pub, url, body, pre in items:
            dt = parse_dt(pub)
            if dt and dt >= since and not pre:
                out.append({"repo": repo, "tag": tag, "date": pub, "url": url,
                            "notes": re.sub(r"\s+", " ", body).strip()})
    return out


def src_claude_changelog(since, errors):
    out = []
    try:
        root = ET.fromstring(http_get("https://claude.com/changelog/rss.xml", accept="application/rss+xml"))
    except Exception as e:
        errors.append("claude_changelog: %s" % e)
        return out
    for it in root.iter("item"):
        dt = parse_dt(it.findtext("pubDate"))
        if dt and dt >= since:
            desc = re.sub(r"<[^>]+>", " ", it.findtext("description") or "")
            out.append({"title": it.findtext("title"), "date": it.findtext("pubDate"),
                        "url": it.findtext("link"), "summary": re.sub(r"\s+", " ", desc).strip()[:500]})
    return out


# ---------------- seen list ----------------

def load_seen(path):
    try:
        with open(path) as f:
            return json.load(f)
    except Exception:
        return {}


def save_seen(path, seen):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(seen, f, indent=1, sort_keys=True)


# ---------------- main ----------------

def run_fetch(a):
    now = datetime.now(timezone.utc)
    since = now - timedelta(days=a.days)
    errors, counts = [], {}
    seen = load_seen(a.seen_file)
    for k in (a.exclude or "").split(","):
        if k.strip():
            seen[k.strip().lower()] = {"reason": "exclude_arg"}

    tools = []
    for fn in (src_anthropic_repos, src_github_search, src_mcp_registry, src_npm_n8n_nodes):
        got = fn(since, errors)
        counts[fn.__name__[4:]] = len(got)
        tools.extend(got)

    # dedupe by key; keep the richest record, remember all sources
    merged = {}
    for t in tools:
        k = t["key"]
        if k in merged:
            merged[k]["sources"] = sorted(set(merged[k]["sources"] + [t["source"]]))
            for f in ("stars", "forks", "official"):
                if f in t and f not in merged[k]:
                    merged[k][f] = t[f]
        else:
            t["sources"] = [t["source"]]
            merged[k] = t

    fresh, skipped_seen = [], 0
    for k, t in merged.items():
        if k in seen:
            skipped_seen += 1
            continue
        text = " ".join([str(t.get("name")), str(t.get("description")), " ".join(t.get("topics", []))])
        t["kw"] = kw_score(text)
        t["pre"] = (t["kw"] * 2 + math.log10(1 + (t.get("stars") or 0)) * 2
                    + (6 if t.get("official") else 0) + (2 if len(t["sources"]) > 1 else 0)
                    + (1 if t.get("is_new") else 0) - (4 if t.get("suspicious") else 0))
        if t["kw"] == 0 and not t.get("official"):
            continue  # nothing about Atul's stack in name/description
        if SPAM.search(text):
            continue
        fresh.append(t)
    fresh.sort(key=lambda x: x["pre"], reverse=True)
    # keep a mix: official always, then a fair share per source so stars don't crowd out MCP/n8n
    quota = {"anthropic_official": a.max, "github_search": a.max * 2 // 5,
             "mcp_registry": a.max * 2 // 5, "n8n_community_node": a.max // 4}
    used, picked = {}, []
    for t in fresh:
        s0 = t["source"]
        if used.get(s0, 0) < quota.get(s0, 0):
            used[s0] = used.get(s0, 0) + 1
            picked.append(t)
    fresh = picked
    for t in fresh:
        t.pop("source", None)

    out = {
        "generated_at": now.isoformat(timespec="seconds"),
        "window_days": a.days,
        "source_counts": counts,
        "candidates_after_dedupe": len(merged),
        "skipped_already_seen": skipped_seen,
        "candidates": fresh[: a.max],
        "releases": src_releases(since, errors),
        "claude_changelog": src_claude_changelog(since, errors),
        "errors": errors,
        "seen_file": a.seen_file,
    }
    json.dump(out, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    print()


def run_mark(a):
    seen = load_seen(a.seen_file)
    today = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    for k in a.keys:
        seen[k.lower()] = {"reason": a.reason, "date": today}
    save_seen(a.seen_file, seen)
    print("marked %d as %s -> %s" % (len(a.keys), a.reason, a.seen_file))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seen-file", default=os.environ.get("TOOL_RADAR_SEEN", DEFAULT_SEEN))
    sub = ap.add_subparsers(dest="cmd")
    m = sub.add_parser("mark")
    m.add_argument("keys", nargs="+")
    m.add_argument("--reason", default="shown", choices=["shown", "not_relevant", "picked", "installed"])
    sub.add_parser("seen")
    ap.add_argument("--days", type=int, default=7)
    ap.add_argument("--max", type=int, default=40)
    ap.add_argument("--exclude", default="", help="comma-separated keys to skip (e.g. from Claude memory)")
    a = ap.parse_args()
    if a.cmd == "mark":
        run_mark(a)
    elif a.cmd == "seen":
        json.dump(load_seen(a.seen_file), sys.stdout, indent=1)
        print()
    else:
        run_fetch(a)


if __name__ == "__main__":
    main()
PYEOF

cat > $T/references/stack-profile.md <<'PROFEOF'
# Atul's stack profile (scoring reference)

Who: Atul Kamble, AtulKamble.Ai (Hindi/Hinglish AI automation YouTube) + SahiFlow (automation agency).
Buyers: freelancers, agency owners, IT professionals, startup founders, CA firms. NOT tiny shops/clinics.

Runs today:
- n8n self-hosted on Contabo VPS (content pipeline 2B-2N, CA firm GST doc bot, data tables)
- Claude (claude.ai, Claude Code, skills) for building; DeepSeek V4.1 Flash via OpenRouter inside n8n (cheap)
- Hermes Agent (Nous Research) Telegram bot on VPS 6, skills + delegate_task
- Sarvam (Hindi TTS, transliteration, voice clone), FFmpeg renders, YouTube upload
- WhatsApp Cloud API (planned for clients), Telegram bots, Google Drive/Sheets, Notion
- Tavily for search (free 1,000 credits/month, shared, so avoid using it up)

High value:
- MCP servers / skills that make Claude or Hermes better at n8n, WhatsApp, YouTube, Google Workspace, Hindi/Indic
- n8n community nodes for WhatsApp, Indian services (GST, Tally, Razorpay, UPI), AI/LLM, video
- Hindi/Indic voice, speech, OCR, LLM tools (cheap, self-hostable)
- Tools a freelancer can sell as a service to Indian businesses (demo-able in a video)
- Official Anthropic / n8n / MCP / Hermes releases that change how his stack works

Low value / skip:
- Coding-IDE tooling only for professional devs (Atul builds with no-code + Claude)
- Crypto, trading, gambling, star-farmed repos, Chinese/Korean-only tools with no English docs
- Paid SaaS with no free tier or USD-only pricing above ~Rs 2,000/month
- Game dev, CAD, 3D, Blender, hardware (unless clearly video-content useful)
PROFEOF

chmod +x $T/scripts/radar_fetch.py
ls -l $T $T/scripts $T/references

# Test the fetch on the host (should print source counts and errors: [])
python3 $T/scripts/radar_fetch.py --days 7 --max 40 | python3 -c "import json,sys; d=json.load(sys.stdin); print('sources:', d['source_counts']); print('candidates:', len(d['candidates']), '| releases:', len(d['releases']), '| changelog:', len(d['claude_changelog'])); print('errors:', d['errors'])"

# Restart so Hermes picks up the new skill
hermes gateway restart
# Then on Telegram: "tool radar"
