# PROVENANCE — TokenGraph snapshot

Snapshot data asli (bukan dummy) untuk proyek TokenGraph (hackathon Relate by Neo4j).
Tanggal fetch: **3 Desember 2026** (fetchedAt per token di `tokens.json`: `2026-12-03T12:33:02Z`, setara 19:33 WIB).
File mentah RugCheck tersimpan di `raw/` (`{symbol}-report.json` + `{symbol}-summary.json`).

## Sumber

| Sumber | Status | Keterangan |
|---|---|---|
| RugCheck API `GET /v1/tokens/{mint}/report` + `/report/summary` | ✅ BERHASIL | Sumber utama: skor, risks, mint/freeze authority, creator, topHolders (20), markets + lp. Tanpa key. |
| Solana RPC Tatum `https://solana-mainnet.gateway.tatum.io` | ⚠️ SEBAGIAN | `getTokenSupply` OK untuk ke-6 token. `getTokenLargestAccounts` GAGAL (POPCAT: error `-16500 Invalid response from upstream`). |
| Solana RPC `https://api.mainnet-beta.solana.com` | ⚠️ SEBAGIAN | `getTokenSupply` OK untuk ke-6 token. `getTokenLargestAccounts` GAGAL (POPCAT: HTTP 429 Too Many Requests). |
| Solana RPC MagicBlock `https://rpc.magicblock.app/mainnet` | ❌ GAGAL | `getTokenSupply` + `getTokenLargestAccounts` ditolak HTTP 403 Forbidden. |
| `getAccountInfo` | ❌ TIDAK DIPAKAI | Tidak diperlukan — semua field sudah didapat dari RugCheck + `getTokenSupply`. |

Karena `getTokenLargestAccounts` gagal di semua RPC yang dicoba, **topHolders sepenuhnya dari RugCheck** (`topHolders` di laporan), bukan dari RPC. Tidak ada angka holder/persentase yang dikarang.

## Token (6)

### 1. POPCAT — SAFE
- Mint: `7GCihgDB8fe6KNjn2MYtkzZcRjQy3t9GHdC8uHYmW2hr`
- Data: RugCheck report + summary; supply dikonfirmasi RPC (`getTokenSupply` Tatum + mainnet-beta: `979930495714617451`, decimals 9 — sama persis).
- RugCheck: score 1, normalised 1, risks: tidak ada. Mint authority `null`, freeze authority `null`, metadata immutable. Top-10 holder: 46,88%. LP terkunci agregat 90,51%.
- Catatan: top holder tunggal 16,78% (`EeaEs5YjNndVRHscaxx1urBEQWe4bhrnVMhTz2ven61r`) — konsentrasi terbesar di antara token SAFE di snapshot ini, tapi skor RugCheck tetap 1.

### 2. PYTH (Pyth Network) — SAFE
- Mint: `HZ1JovNiVvGrGNiiYvEozEVgZ58xaU3RKwX8eACQBCt3`
- Data: RugCheck report + summary; supply dikonfirmasi RPC (`9999957741117214`, decimals 6 — sama persis).
- RugCheck: score 101, normalised 7, satu-satunya risk: Mutable metadata (warn). Mint/freeze authority `null`. Top-10 holder: 45,70%.
- Catatan/caveat: LP terkunci agregat RugCheck hanya 2,53% (hanya mencakup market DEX yang dilacak RugCheck; pool Raydium CPMM terbesarnya 66,96% terkunci, satu pool Meteora 100%). Verdict SAFE didasarkan pada skor rendah + authority dicabut + sebaran holder, BUKAN pada LP lock — caveat ini juga ditulis di `verdictReason` di `tokens.json`.

### 3. BOME (BOOK OF MEME) — CAUTION
- Mint: `ukHH6c7mMyiWCf1b9pnWe25TSpkDDt3H5pQZgZ74J82`
- Data: RugCheck report + summary; supply dikonfirmasi RPC (`68866792843503041`, decimals 6 — sama persis).
- RugCheck: score 4042, normalised 38. Risks: Single holder ownership (warn), High holder concentration (warn), Mutable metadata (warn). Mint/freeze authority `null`. Top holder tunggal 28,93%, top-10: 68,61%.

