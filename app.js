/* TokenGraph UI. Three data paths, same rendering:
   - Live mint: paste any Solana mint and the browser fetches the public
     RugCheck report (no API key, CORS open) and scores it with the same
     deduction rules as vet.py. Deployer/cluster history needs the graph
     store, so live reports say so instead of inventing it.
   - Local server: serve.py — GET /api/tokens, POST /api/vet, GET /api/graph.
   - Snapshot: the embedded six-token snapshot, the honest fallback when
     the live API is unreachable. */
"use strict";

const $ = (id) => document.getElementById(id);
const SNAPSHOT = window.TOKENGRAPH_SNAPSHOT || null;

function verdictClass(v) {
  return v === "SAFE" ? "safe" : v === "CAUTION" ? "caution" : "risk";
}

function esc(s) {
  return String(s == null ? "" : s).replace(/[&<>"']/g, (c) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
  }[c]));
}

function renderBoard(tokens) {
  const list = $("token-list");
  list.innerHTML = "";
  tokens.forEach((t) => {
    const card = document.createElement("button");
    card.className = "card " + verdictClass(t.verdict);
    card.innerHTML =
      "<strong>" + esc(t.symbol) + "</strong>" +
      "<span class='score'>" + t.score + "/100</span>" +
      "<span class='verdict'>" + t.verdict + "</span>" +
      "<span class='name'>" + esc(t.name || "") + "</span>";
    card.addEventListener("click", () => vet({ mint: t.mint }));
    list.appendChild(card);
  });
}

async function loadBoard() {
  try {
    const res = await fetch("/api/tokens");
    if (!res.ok) throw new Error("api " + res.status);
    const data = await res.json();
    renderBoard(data.tokens);
  } catch (e) {
    // No server (static demo / file://) — fall back to the embedded snapshot.
    if (SNAPSHOT && SNAPSHOT.tokens && SNAPSHOT.tokens.length) {
      renderBoard(SNAPSHOT.tokens);
    } else {
      $("token-list").innerHTML =
        "<p>Could not load the token board. Is serve.py running?</p>";
    }
  }
}

function logLines(report) {
  const ev = report.evidence;
  const lines = [
    "Query Q1 — deployer history: " +
      (ev.deployer_tokens.length
        ? ev.deployer_tokens.length + " other token(s) by the same deployer"
        : "deployer launched nothing else in this graph"),
    "Query Q2 — top-10 holders: " +
      (ev.top10pct == null
        ? "no holder data"
        : ev.top10pct.toFixed(1) + "% of supply"),
    "Query Q3 — shared-holder cluster: " +
      (ev.cluster_wallets.length
        ? ev.cluster_wallets.length + " shared big holder(s)"
        : "no shared big holders"),
    "Query Q4 — liquidity lock: " +
      (ev.lpLockedPct == null
        ? "no pool data"
        : ev.lpLockedPct.toFixed(1) + "% locked"),
    "Mint authority: " + (ev.mintAuthority ? "still active" : "revoked"),
    "Freeze authority: " + (ev.freezeAuthority ? "still active" : "revoked"),
    "RugCheck risk score on the token node: " + ev.riskScore.toFixed(0) + "/100",
    "Score " + report.score + "/100 → " + report.verdict,
  ];
  return lines;
}

function renderVerdict(report) {
  const box = $("verdict");
  const rows = report.deductions
    .map((d) => "<li><strong>" + d.points + "</strong> " + esc(d.reason) + "</li>")
    .join("");
  box.innerHTML =
    "<h3>" + esc(report.symbol) + " <span class='muted'>(" + esc(report.name || "") + ")</span></h3>" +
    "<p class='big-score " + verdictClass(report.verdict) + "'>" +
    report.score + "/100 · " + report.verdict + "</p>" +
    "<p class='muted'>Mint: <code>" + esc(report.mint) + "</code></p>" +
    "<h4>Why this score</h4>" +
    (rows ? "<ul>" + rows + "</ul>" : "<p>No deductions — clean graph.</p>");
  box.classList.remove("hidden");

  const log = $("agent-log");
  log.innerHTML = "";
  logLines(report).forEach((line) => {
    const li = document.createElement("li");
    li.textContent = line;
    log.appendChild(li);
  });
  $("agent-log-wrap").classList.remove("hidden");
}

