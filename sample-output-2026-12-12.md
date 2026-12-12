🛰️ AI Tools Radar - 12 Dec 2026 (last 7 days)
Scanned: 428 new/updated tools (MCP registry 328, GitHub 62, n8n nodes 60) > 40 after filter. Picks: 4.
(Sample from a real fetch. Release feeds for Claude Code / n8n / Hermes were blocked in the test sandbox only, so that part comes from the Claude changelog.)

1) ConnectorVet - 7/10 [MCP]
   Kya hai: Remote MCP server ko waise check karta hai jaise Claude connect karta hai (OAuth, client registration, tools).
   Atul ke liye kyon: Jab aap khud MCP banayenge, Claude.ai mein add karne se pehle test kar sakte ho.
   Try kaise: claude.ai > Settings > Connectors > custom URL (khud karna)
   Safety: unknown company, new, sirf remote URL check karta hai, koi file/shell access nahi 🟡
   Video idea: no
   Link: registry.modelcontextprotocol.io (ai.connectorvet/check)

2) Bird (MessageBird) n8n node - 6.5/10 [n8n node, Official vendor]
   Kya hai: Bird ka official n8n node: email, SMS, WhatsApp, verification + webhook trigger.
   Atul ke liye kyon: Client ke paas Meta direct setup na ho to official BSP route; CA firm bot ka backup channel.
   Try kaise: n8n > Settings > Community nodes > n8n-nodes-bird (khud karna)
   Safety: official vendor package, Bird API key chahiye 🟢
   Video idea: no (Meta Cloud API direct hi sasta hai India mein)
   Link: https://www.npmjs.com/package/n8n-nodes-bird

3) Invoice Parser n8n node - 6/10 [n8n node]
   Kya hai: Supplier PDF invoices se line items table nikalta hai (coordinate-aware).
   Atul ke liye kyon: CA firm GST doc bot mein purchase invoices ka data seedha Sheet mein.
   Try kaise: n8n > Community nodes > n8n-nodes-invoice-parser (pehle test VPS par)
   Safety: chhota publisher, docs check karna, PDF local process 🟡
   Video idea: yes - "CA firm ke invoices AI se Sheet mein, bina typing"
   Link: https://www.npmjs.com/package/n8n-nodes-invoice-parser

4) Machina's UGC Studio - 6/10 [Repo + 4 skills]
   Kya hai: Open-source local UGC video studio + skills (teardown, ref-to-prompt, scriptwriter, montage).
   Atul ke liye kyon: Shorts/reels pipeline ke liye reference-se-script ideas.
   Try kaise: sirf README padho, abhi install nahi
   Safety: 245 stars / 62 forks, 7 Dec ko bana, local code chalata hai 🔴 install khud check karke
   Video idea: maybe
   Link: https://github.com/machina-exm/machinas-ugc-studio

📢 Updates that affect you
- Async tools: Claude tools ke chalte waqt kaam jaari rakhta hai (9 Dec) https://claude.com/changelog/async-tools-keep-claude-working
- Add connectors from your terminal (10 Dec) https://claude.com/changelog/add-connectors-from-your-terminal
- Local tools ab Claude Code cloud sessions mein (10 Dec) https://claude.com/changelog/local-folders-in-cloud-sessions
- Ask Claude from inside an artifact, beta (10 Dec) https://claude.com/changelog/ask-claude-inside-artifacts-beta

Skipped: 36 (dev-IDE tools, Chinese/Korean-only, games/CAD, crypto spam). Also skipped 4 unofficial WhatsApp gateways (OpenWA, ZAP-API, Unlimited Messaging, RisveglIA): number ban risk.
Source fail: none in production expected (test sandbox blocked GitHub releases).
👎 Not relevant? Reply with numbers, e.g. "👎 2 4".