### 4. RAY (Raydium) — CAUTION (borderline HIGH_RISK dari sisi konsentrasi)
- Mint: `4k3Dyjzvzp8eMZWUXbBCjEvwSkkk59S5iCNLY3QrkX6R`
- Data: RugCheck report + summary; supply dikonfirmasi RPC (`554997255916304`, decimals 6 — sama persis).
- RugCheck: score 15696, normalised 56. Risks: Top 10 holders high ownership (danger), 2× Single holder ownership (warn), Missing file metadata (warn), Mutable metadata (warn). Mint/freeze authority `null`, LP agregat 99,99% terkunci. Top-10: 77,79%.
- Catatan mencurigakan:
  - **Angka `lpLockedUSD` tidak masuk akal di satu market**: pool Raydium CPMM `jU8hpWAs54X5fkENA9PUFS9fbx5XKvJsktdfkx8C4WU` dilaporkan `lpLockedUSD = 169.095.834.058,04` (>$169 miliar, jauh di atas market cap RAY) dengan `lpLocked` mentah hanya `100`. Nilai mentah tetap ditulis apa adanya di `tokens.json` (tidak "diperbaiki"), tapi JANGAN pakai angka USD itu — headline LP lock yang dipakai adalah agregat summary RugCheck (99,99%).
  - **Satu owner memegang via beberapa token account**: di top-10 RAY ada 5 duplikat owner (10 baris topHolders hanya mewakili 5 wallet berbeda). Di `seed.cypher`, edge `HOLDS` diagregasi per owner wallet (dijumlahkan pct + amount), sehingga RAY hanya punya 5 edge `HOLDS`, bukan 10. Total edge `HOLDS` di seed: 55 (bukan 60).

### 5. ORCA (Orca) — HIGH_RISK
- Mint: `orcaEKTdK7LKz57vaAYr9QeNsVEPfiu6QeMU1kektZE`
- Data: RugCheck report + summary; supply dikonfirmasi RPC (`74999495689025`, decimals 6 — sama persis).
- RugCheck: score 51725, normalised 72. Risks: Mint Authority still enabled (danger, 50000 poin), High holder concentration (warn), Missing file metadata (warn), Mutable metadata (warn). Mint authority masih aktif: `GwH3Hiv5mACLX3ufTw1pFsrhSPon5tdw252DBs4Rx4PV`. Top-10: 62,46%.

### 6. RENDER (Render Token) — HIGH_RISK
- Mint: `rndrizKT3MK1iimdxRdWabcF7Zg7AR5T4nud4EkHBof`
- Data: RugCheck report + summary; supply dicek RPC (`48761282749391419`, decimals 8).
- RugCheck: score 75101, normalised 76. Risks: Mint Authority still enabled (danger), Freeze Authority still enabled (danger), Mutable metadata (warn). Mint authority: `CFyeujXVymxgP2YR9kLbPsaCv2rKrtXMWtJ3EbAN2pdc`; freeze authority: `3LNxAhNnQpbCPcvgiamZhUbBugZTzxbjhcMwJ5jE65r5`. Top-10: 47,06%.
- Catatan mencurigakan: **supply RugCheck vs RPC selisih kecil** — RugCheck `48761284123532081` vs RPC `48761282749391419`, selisih `1.374.140.662` raw units (~13,7 RENDER, ~0,0000028%). Kemungkinan mint/burn di antara kedua pembacaan atau cache RugCheck. `tokens.json` memakai angka RugCheck (sumber utama snapshot) dan selisih ini dicatat di sini; bukan kesalahan ketik.

## Token yang dicoba tapi TIDAK dipakai

- **BONK, WIF, MEW, SLERF, MOTHER** — mint yang dicoba dari ingatan ternyata salah/inkomplit dan RugCheck mengembalikan HTTP 400 (`unable to generate report` untuk BONK; `invalid length, expected 32, got 31` untuk WIF). Token-token ini TIDAK dipakai; diganti token valid lain. Tidak ada laporan 404 yang "diakali" — semua token final punya laporan RugCheck nyata.
- **JUP (Jupiter)** — laporan RugCheck valid (score 101, normalised 7, hanya Mutable metadata), tapi top-10 holder 64,40% dan LP agregat 3,93% membuatnya kandidat SAFE yang lebih lemah dari PYTH, jadi tidak masuk 6 final. File mentahnya tetap tersimpan di `raw/jup-report.json` + `raw/jup-summary.json`.
- **USDC, USDT, WSOL** — skor 1, tapi mint/freeze authority masih aktif by design (stablecoin/wrapped), jadi tidak memenuhi kriteria SAFE snapshot ini (authority dicabut).