const NODE_COLORS = { token: "#2563eb", wallet: "#d97706", pool: "#059669" };

function drawGraph(graph, centerMint) {
  const svg = $("graph");
  const width = svg.clientWidth || 640;
  const height = 460;
  svg.setAttribute("viewBox", "0 0 " + width + " " + height);
  svg.innerHTML = "";
  const ns = "http://www.w3.org/2000/svg";
  const cx = width / 2, cy = height / 2;
  const others = graph.nodes.filter((n) => n.id !== centerMint);
  const pos = {};
  pos[centerMint] = { x: cx, y: cy };
  others.forEach((n, i) => {
    const angle = (2 * Math.PI * i) / Math.max(others.length, 1) - Math.PI / 2;
    const r = Math.min(width, height) * 0.40;
    pos[n.id] = { x: cx + r * Math.cos(angle), y: cy + r * Math.sin(angle) };
  });

  // Edges only — no edge labels: the relationship is shown by the node
  // colours and the hover tooltip, and edge text collided with node labels.
  graph.edges.forEach((e) => {
    const a = pos[e.from], b = pos[e.to];
    if (!a || !b) return;
    const line = document.createElementNS(ns, "line");
    line.setAttribute("x1", a.x); line.setAttribute("y1", a.y);
    line.setAttribute("x2", b.x); line.setAttribute("y2", b.y);
    line.setAttribute("class", "edge");
    svg.appendChild(line);
  });

  graph.nodes.forEach((n) => {
    const p = pos[n.id];
    if (!p) return;
    const g = document.createElementNS(ns, "g");
    g.setAttribute("class", "node");
    const circle = document.createElementNS(ns, "circle");
    circle.setAttribute("cx", p.x); circle.setAttribute("cy", p.y);
    circle.setAttribute("r", n.id === centerMint ? 26 : 18);
    circle.setAttribute("fill", NODE_COLORS[n.type] || "#666");
    g.appendChild(circle);
    const text = document.createElementNS(ns, "text");
    const isCenter = n.id === centerMint;
    // Center token label sits inside its big circle; outer labels sit
    // below their circle — 8-char addresses overflow a small circle.
    text.setAttribute("x", p.x);
    text.setAttribute("y", isCenter ? p.y + 4 : p.y + 32);
    text.setAttribute("class", isCenter ? "node-label" : "node-tag");
    text.textContent = n.label;
    g.appendChild(text);
    // Full detail lives in the hover tooltip, not in rendered text —
    // rendered sub-labels collided with neighbouring nodes.
    const title = document.createElementNS(ns, "title");
    title.textContent = n.type + ": " + n.id +
      (n.riskScore != null ? " · risk " + n.riskScore : "") +
      (n.pct != null ? " · holds " + n.pct.toFixed(1) + "%" : "") +
      (n.lpLockedPct != null ? " · " + n.lpLockedPct.toFixed(0) + "% LP locked" : "");
    g.appendChild(title);
    svg.appendChild(g);
  });
  $("graph-wrap").classList.remove("hidden");
}


const RUGCHECK = "https://api.rugcheck.xyz/v1/tokens";

