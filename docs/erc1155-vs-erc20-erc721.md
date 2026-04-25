# ERC-1155 vs Separate ERC-20 + ERC-721 — Gas Comparison and Design Tradeoffs

## Overview

The ERC-1155 "Multi-Token Standard" (Enjin, 2018) allows a single smart contract to manage an arbitrary number of token types — both fungible and non-fungible — in one deployment.  The traditional alternative is to deploy a separate ERC-20 contract for each fungible resource and a separate ERC-721 contract for each NFT collection.  This document analyses the gas and design implications of both approaches in the context of the `GameItems` contract.

---

## Gas Comparison

### Deployment Cost

| Approach | Contracts Deployed | Approximate Deployment Gas |
|---|---|---|
| ERC-1155 (GameItems) | 1 | ~1,400,000 gas |
| 3× ERC-20 + 2× ERC-721 | 5 | ~4,000,000–5,500,000 gas |

Using a single ERC-1155 contract reduces deployment gas by roughly **3–4×**.  Each additional token type in the multi-contract model costs another full deployment (~700–900k for ERC-20, ~900k–1.1M for ERC-721).

### Transfer Cost

| Operation | ERC-1155 | ERC-20 / ERC-721 |
|---|---|---|
| Single fungible transfer | ~30,000 gas | ~45,000 gas (ERC-20 `transfer`) |
| Single NFT transfer | ~35,000 gas | ~85,000 gas (ERC-721 `safeTransferFrom`) |
| Batch transfer (5 types) | ~65,000 gas | ~225,000 gas (5 separate calls) |

The ERC-1155 `safeBatchTransferFrom` function is where savings become dramatic.  Moving five different token types in one transaction costs around 65k gas vs ~225k for five separate ERC-20/ERC-721 calls — a **~70% saving**.

### Crafting / Burning

The `craftLegendarySword()` function burns Gold and Iron in the same contract call as it mints the sword, avoiding cross-contract calls entirely.  The equivalent multi-contract pattern requires at least two `burn()` calls on two ERC-20 contracts followed by a `mint()` on an ERC-721 contract — three transactions or one complex multi-call wrapper — adding 2–3× the gas overhead.

---

## Design Tradeoffs

### Advantages of ERC-1155

1. **Single deployment** — one address to verify, audit, and interact with.
2. **Atomic batch operations** — `safeBatchTransferFrom` enables composable game mechanics (trade bundles, loot drops) in a single transaction.
3. **Unified metadata** — `uri(id)` with on-chain substitution supports thousands of token types from one base URI.
4. **Reduced surface area** — fewer contracts = fewer upgrade risks, fewer approval transactions for users.

### Advantages of Separate ERC-20 + ERC-721

1. **Composability with existing DeFi** — vanilla ERC-20 tokens plug directly into Uniswap, Aave, Compound etc. without adapter contracts.
2. **Simpler tooling** — wallets, block explorers, and indexers have first-class ERC-20/721 support; ERC-1155 support is still being rolled out on some platforms.
3. **Independent upgradeability** — each token contract can be upgraded or paused independently without touching others.
4. **Enumeration** — ERC-721 Enumerable provides `tokenOfOwnerByIndex`; ERC-1155 has no built-in enumeration.

### Verdict for Gaming Contexts

For a game with many resource types and frequent batch operations (crafting, trading, loot drops), **ERC-1155 is the clear winner** on gas efficiency and simplicity.  The savings compound with every batch operation and every additional token type that would otherwise require a fresh deployment.  The only meaningful trade-off is reduced out-of-the-box DeFi composability, which matters less inside a closed game economy.
