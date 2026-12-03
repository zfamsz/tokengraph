// TokenGraph — signature Cypher queries.
// Every verdict is produced by running these queries against the Relate
// graph store (data/graph.rl). Run them yourself:
//   relate -d data/graph.rl --mode envelope "MATCH ..."
// or: python3 vet.py <mint>   (runs all four and scores the result)
//
// $mint is the token mint address to vet.

// ── Q0 · Token lookup ──────────────────────────────────────────────────────
// The token itself: symbol, name, RugCheck risk score stored on the node,
// plus mint/freeze authority (address when active, null when revoked).
MATCH (t:Token {mint: $mint})
RETURN t.mint AS mint, t.symbol AS symbol, t.name AS name,
       t.riskScore AS riskScore, t.supply AS supply,
       t.mintAuthority AS mintAuthority, t.freezeAuthority AS freezeAuthority;

// ── Q1 · Deployer history ─────────────────────────────────────────────────
// Which other tokens did this token's deployer launch?
// A deployer with past high-risk launches is a red flag.
MATCH (t:Token {mint: $mint})-[:DEPLOYED_BY]->(d:Wallet)-[:DEPLOYED_BY]-(other:Token)
WHERE other.mint <> $mint
RETURN d.address AS deployer, other.symbol AS otherToken,
       other.riskScore AS otherRiskScore;

// ── Q2 · Top-10 holder concentration ──────────────────────────────────────
// What share of supply do the 10 largest holders control?
// Order first, take the top 10, then sum — otherwise the sum is meaningless.
MATCH (t:Token {mint: $mint})<-[h:HOLDS]-(w:Wallet)
WITH h ORDER BY h.pct DESC LIMIT 10
RETURN sum(h.pct) AS top10pct, count(*) AS top10count;

// ── Q3 · Shared-holder cluster ────────────────────────────────────────────
// Which wallets hold >5% of this token AND >5% of another token?
// Overlapping big holders across tokens is how deployer clusters hide.
MATCH (t:Token {mint: $mint})<-[h:HOLDS]-(w:Wallet)-[h2:HOLDS]->(t2:Token)
WHERE h.pct > 5 AND h2.pct > 5 AND t2.mint <> $mint
RETURN w.address AS wallet, t2.symbol AS otherToken,
       h.pct AS pctHere, h2.pct AS pctThere;

// ── Q4 · Liquidity lock status ────────────────────────────────────────────
// Is the LP locked, and how much of it?
MATCH (t:Token {mint: $mint})<-[:POOL_FOR]-(p:Pool)
RETURN p.address AS pool, p.dex AS dex, p.lpLockedPct AS lpLockedPct;