function liveReport(mint, report, summary) {
  const meta = report.tokenMeta || {};
  const info = report.token || {};
  const holders = (report.topHolders || []).slice(0, 10);
  const top10pct = holders.length
    ? holders.reduce((sum, h) => sum + (Number(h.pct) || 0), 0) : null;
  const pools = (report.markets || []).map((m) => ({
    pool: m.pubkey, dex: (m.marketType || "pool").toLowerCase(),
    lpLockedPct: m.lp && m.lp.lpLockedPct != null ? Number(m.lp.lpLockedPct) : null,
  })).filter((x) => x.pool);
  const lockedValues = pools.map((x) => x.lpLockedPct).filter((x) => x != null);
  const lpLockedPct = lockedValues.length ? Math.max(...lockedValues) : null;
  const risk = Number(summary.score_normalised != null
    ? summary.score_normalised : (report.score_normalised || 0));
  const deductions = [];
  if (top10pct == null) deductions.push({ reason: "No holder data from live report", points: -10 });
  else if (top10pct > 70) deductions.push({ reason: "Top 10 holders control " + top10pct.toFixed(1) + "% of supply", points: -30 });
  else if (top10pct > 50) deductions.push({ reason: "Top 10 holders control " + top10pct.toFixed(1) + "% of supply", points: -20 });
  else if (top10pct > 30) deductions.push({ reason: "Top 10 holders control " + top10pct.toFixed(1) + "% of supply", points: -10 });
  if (lpLockedPct == null) deductions.push({ reason: "No liquidity pool data in live report", points: -10 });
  else if (lpLockedPct >= 90) {}
  else if (lpLockedPct >= 50) deductions.push({ reason: "Only " + lpLockedPct.toFixed(1) + "% of LP locked", points: -10 });
  else if (lpLockedPct > 0) deductions.push({ reason: "Only " + lpLockedPct.toFixed(1) + "% of LP locked", points: -20 });
  else deductions.push({ reason: "Liquidity NOT locked", points: -25 });
  if (risk > 0) deductions.push({ reason: "RugCheck risk score " + risk.toFixed(0) + "/100", points: -Math.round(Math.min(20, risk * 0.2) * 10) / 10 });
  if (info.mintAuthority) deductions.push({ reason: "Mint authority still active — supply can be inflated", points: -20 });
  if (info.freezeAuthority) deductions.push({ reason: "Freeze authority still active — holders can be frozen", points: -10 });
  const score = Math.max(0, Math.min(100, Math.round(100 + deductions.reduce((a, d) => a + d.points, 0))));
  const verdict = score >= 70 ? "SAFE" : score >= 45 ? "CAUTION" : "HIGH RISK";
  const nodes = [{ id: mint, label: meta.symbol || report.symbol || mint.slice(0, 8), type: "token", riskScore: risk }];
  const edges = [];
  holders.slice(0, 6).forEach((h) => {
    const id = h.owner || h.address; if (!id) return;
    nodes.push({ id, label: id.slice(0, 8), type: "wallet", pct: Number(h.pct) || 0 });
    edges.push({ from: id, to: mint, label: "HOLDS" });
  });
  pools.slice(0, 3).forEach((x) => {
    nodes.push({ id: x.pool, label: x.dex, type: "pool", lpLockedPct: x.lpLockedPct });
    edges.push({ from: x.pool, to: mint, label: "POOL_FOR" });
  });
  return {
    report: {
      mint, symbol: meta.symbol || report.symbol || "UNKNOWN",
      name: meta.name || meta.symbol || "", score, verdict, deductions, live: true,
      evidence: {
        deployer_tokens: [], cluster_wallets: [], pools, top10pct,
        lpLockedPct, riskScore: risk,
        mintAuthority: info.mintAuthority || null,
        freezeAuthority: info.freezeAuthority || null,
      },
    },
    graph: { nodes, edges },
  };
}

