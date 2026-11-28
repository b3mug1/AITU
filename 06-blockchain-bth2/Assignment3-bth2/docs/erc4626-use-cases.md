# ERC-4626 Tokenized Vault — Real-World Use Cases

## What is ERC-4626?

ERC-4626 (finalized April 2022) standardises the interface for "tokenized vaults" — smart contracts that accept an ERC-20 asset, hold it, and issue shares representing proportional ownership.  The standard mandates `deposit`, `mint`, `withdraw`, `redeem`, and the accounting functions `convertToShares` / `convertToAssets`, making vaults fully composable.

---

## Real-World Use Cases

### 1. Yearn Finance yVaults

Yearn's yVaults are the canonical ERC-4626 use case.  A user deposits USDC into a yUSDC vault; the vault deploys those funds across multiple yield strategies (lending on Aave, providing liquidity on Curve, etc.).  The yUSDC share price (= `convertToAssets(1e18)`) increases over time as strategies generate yield.  Users redeem shares at any time for proportionally more USDC than they deposited — exactly the behaviour implemented in `Vault.harvest()`.

ERC-4626 compatibility means any protocol that can interact with a standard vault (aggregators, dashboards, other smart contracts) can integrate Yearn's vaults without custom adapters.

### 2. Aave aTokens (v3 with ERC-4626 wrapper)

Aave's aTokens (e.g., aUSDC) represent a user's lending position; the underlying balance grows continuously as interest accrues.  Aave v3 introduced ERC-4626 wrapper contracts so that aTokens can be used as vault shares in composable DeFi protocols — lending markets, structured products, and index funds can treat them as any other ERC-4626 vault.

### 3. Compound cTokens / ERC-4626 wrappers

Compound's cTokens predate ERC-4626 but behave identically: deposit DAI, receive cDAI at the current exchange rate, redeem later for more DAI.  The community has deployed ERC-4626 wrappers so protocols can interact with Compound yield without handling cToken-specific accounting.

### 4. Liquid Staking (stETH / rETH wrappers)

Lido's stETH and Rocket Pool's rETH represent ETH staking yield.  ERC-4626 wrappers (wstETH on some chains) allow staking derivatives to be used as collateral in any vault-aware protocol — a single interface for staking, lending, and structured yield products.

---

## Why Standardisation Matters

Without ERC-4626, each yield protocol ships its own deposit/withdraw interface.  Aggregators (1inch, Paraswap), dashboards (DeBank, Zapper), and other smart contracts must write custom adapters for every vault.  ERC-4626 eliminates this by defining a universal API: one integration reaches all compliant vaults.  This mirrors how ERC-20 standardised fungible tokens and unlocked the DeFi ecosystem of the 2020s.
