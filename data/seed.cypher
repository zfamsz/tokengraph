// TokenGraph seed — Neo4j (Relate by Neo4j hackathon)
// Generated from real RugCheck reports + Solana RPC reads, fetched 2026-12-03T12:33:02.728132Z.
// Sources: https://api.rugcheck.xyz/v1/tokens/{mint}/report (+ /report/summary);
//   Solana RPC getTokenSupply (Tatum gateway + api.mainnet-beta.solana.com).
// NOTE: RugCheck returned creator=null for all 6 tokens, so no DEPLOYED_BY
// relationships are created here. Do NOT invent a deployer address.
// Wallet nodes use the holder OWNER address from RugCheck topHolders
// (topHolders[].address is the token account, .owner is the wallet).
// HOLDS pct/amount are aggregated per owner wallet within each token's top 10
// (RAY has one owner holding via several token accounts).
// PROVIDES_LIQUIDITY is only created where RugCheck returned lp.holders data.
// SHARES_HOLDER_WITH is created in both directions (the relation is symmetric).

CREATE (:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr', symbol: 'POPCAT', name: 'POPCAT', createdAt: null, supply: 979930495714617451, riskScore: 1, mintAuthority: null, freezeAuthority: null});
CREATE (:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3', symbol: 'PYTH', name: 'Pyth Network', createdAt: null, supply: 9999957741117214, riskScore: 7, mintAuthority: null, freezeAuthority: null});
CREATE (:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82', symbol: 'BOME', name: 'BOOK OF MEME', createdAt: null, supply: 68866792843503041, riskScore: 38, mintAuthority: null, freezeAuthority: null});
CREATE (:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R', symbol: 'RAY', name: 'Raydium', createdAt: null, supply: 554997255916304, riskScore: 56, mintAuthority: null, freezeAuthority: null});
CREATE (:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE', symbol: 'ORCA', name: 'Orca', createdAt: null, supply: 74999495689025, riskScore: 72, mintAuthority: 'GwH3Hiv5mACLX3ufTw1pFsrhSPon5tdw252DBs4Rx4PV', freezeAuthority: null});
CREATE (:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof', symbol: 'RENDER', name: 'Render Token', createdAt: null, supply: 48761284123532081, riskScore: 76, mintAuthority: 'CFyeujXVymxgP2YR9kLbPsaCv2rKrtXMWtJ3EbAN2pdc', freezeAuthority: '3LNxAhNnQpbCPcvgiamZhUbBugZTzxbjhcMwJ5jE65r5'});

// --- Wallets (top-10 holder owners + top LP holders) ---
MERGE (w:Wallet {address: '28RWPC6XPxSxUVjd27KiNRtcHVxKtd6cjms7eBcxiqdV'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '3Fy5oFavnWzTZ8YRBhZkyT3ioKtBSDVVxFkbSPefJHyF'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '3gd3dqgtJ4jWfBfLYTX67DALFetjc5iS72sCgRhCkW2u'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '4qD717qKoj3Sm8YfHMSR7tSKjWn5An817nArA6nGdcUR'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '4xLpwxgYuPwPvtQjE94RLS4WZ4aD8NJYYKr2AJk99Qdg'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '51PZFsSVorGDsWLopZvsqZ4zT1cHNzhfsL9KaJtBqZk1'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '51yZyDSnec4xnUv7XLRVYcDyV4x3wUtzrDcRaYbmQU5j'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '5Je5sHZL5HrF8YDiwZDbpnsRSzzbeNYAjQSx4e2U5Uxd'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '5LZkATrLwHYCQj2YuVbjjgsDZzBk6YfL4pFQRJmtboT2'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '5Q544fKrFoe6tsEbD7S8EmxGTJYAKtTVhAW5Q5pge4j1'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '5WumPYv4jDPRqWjWr3EeybLczpcohHrMPShK9WQ85qfY'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '5cz3Jz3QnDmTsQiw5MwkfV9tq4zf2yCzWcH7tXq5BxCw'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '6FmYt5Pfw2jUyKiLdYvA5sCjqf5rc2RZMXyqKxzFMQ9F'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '6GTYrwStnattq8hE1XyWmNxQq731MoxzYFPmEKz68QHe'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '6YWTQM8vv6EMmQquxAuSx28JvziCjjfmNJiTdPdr7Fj7'}) ON CREATE SET w.kind = 'lp';
MERGE (w:Wallet {address: '6jfC9p4jzTBTGpMrbR8H464kNo1SBGNCW17oDETzSJrf'}) ON CREATE SET w.kind = 'lp';
MERGE (w:Wallet {address: '6jqt7ZmrQ2TjKmWEx4es4PkgpDhQhkQYsnVdzfDCBGpP'}) ON CREATE SET w.kind = 'lp';
MERGE (w:Wallet {address: '8DfHuYFv7VQ6wgcGtVDN2vtFn5ezF52hHNtPWYcqm8hU'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '8m5Aj17QvyLXuS747LEWMhoQ7gWrSNXia2ZfpBK4C5za'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '8pFhUqCU7Fkxfg2DLytRDf7a9oK4XGtN92PrYwtVQc6G'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '9HwAxuuowYi3396rfUPk2dFzGvB1H87i8oC2BkEcR4QD'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: '9ZifroknFoYu4r6DUk6nYoJiUQnEyyoUyeAwjXbPoL2x'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'AVPKzX2QZ8E23SWR728yhMTnnqr9UjAZdgemfaE3qHg5'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'AZB72txkm2Ky2TramPF5FaiBtP13drQ2PFjbUum2qAdC'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'AcLHpBGUgsRApF2eF3tPPxMsgsnyBAr53mdBvLM8ST8z'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'AuVBa5BkKaxWNTn66GwE2MR7LtnYoFioWQcr1VTcej44'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'Bxq6v1shfPPS4oBPEPJhp7kNGKzs1ULdefyebFZHSBnv'}) ON CREATE SET w.kind = 'lp';
MERGE (w:Wallet {address: 'CBEADkb8TZAXHjVE3zwad4L995GZE7rJcacJ7asebkVG'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'CLNEVwuSAiGsvPtE74yLhda4beNfd8qfZXVKkUcAJZDL'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'CPj5JgHtzV438Z31MKDF8vpswq7oBxgroHo6eUSXKrvv'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'CSSJFgoeqidqVtHKSNP7i7s6WX8APHfH2kYGdLV195Jb'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'CSqKhyW1cpdyjheAx5HXx4ibcnYrzpL5JywEMAkZixBK'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'CdzS4f8yvEpDkGmU2pMzrdmxDmVkz52MP48j2yvEHSsH'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'DbfGbmN89NGpXoEyuNj49tn29XTAr9Tw7y29bBnsJ74v'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'DdHDoz94o2WJmD9myRobHCwtx1bESpHTd4SSPe6VEZaz'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'E294htaeagKoGLJmCpr4gkJF3B4uUEnTcq7kExX7WJGM'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'E2RvJg2myWpKcbkhBuF81gfhYr6KvmNcDbSmr5qnatYy'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'EFE3j1pcSP1paUzA86zW7989ZjsFP2J7ginyUqo4ewqR'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'EuPYwHdtee4eVRHoXcw4ZkekNt4Y2nnuxMX7WHtVxF58'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'Ffz4sGA4ZM5i5s6dgP4oHNUoc5q4pEV3gTarULYcjc2Q'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'FjfmUKSw4q1nDYVivieZrDWjV9Zb3Xup1rGMnAgbjsJK'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'FpatYQm1HtDxsdRKb8okmecCii1rHnvicghLz292heRJ'}) ON CREATE SET w.kind = 'lp';
MERGE (w:Wallet {address: 'Fue5m7uwemAhv1uyPSC44hd6UpBgAkubxiFCvBGmc8Ah'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'GBrURzmtWujJRTA3Bkvo7ZgWuZYLMMwPCwre7BejJXnK'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'GThUX1Atko4tqhN2NaiTazWSeFWMuiUvfFnyJyUghFMJ'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'GYzTxa7CtkJ3gFshi8CusUaY65jX3xM4cEfwbKy2nztM'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'GwH3Hiv5mACLX3ufTw1pFsrhSPon5tdw252DBs4Rx4PV'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'HEzBty781Xrow7wMcxTmCVV93pYZYfHWpd4kSMBcqAQ6'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'HLneoeGwK8guET3bqt7PbdidbnNYTMj7n3S6Bb6juez7'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'HTyLUKeseSzwb5wk1qXPMZUgi857BUfgH36KRL98EUzn'}) ON CREATE SET w.kind = 'holder';
MERGE (w:Wallet {address: 'HcTix2bYjPFCtY6bxwXPMwjnz8nNYE7zruxz2WeaAHwS'}) ON CREATE SET w.kind = 'holder';

// --- Pools ---
CREATE (:Pool {address: 'FRhB8L7Y9Qq41qZXYLtC2nw8An1RJfLLxRF2x9RwLLMo', dex: 'raydium', lpLockedPct: 99.23});
CREATE (:Pool {address: 'HBS7a3br8GMMWuqVa7VB3SMFa7xVi1tSFdoF5w4ZZ3kS', dex: 'raydium', lpLockedPct: 99.88});
CREATE (:Pool {address: 'FqHddf1hxUL3jp3Qge8sYoKsCLDGZ7WagDXAXqrDXA1U', dex: 'meteora', lpLockedPct: 16.996529});
CREATE (:Pool {address: '5wWZoXX7TLFiWe27barLVC5TZ9WwNegMGydoEhnMTmyN', dex: 'raydium_cpmm', lpLockedPct: 66.96});
CREATE (:Pool {address: '59VtDHQrcDKswbaStjTsjNiqLngjX72UHFqChnpAb93p', dex: 'raydium', lpLockedPct: 12.48});
CREATE (:Pool {address: 'AnDxci4rmijyqYe66XrydMokdTZAt7MeuE2za7muvnWy', dex: 'meteora_damm_v2', lpLockedPct: 100});
CREATE (:Pool {address: 'DSUvc5qf5LJHHV5e2tD184ixotSnCnwj7i4jJa4Xsrmt', dex: 'raydium', lpLockedPct: 0.01});
CREATE (:Pool {address: '9pXvM51zGpWcuEtQzvKJK8Hi6EZC3KybmeUrV935YT7a', dex: 'raydium_cpmm', lpLockedPct: 100});
CREATE (:Pool {address: '5E9ZzLeDsW4HLUjGZ6QGJi6g1CppYFf6yW1MXpi7izS4', dex: 'meteora', lpLockedPct: 100});
CREATE (:Pool {address: 'jU8hpWAs54X5fkENA9PUFS9fbx5XKvJsktdfkx8C4WU', dex: 'raydium_cpmm', lpLockedPct: 100});
CREATE (:Pool {address: '2DgFdQYKHMTNRcFDNTy1jw4qBCyc8bTjR478QzKjo8si', dex: 'raydium_cpmm', lpLockedPct: 100});
CREATE (:Pool {address: '337Czy56WzDSwLC6Sr8cc3z6kSaRgRUYT7eLjKrUnjrm', dex: 'raydium_cpmm', lpLockedPct: 100});
CREATE (:Pool {address: 'Gydc6J3LNx8BVci24d4f3gK66iRiQdpkM3EwMaSqStVj', dex: 'meteora_damm_v2', lpLockedPct: 95.131082});
CREATE (:Pool {address: '9fRGwv4ZCwa5h2EqT1kLEiwJaiBTA584cH1h3jyyVWxG', dex: 'orca', lpLockedPct: 100});
CREATE (:Pool {address: 'C5yXRTp39qv5WZrfiqoqeyK6wvbqS97oBqbsDUqfZyu', dex: 'raydium', lpLockedPct: 33.63});
CREATE (:Pool {address: '8cTyvBCKtEJUT42TRr4E2Y9Whjw73xVuHjTSW3avnTEP', dex: 'meteora', lpLockedPct: 100});
CREATE (:Pool {address: 'AmJjgt9ccLooiNpyVtB5NRNHX32vwa7rxvV7Jti57354', dex: 'raydium', lpLockedPct: 32.22});
CREATE (:Pool {address: '8ivJ76ia8WQas11e8b9FVeHK6es9Y9SGSaWKt2x9De9a', dex: 'orca', lpLockedPct: 100});

// --- POOL_FOR ---
MATCH (p:Pool {address: 'FRhB8L7Y9Qq41qZXYLtC2nw8An1RJfLLxRF2x9RwLLMo'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'HBS7a3br8GMMWuqVa7VB3SMFa7xVi1tSFdoF5w4ZZ3kS'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'FqHddf1hxUL3jp3Qge8sYoKsCLDGZ7WagDXAXqrDXA1U'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '5wWZoXX7TLFiWe27barLVC5TZ9WwNegMGydoEhnMTmyN'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '59VtDHQrcDKswbaStjTsjNiqLngjX72UHFqChnpAb93p'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'AnDxci4rmijyqYe66XrydMokdTZAt7MeuE2za7muvnWy'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'DSUvc5qf5LJHHV5e2tD184ixotSnCnwj7i4jJa4Xsrmt'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '9pXvM51zGpWcuEtQzvKJK8Hi6EZC3KybmeUrV935YT7a'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '5E9ZzLeDsW4HLUjGZ6QGJi6g1CppYFf6yW1MXpi7izS4'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'jU8hpWAs54X5fkENA9PUFS9fbx5XKvJsktdfkx8C4WU'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '2DgFdQYKHMTNRcFDNTy1jw4qBCyc8bTjR478QzKjo8si'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '337Czy56WzDSwLC6Sr8cc3z6kSaRgRUYT7eLjKrUnjrm'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'Gydc6J3LNx8BVci24d4f3gK66iRiQdpkM3EwMaSqStVj'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '9fRGwv4ZCwa5h2EqT1kLEiwJaiBTA584cH1h3jyyVWxG'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'C5yXRTp39qv5WZrfiqoqeyK6wvbqS97oBqbsDUqfZyu'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '8cTyvBCKtEJUT42TRr4E2Y9Whjw73xVuHjTSW3avnTEP'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: 'AmJjgt9ccLooiNpyVtB5NRNHX32vwa7rxvV7Jti57354'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (p)-[:POOL_FOR]->(t);
MATCH (p:Pool {address: '8ivJ76ia8WQas11e8b9FVeHK6es9Y9SGSaWKt2x9De9a'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (p)-[:POOL_FOR]->(t);

// --- HOLDS (aggregated per owner wallet, top 10 owners per token) ---
MATCH (w:Wallet {address: '51yZyDSnec4xnUv7XLRVYcDyV4x3wUtzrDcRaYbmQU5j'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 16.777365, amount: 164406519698381698}]->(t);
MATCH (w:Wallet {address: '4xLpwxgYuPwPvtQjE94RLS4WZ4aD8NJYYKr2AJk99Qdg'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 8.42927, amount: 82600983867090979}]->(t);
MATCH (w:Wallet {address: 'CSSJFgoeqidqVtHKSNP7i7s6WX8APHfH2kYGdLV195Jb'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 6.633128, amount: 65000041665121064}]->(t);
MATCH (w:Wallet {address: '5Q544fKrFoe6tsEbD7S8EmxGTJYAKtTVhAW5Q5pge4j1'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 4.159661, amount: 40761788559323258}]->(t);
MATCH (w:Wallet {address: '9ZifroknFoYu4r6DUk6nYoJiUQnEyyoUyeAwjXbPoL2x'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 2.121838, amount: 20792542222276580}]->(t);
MATCH (w:Wallet {address: 'CLNEVwuSAiGsvPtE74yLhda4beNfd8qfZXVKkUcAJZDL'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 2.100403, amount: 20582489012319236}]->(t);
MATCH (w:Wallet {address: 'EFE3j1pcSP1paUzA86zW7989ZjsFP2J7ginyUqo4ewqR'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 1.724813, amount: 16901969344026332}]->(t);
MATCH (w:Wallet {address: '6GTYrwStnattq8hE1XyWmNxQq731MoxzYFPmEKz68QHe'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 1.713983, amount: 16795846572334321}]->(t);
MATCH (w:Wallet {address: 'E2RvJg2myWpKcbkhBuF81gfhYr6KvmNcDbSmr5qnatYy'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 1.624586, amount: 15919812313686115}]->(t);
MATCH (w:Wallet {address: 'AVPKzX2QZ8E23SWR728yhMTnnqr9UjAZdgemfaE3qHg5'}), (t:Token {mint: '7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr'}) CREATE (w)-[:HOLDS {pct: 1.59668, amount: 15646351619901649}]->(t);
MATCH (w:Wallet {address: '5WumPYv4jDPRqWjWr3EeybLczpcohHrMPShK9WQ85qfY'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 12.721867, amount: 1272181368132316}]->(t);
MATCH (w:Wallet {address: '9HwAxuuowYi3396rfUPk2dFzGvB1H87i8oC2BkEcR4QD'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 5.846128, amount: 584610336001007}]->(t);
MATCH (w:Wallet {address: 'Ffz4sGA4ZM5i5s6dgP4oHNUoc5q4pEV3gTarULYcjc2Q'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 5.748883, amount: 574885828362834}]->(t);
MATCH (w:Wallet {address: 'E294htaeagKoGLJmCpr4gkJF3B4uUEnTcq7kExX7WJGM'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 5.122767, amount: 512274487155953}]->(t);
MATCH (w:Wallet {address: '8m5Aj17QvyLXuS747LEWMhoQ7gWrSNXia2ZfpBK4C5za'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 4.71258, amount: 471256057188237}]->(t);
MATCH (w:Wallet {address: '5cz3Jz3QnDmTsQiw5MwkfV9tq4zf2yCzWcH7tXq5BxCw'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 3.421473, amount: 342145831999166}]->(t);
MATCH (w:Wallet {address: '9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 2.40001, amount: 240000000000000}]->(t);
MATCH (w:Wallet {address: '3Fy5oFavnWzTZ8YRBhZkyT3ioKtBSDVVxFkbSPefJHyF'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 2.140151, amount: 214014186432955}]->(t);
MATCH (w:Wallet {address: 'HTyLUKeseSzwb5wk1qXPMZUgi857BUfgH36KRL98EUzn'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 1.800008, amount: 180000000000000}]->(t);
MATCH (w:Wallet {address: '3gd3dqgtJ4jWfBfLYTX67DALFetjc5iS72sCgRhCkW2u'}), (t:Token {mint: 'HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3'}) CREATE (w)-[:HOLDS {pct: 1.789837, amount: 178982961650000}]->(t);
MATCH (w:Wallet {address: '9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 28.934029, amount: 19925937877022842}]->(t);
MATCH (w:Wallet {address: '5Q544fKrFoe6tsEbD7S8EmxGTJYAKtTVhAW5Q5pge4j1'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 13.738951, amount: 9461574681981187}]->(t);
MATCH (w:Wallet {address: '3gd3dqgtJ4jWfBfLYTX67DALFetjc5iS72sCgRhCkW2u'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 7.682948, amount: 5291000002000009}]->(t);
MATCH (w:Wallet {address: 'CBEADkb8TZAXHjVE3zwad4L995GZE7rJcacJ7asebkVG'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 4.947629, amount: 3407273353820277}]->(t);
MATCH (w:Wallet {address: '5LZkATrLwHYCQj2YuVbjjgsDZzBk6YfL4pFQRJmtboT2'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 3.349849, amount: 2306933408129780}]->(t);
MATCH (w:Wallet {address: 'CLNEVwuSAiGsvPtE74yLhda4beNfd8qfZXVKkUcAJZDL'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 2.916297, amount: 2008360125285014}]->(t);
MATCH (w:Wallet {address: 'HLneoeGwK8guET3bqt7PbdidbnNYTMj7n3S6Bb6juez7'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 2.032925, amount: 1400010000582083}]->(t);
MATCH (w:Wallet {address: 'GBrURzmtWujJRTA3Bkvo7ZgWuZYLMMwPCwre7BejJXnK'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 1.908236, amount: 1314141235863091}]->(t);
MATCH (w:Wallet {address: '28RWPC6XPxSxUVjd27KiNRtcHVxKtd6cjms7eBcxiqdV'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 1.803416, amount: 1241954836442165}]->(t);
MATCH (w:Wallet {address: 'AcLHpBGUgsRApF2eF3tPPxMsgsnyBAr53mdBvLM8ST8z'}), (t:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}) CREATE (w)-[:HOLDS {pct: 1.297619, amount: 893628698450030}]->(t);
MATCH (w:Wallet {address: '8pFhUqCU7Fkxfg2DLytRDf7a9oK4XGtN92PrYwtVQc6G'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (w)-[:HOLDS {pct: 49.192121, amount: 273014923194860}]->(t);
MATCH (w:Wallet {address: 'DdHDoz94o2WJmD9myRobHCwtx1bESpHTd4SSPe6VEZaz'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (w)-[:HOLDS {pct: 15.954907, amount: 88549295294138}]->(t);
MATCH (w:Wallet {address: '4qD717qKoj3Sm8YfHMSR7tSKjWn5An817nArA6nGdcUR'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (w)-[:HOLDS {pct: 8.165995, amount: 45321049321322}]->(t);
MATCH (w:Wallet {address: '9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (w)-[:HOLDS {pct: 2.882897, amount: 16000000000000}]->(t);
MATCH (w:Wallet {address: 'GThUX1Atko4tqhN2NaiTazWSeFWMuiUvfFnyJyUghFMJ'}), (t:Token {mint: '4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R'}) CREATE (w)-[:HOLDS {pct: 1.597661, amount: 8866976406798}]->(t);
MATCH (w:Wallet {address: 'GwH3Hiv5mACLX3ufTw1pFsrhSPon5tdw252DBs4Rx4PV'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 18.934485, amount: 14200768337139}]->(t);
MATCH (w:Wallet {address: 'CSqKhyW1cpdyjheAx5HXx4ibcnYrzpL5JywEMAkZixBK'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 14.381388, amount: 10785968591439}]->(t);
MATCH (w:Wallet {address: 'Fue5m7uwemAhv1uyPSC44hd6UpBgAkubxiFCvBGmc8Ah'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 8.40964, amount: 6307187466557}]->(t);
MATCH (w:Wallet {address: '5Je5sHZL5HrF8YDiwZDbpnsRSzzbeNYAjQSx4e2U5Uxd'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 5.145113, amount: 3858808500811}]->(t);
MATCH (w:Wallet {address: 'DbfGbmN89NGpXoEyuNj49tn29XTAr9Tw7y29bBnsJ74v'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 4.260784, amount: 3195566534326}]->(t);
MATCH (w:Wallet {address: '6FmYt5Pfw2jUyKiLdYvA5sCjqf5rc2RZMXyqKxzFMQ9F'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 2.453242, amount: 1839919066636}]->(t);
MATCH (w:Wallet {address: '8DfHuYFv7VQ6wgcGtVDN2vtFn5ezF52hHNtPWYcqm8hU'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 2.27076, amount: 1703058656988}]->(t);
MATCH (w:Wallet {address: 'CdzS4f8yvEpDkGmU2pMzrdmxDmVkz52MP48j2yvEHSsH'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 2.201063, amount: 1650785799237}]->(t);
MATCH (w:Wallet {address: 'AuVBa5BkKaxWNTn66GwE2MR7LtnYoFioWQcr1VTcej44'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 2.201063, amount: 1650785799237}]->(t);
MATCH (w:Wallet {address: 'HEzBty781Xrow7wMcxTmCVV93pYZYfHWpd4kSMBcqAQ6'}), (t:Token {mint: 'orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE'}) CREATE (w)-[:HOLDS {pct: 2.201063, amount: 1650785799237}]->(t);
MATCH (w:Wallet {address: 'AZB72txkm2Ky2TramPF5FaiBtP13drQ2PFjbUum2qAdC'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 16.795601, amount: 8189750728559485}]->(t);
MATCH (w:Wallet {address: '9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 5.422474, amount: 2644067986800000}]->(t);
MATCH (w:Wallet {address: '3gd3dqgtJ4jWfBfLYTX67DALFetjc5iS72sCgRhCkW2u'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 5.336037, amount: 2601920069429006}]->(t);
MATCH (w:Wallet {address: 'CPj5JgHtzV438Z31MKDF8vpswq7oBxgroHo6eUSXKrvv'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 5.127026, amount: 2500003700000001}]->(t);
MATCH (w:Wallet {address: 'EuPYwHdtee4eVRHoXcw4ZkekNt4Y2nnuxMX7WHtVxF58'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 3.252622, amount: 1586020176596217}]->(t);
MATCH (w:Wallet {address: 'HcTix2bYjPFCtY6bxwXPMwjnz8nNYE7zruxz2WeaAHwS'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 3.03459, amount: 1479705112733441}]->(t);
MATCH (w:Wallet {address: '51PZFsSVorGDsWLopZvsqZ4zT1cHNzhfsL9KaJtBqZk1'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 2.58465, amount: 1260308537889970}]->(t);
MATCH (w:Wallet {address: 'EFE3j1pcSP1paUzA86zW7989ZjsFP2J7ginyUqo4ewqR'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 2.250084, amount: 1097169828901100}]->(t);
MATCH (w:Wallet {address: 'GYzTxa7CtkJ3gFshi8CusUaY65jX3xM4cEfwbKy2nztM'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 1.739134, amount: 848024038131781}]->(t);
MATCH (w:Wallet {address: 'FjfmUKSw4q1nDYVivieZrDWjV9Zb3Xup1rGMnAgbjsJK'}), (t:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (w)-[:HOLDS {pct: 1.514449, amount: 738464730690608}]->(t);

// --- PROVIDES_LIQUIDITY (top LP holder per pool, only where RugCheck gave lp.holders) ---
MATCH (w:Wallet {address: 'Bxq6v1shfPPS4oBPEPJhp7kNGKzs1ULdefyebFZHSBnv'}), (p:Pool {address: 'FRhB8L7Y9Qq41qZXYLtC2nw8An1RJfLLxRF2x9RwLLMo'}) CREATE (w)-[:PROVIDES_LIQUIDITY {pct: 0.546142}]->(p);
MATCH (w:Wallet {address: 'FpatYQm1HtDxsdRKb8okmecCii1rHnvicghLz292heRJ'}), (p:Pool {address: 'HBS7a3br8GMMWuqVa7VB3SMFa7xVi1tSFdoF5w4ZZ3kS'}) CREATE (w)-[:PROVIDES_LIQUIDITY {pct: 0.069912}]->(p);
MATCH (w:Wallet {address: '6jqt7ZmrQ2TjKmWEx4es4PkgpDhQhkQYsnVdzfDCBGpP'}), (p:Pool {address: '5wWZoXX7TLFiWe27barLVC5TZ9WwNegMGydoEhnMTmyN'}) CREATE (w)-[:PROVIDES_LIQUIDITY {pct: 100.0}]->(p);
MATCH (w:Wallet {address: '6YWTQM8vv6EMmQquxAuSx28JvziCjjfmNJiTdPdr7Fj7'}), (p:Pool {address: '59VtDHQrcDKswbaStjTsjNiqLngjX72UHFqChnpAb93p'}) CREATE (w)-[:PROVIDES_LIQUIDITY {pct: 42.500142}]->(p);
MATCH (w:Wallet {address: '6jfC9p4jzTBTGpMrbR8H464kNo1SBGNCW17oDETzSJrf'}), (p:Pool {address: 'DSUvc5qf5LJHHV5e2tD184ixotSnCnwj7i4jJa4Xsrmt'}) CREATE (w)-[:PROVIDES_LIQUIDITY {pct: 99.963356}]->(p);

// --- SHARES_HOLDER_WITH (owners holding >5% in BOTH tokens) ---
// BOME and RENDER share 2 wallets above 5% in each token:
//   9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM (BOME 28.93%, RENDER 5.42%)
//   3gd3dqgtJ4jWfBfLYTX67DALFetjc5iS72sCgRhCkW2u (BOME 7.68%, RENDER 5.34%)
MATCH (a:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}), (b:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (a)-[:SHARES_HOLDER_WITH {wallets: 2}]->(b);
MATCH (a:Token {mint: 'ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82'}), (b:Token {mint: 'rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof'}) CREATE (b)-[:SHARES_HOLDER_WITH {wallets: 2}]->(a);