async function vetLive(mint) {
  const [reportRes, summaryRes] = await Promise.all([
    fetch(RUGCHECK + "/" + encodeURIComponent(mint) + "/report"),
    fetch(RUGCHECK + "/" + encodeURIComponent(mint) + "/report/summary"),
  ]);
  if (!reportRes.ok) throw new Error("RugCheck HTTP " + reportRes.status);
  const report = await reportRes.json();
  const summary = summaryRes.ok ? await summaryRes.json() : {};
  const out = liveReport(mint, report, summary);
  renderVerdict(out.report);
  drawGraph(out.graph, mint);
  const note = document.createElement("p");
  note.className = "hint";
  note.textContent = "Live report fetched just now from the public RugCheck API. " +
    "Deployer and shared-holder history need the graph store, so they are not scored here.";
  $("verdict").appendChild(note);
}

async function vet(payload) {
  const btn = $("vet-btn");
  btn.disabled = true;
  btn.textContent = "Vetting…";
  if (payload.mint && payload.live) {
    try { await vetLive(payload.mint); }
    catch (e) {
      const report = snapshotReport(payload);
      if (report) {
        renderVerdict(report);
        const graph = SNAPSHOT.graphs && SNAPSHOT.graphs[report.mint];
        if (graph) drawGraph(graph, report.mint);
        const note = document.createElement("p");
        note.className = "hint";
        note.textContent = "Live API unreachable (" + e.message + ") — showing the committed snapshot instead.";
        $("verdict").appendChild(note);
      } else {
        $("verdict").innerHTML = "<p>Live API unreachable (" + esc(e.message) +
          ") and this mint is not in the snapshot. Try again, or pick a token from the board.</p>";
        $("verdict").classList.remove("hidden");
      }
    } finally { btn.disabled = false; btn.textContent = "Vet token"; }
    return;
  }
  try {
    const res = await fetch("/api/vet", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
    });
    const data = await res.json();
    if (!res.ok) {
      $("verdict").innerHTML = "<p>" + esc(data.error || "Vetting failed.") + "</p>";
      $("verdict").classList.remove("hidden");
      return;
    }
    renderVerdict(data);
    const gres = await fetch("/api/graph?mint=" + encodeURIComponent(data.mint));
    if (gres.ok) drawGraph(await gres.json(), data.mint);
  } catch (e) {
    // No server — vet from the embedded snapshot instead.
    const report = snapshotReport(payload);
    if (report) {
      renderVerdict(report);
      const graph = SNAPSHOT.graphs && SNAPSHOT.graphs[report.mint];
      if (graph) drawGraph(graph, report.mint);
    } else {
      $("verdict").innerHTML =
        "<p>Could not reach the server, and this token is not in the snapshot. " +
        "Run serve.py, or pick a token from the board.</p>";
      $("verdict").classList.remove("hidden");
    }
  } finally {
    btn.disabled = false;
    btn.textContent = "Vet token";
  }
}

function snapshotReport(payload) {
  if (!SNAPSHOT || !SNAPSHOT.reports) return null;
  if (payload.mint) return SNAPSHOT.reports[payload.mint] || null;
  if (payload.symbol) {
    const t = (SNAPSHOT.tokens || []).find((x) => x.symbol === payload.symbol);
    return t ? SNAPSHOT.reports[t.mint] || null : null;
  }
  return null;
}

$("vet-btn").addEventListener("click", () => {
  const value = $("mint-input").value.trim();
  if (!value) return;
  // A 32-44 char base58 string is a mint; anything shorter is a symbol.
  if (/^[1-9A-HJ-NP-Za-km-z]{32,44}$/.test(value)) vet({ mint: value, live: true });
  else vet({ symbol: value.toUpperCase() });
});
$("mint-input").addEventListener("keydown", (e) => {
  if (e.key === "Enter") $("vet-btn").click();
});

document.querySelectorAll(".copy-btn").forEach((button) => {
  button.addEventListener("click", async () => {
    const command = button.dataset.copy || "";
    const status = $("copy-status");
    try {
      await navigator.clipboard.writeText(command);
      button.textContent = "Copied";
      if (status) status.textContent = "Copied: " + command;
    } catch (e) {
      // Clipboard access can be unavailable on file:// or older browsers.
      // Keep the command visible and tell the reader exactly what to copy.
      button.textContent = "Copy manually";
      if (status) status.textContent = "Clipboard unavailable. Copy this command: " + command;
    }
    window.setTimeout(() => { button.textContent = "Copy"; }, 2200);
  });
});