## Keputusan pemodelan di `seed.cypher` (yang sengaja TIDAK dibuat)

- **Tidak ada edge `DEPLOYED_BY`**: field `creator` RugCheck bernilai `null` untuk ke-6 token, jadi tidak ada deployer yang diketahui. Membuat edge ini berarti mengarang alamat — dilarang. Komentar penjelas ada di header `seed.cypher`.
- **`createdAt: null`** di semua Token: RugCheck tidak menyediakan tanggal pembuatan token, dan tidak diambil dari sumber lain.
- **Wallet = owner, bukan token account**: `topHolders[].address` adalah alamat token account, sedangkan `.owner` adalah wallet pemiliknya. Node `:Wallet` memakai `owner`; `HOLDS` memakai pct/amount dari RugCheck.
- **`PROVIDES_LIQUIDITY` hanya 5 edge**: hanya dibuat untuk pool yang RugCheck-nya mengembalikan data `lp.holders` (top LP holder per pool). Pool tanpa data LP holder tidak dibuatkan edge-nya.
- **`SHARES_HOLDER_WITH` BOME ↔ RENDER (wallets: 2)**: dua wallet memegang >5% di KEDUA token — `9WzDXwBbmkg8ZTbNMqUxvQRAyrZzDsGYdLVL9zYtAWWM` (BOME 28,93%, RENDER 5,42%) dan `3gd3dqgtJ4jWfBfLYTX67DALFetjc5iS72sCgRhCkW2u` (BOME 7,68%, RENDER 5,34%). Edge dibuat dua arah karena relasinya simetris. Kedua wallet ini juga muncul di PYTH (2,40% / 1,79%) dan satu di antaranya di RAY (2,88%), tapi di bawah 5% sehingga tidak membentuk edge sesuai aturan >5%. Polanya konsisten dengan wallet kustodian/bursa besar, tapi itu spekulasi — tidak diklaim sebagai fakta di data.
- **Markets per token = top 3 berdasarkan `lp.lpLockedUSD`** dari laporan RugCheck (bukan 551/1417 market mentah). Field `dex` memakai `marketType` RugCheck (mis. `raydium`, `raydium_cpmm`, `meteora`, `orca`).

## Ringkasan verifikasi

- 6/6 token punya laporan RugCheck nyata; semua skor/risiko/holder/LP diambil dari laporan tersebut.
- 6/6 supply terkonfirmasi identik oleh 2 RPC independen (Tatum + mainnet-beta), kecuali RENDER (selisih 13,7 token, lihat di atas).
- 0 angka dikarang. Field yang tidak tersedia (`creator`, `createdAt`) dibiarkan `null` dan didokumentasikan, bukan diisi tebakan.

## Tambahan 3 Des 2026 ~19:45 WIB (koordinator build, sesudah pengumpulan awal)

- **Field `mintAuthority` / `freezeAuthority` ditambahkan ke Token** di `tokens.json` + `seed.cypher`, diambil dari field `token.mintAuthority` / `token.freezeAuthority` di laporan RugCheck mentah yang sama (`raw/*-report.json`): POPCAT/PYTH/BOME/RAY `null` (dicabut), ORCA mint aktif `GwH3Hiv5mACLX3ufTw1pFsrhSPon5tdw252DBs4Rx4PV`, RENDER mint aktif `CFyeujXVymxgP2YR9kLbPsaCv2rKrtXMWtJ3EbAN2pdc` + freeze aktif `3LNxAhNnQpbCPcvgiamZhUbBugZTzxbjhcMwJ5jE65r5`. Tidak ada alamat yang dikarang.
- Alasan penambahan: tanpa field ini, skor `vet.py` untuk ORCA/RENDER hanya mengandalkan RugCheck score — RENDER 65 CAUTION, padahal authority aktif adalah sinyal rug yang paling keras. `vet.py` kini memotong −20 (mint aktif) dan −10 (freeze aktif). Skor akhir: POPCAT 90 SAFE, PYTH 89 SAFE, BOME 62 CAUTION, RAY 59 CAUTION, ORCA 46 CAUTION, RENDER 35 HIGH RISK — ketiga verdict tampil di board.
- `collector.py` sudah memasukkan kedua field ini sejak awal, jadi snapshot hasil re-collect konsisten.