document.querySelectorAll("[data-vet-symbol]").forEach((link) => {
  link.addEventListener("click", () => {
    const symbol = link.dataset.vetSymbol;
    $("mint-input").value = symbol;
    vet({ symbol });
    if (link.tagName !== "A") $("demo").scrollIntoView({ behavior: "smooth" });
  });
});

document.querySelectorAll(".render-row").forEach((row) => {
  row.addEventListener("keydown", (e) => {
    if (e.key === "Enter" || e.key === " ") { e.preventDefault(); row.click(); }
  });
});

loadBoard();

// Scroll-reveal: sections fade in as they enter, reduced-motion safe via CSS.
const revealIO = new IntersectionObserver((es)=>es.forEach(e=>{if(e.isIntersecting){e.target.classList.add('revealed');revealIO.unobserve(e.target)}}),{threshold:.12});
document.querySelectorAll('.section,.karto-slide,.steps li').forEach(el=>{el.classList.add('reveal');revealIO.observe(el)});

/* ---- Toolbelt: history, compare, export, API status, evidence tools ---- */
let lastReport = null;
const _renderVerdict = renderVerdict;
renderVerdict = function (report) {
  _renderVerdict(report);
  lastReport = report;
  saveHistory(report);
  const ev = report.evidence || {};
  const bars = [
    ["Top-10 holders", ev.top10pct, "% of supply"],
    ["Best LP locked", ev.lpLockedPct, "% locked"],
    ["RugCheck risk", ev.riskScore, "/100"],
  ].filter((b) => b[1] != null).map((b) =>
    "<div class='bar-row'><span>" + b[0] + "</span><div class='bar'><i style='width:" +
    Math.max(0, Math.min(100, b[1])) + "%'></i></div><strong>" + Number(b[1]).toFixed(1) + b[2] + "</strong></div>").join("");
  const pools = (ev.pools || []).map((p) =>
    "<li>" + esc(p.dex || "pool") + " · " + (p.lpLockedPct == null ? "lock unknown" : Number(p.lpLockedPct).toFixed(1) + "% LP locked") +
    " · <code>" + esc(String(p.pool || "").slice(0, 8)) + "…</code></li>").join("");
  const cluster = (ev.cluster_wallets || []).map((c) =>
    "<li><code>" + esc(String(c.wallet || "").slice(0, 8)) + "…</code> holds " +
    Number(c.pctHere || 0).toFixed(1) + "% here" +
    (c.otherToken ? " and " + Number(c.pctThere || 0).toFixed(1) + "% of " + esc(c.otherToken) : "") + "</li>").join("");
  const extra = document.createElement("div");
  extra.className = "verdict-tools";
  extra.innerHTML =
    (bars ? "<h4>Evidence at a glance</h4>" + bars : "") +
    (pools ? "<details><summary>Pools in this report (" + (ev.pools || []).length + ")</summary><ul>" + pools + "</ul></details>" : "") +
    (cluster ? "<details><summary>Shared-holder cluster (" + (ev.cluster_wallets || []).length + ")</summary><ul>" + cluster + "</ul></details>" : "") +
    "<details><summary>How deductions work</summary><p>Top-10 concentration, unlocked liquidity, RugCheck risk, and active mint/freeze authorities each deduct from 100. " +
    "≥70 SAFE · 45–69 CAUTION · &lt;45 HIGH RISK. Live reports skip deployer/cluster history and say so.</p></details>" +
    "<div class='export-row'>" +
    "<button type='button' id='copy-summary'>Copy summary</button>" +
    "<button type='button' id='dl-json'>Export JSON</button>" +
    "<button type='button' id='dl-md'>Export Markdown</button>" +
    "<button type='button' id='copy-cmd'>Copy vet command</button></div>" +
    "<p class='hint' id='export-status' aria-live='polite'></p>";
  $("verdict").appendChild(extra);
  const summary = report.symbol + " " + report.score + "/100 " + report.verdict +
    " · mint " + report.mint + " · " +
    (report.deductions || []).map((d) => d.points + " " + d.reason).join("; ");
  const say = (t) => { $("export-status").textContent = t; };
  $("copy-summary").onclick = async () => { try { await navigator.clipboard.writeText(summary); say("Summary copied."); } catch (e) { say(summary); } };
  $("copy-cmd").onclick = async () => {
    const cmd = "python3 vet.py --symbol " + report.symbol;
    try { await navigator.clipboard.writeText(cmd); say("Copied: " + cmd); } catch (e) { say("Copy this command: " + cmd); }
  };
  const dl = (name, text, type) => {
    const a = document.createElement("a");
    a.href = URL.createObjectURL(new Blob([text], { type }));
    a.download = name; a.click(); URL.revokeObjectURL(a.href); say("Exported " + name);
  };
  $("dl-json").onclick = () => dl("tokengraph-" + report.symbol.toLowerCase() + ".json", JSON.stringify(report, null, 2), "application/json");
  $("dl-md").onclick = () => dl("tokengraph-" + report.symbol.toLowerCase() + ".md",
    "# " + report.symbol + " — " + report.score + "/100 " + report.verdict + "\n\nMint: `" + report.mint + "`\n\n" +
    (report.deductions || []).map((d) => "- **" + d.points + "** " + d.reason).join("\n") + "\n", "text/markdown");
};

function saveHistory(report) {
  try {
    let h = JSON.parse(localStorage.getItem("tg-history") || "[]");
    h = h.filter((x) => x.mint !== report.mint);
    h.unshift({ symbol: report.symbol, mint: report.mint, score: report.score, verdict: report.verdict, live: !!report.live });
    localStorage.setItem("tg-history", JSON.stringify(h.slice(0, 8)));
  } catch (e) {}
  renderHistory();
}
function renderHistory() {
  const box = $("history-chips"); if (!box) return;
  let h = [];
  try { h = JSON.parse(localStorage.getItem("tg-history") || "[]"); } catch (e) {}
  if (!h.length) return;
  box.innerHTML = "";
  h.forEach((x) => {
    const b = document.createElement("button");
    b.type = "button"; b.className = "chip-btn";
    b.textContent = x.symbol + " " + x.score;
    b.title = x.verdict + " · " + x.mint;
    b.onclick = () => { $("mint-input").value = x.mint; vet({ mint: x.mint, live: x.live }); };
    box.appendChild(b);
  });
}

(function initTools() {
  const chips = $("example-chips");
  if (chips && SNAPSHOT) {
    SNAPSHOT.tokens.forEach((t) => {
      const b = document.createElement("button");
      b.type = "button"; b.className = "chip-btn"; b.textContent = t.symbol;
      b.onclick = () => { $("mint-input").value = t.symbol; vet({ symbol: t.symbol }); };
      chips.appendChild(b);
    });
    const bonk = document.createElement("button");
    bonk.type = "button"; bonk.className = "chip-btn"; bonk.textContent = "BONK (live)";
    bonk.onclick = () => {
      const mint = "DezXAZ8z7PnrnRJjz3wXBoRgixCa6xjnB7YaB1pPB263";
      $("mint-input").value = mint; vet({ mint, live: true });
    };
    chips.appendChild(bonk);
  }
  const selA = $("compare-a"), selB = $("compare-b");
  if (selA && SNAPSHOT) {
    SNAPSHOT.tokens.forEach((t) => {
      [selA, selB].forEach((sel) => {
        const o = document.createElement("option");
        o.value = t.mint; o.textContent = t.symbol + " (" + t.score + ")";
        sel.appendChild(o);
      });
    });
    const render = SNAPSHOT.tokens.find((t) => t.symbol === "RENDER");
    const popcat = SNAPSHOT.tokens.find((t) => t.symbol === "POPCAT");
    if (popcat) selA.value = popcat.mint;
    if (render) selB.value = render.mint;
    $("compare-btn").onclick = () => {
      const a = SNAPSHOT.reports[selA.value], b = SNAPSHOT.reports[selB.value];
      if (!a || !b) return;
      const row = (label, x, y) => "<tr><th>" + label + "</th><td>" + x + "</td><td>" + y + "</td></tr>";
      const pct = (v) => v == null ? "—" : Number(v).toFixed(1) + "%";
      $("compare-out").innerHTML =
        "<div class='table-wrap'><table class='compare-table'><thead><tr><th></th><th>" + esc(a.symbol) +
        "</th><th>" + esc(b.symbol) + "</th></tr></thead><tbody>" +
        row("Score", a.score + "/100 " + a.verdict, b.score + "/100 " + b.verdict) +
        row("Top-10 holders", pct(a.evidence.top10pct), pct(b.evidence.top10pct)) +
        row("Best LP locked", pct(a.evidence.lpLockedPct), pct(b.evidence.lpLockedPct)) +
        row("RugCheck risk", a.evidence.riskScore + "/100", b.evidence.riskScore + "/100") +
        row("Mint authority", a.evidence.mintAuthority ? "active" : "revoked", b.evidence.mintAuthority ? "active" : "revoked") +
        row("Freeze authority", a.evidence.freezeAuthority ? "active" : "revoked", b.evidence.freezeAuthority ? "active" : "revoked") +
        row("Deductions", (a.deductions || []).length, (b.deductions || []).length) +
        "</tbody></table></div><p class='hint'>" +
        (a.score === b.score ? "Dead heat on this snapshot." :
          esc(a.score > b.score ? a.symbol : b.symbol) + " scores higher by " + Math.abs(a.score - b.score) + " points on the same rules.") + "</p>";
    };
  }
  // Evidence filter + sort
  const rows = () => Array.from(document.querySelectorAll("#evidence tbody tr"));
  document.querySelectorAll("[data-filter]").forEach((btn) => {
    btn.onclick = () => {
      document.querySelectorAll("[data-filter]").forEach((x) => x.classList.toggle("active", x === btn));
      rows().forEach((r) => {
        const v = r.querySelector(".pill") ? r.querySelector(".pill").textContent.trim() : "";
        r.style.display = btn.dataset.filter === "ALL" || v === btn.dataset.filter ? "" : "none";
      });
    };
  });
  let desc = true;
  const sortBtn = $("sort-btn");
  if (sortBtn) sortBtn.onclick = () => {
    desc = !desc;
    sortBtn.textContent = "Sort: score " + (desc ? "↓" : "↑");
    const tbody = document.querySelector("#evidence tbody");
    rows().sort((a, b) => {
      const sa = Number(a.children[1].textContent), sb = Number(b.children[1].textContent);
      return desc ? sb - sa : sa - sb;
    }).forEach((r) => tbody.appendChild(r));
  };
  renderHistory();
  // Live API status
  const dot = $("api-dot"), txt = $("api-status-text");
  if (dot && txt) {
    const t0 = performance.now();
    fetch(RUGCHECK + "/7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr/report/summary")
      .then((r) => {
        if (!r.ok) throw new Error("HTTP " + r.status);
        dot.className = "api-dot ok";
        txt.textContent = "Live RugCheck API reachable (" + Math.round(performance.now() - t0) + " ms) — paste any mint.";
      })
      .catch((e) => {
        dot.className = "api-dot down";
        txt.textContent = "Live API unreachable (" + e.message + ") — snapshot board still works.";
      });
  }
})();
