# AMM Mathematical Analysis

---

## 1. Constant Product Formula — Derivation and Mechanics

### The Invariant

A constant product AMM maintains one rule at all times:

$$x \cdot y = k$$

where $x$ and $y$ are the reserves of token A and token B respectively, and $k$ is a constant (the invariant).

### Why It Works

The formula is not derived from first principles of finance — it is a **design choice** that produces a specific price curve. The insight is that if a trader wants to buy $\Delta y$ of token B, they must supply enough token A such that the product remains constant after the trade:

$$x \cdot y = (x + \Delta x)(y - \Delta y) = k$$

Solving for $\Delta x$:

$$\Delta x = \frac{x \cdot \Delta y}{y - \Delta y}$$

Or equivalently, solving for $\Delta y$ given $\Delta x$:

$$\Delta y = \frac{y \cdot \Delta x}{x + \Delta x}$$

This is exactly what `getAmountOut` computes (before the fee adjustment).

### Marginal Price

The **instantaneous price** of token B in terms of token A is the derivative of the curve at the current reserve point:

$$P = \frac{dy}{dx} = -\frac{y}{x}$$

This means price is simply the ratio of reserves. Larger trades shift the ratio significantly — this is price impact. The hyperbolic curve $xy = k$ ensures the pool can never be fully drained: as $\Delta x \to \infty$, $\Delta y \to y$ but never equals $y$.

---

## 2. The 0.3% Fee and Its Effect on k

### Fee Mechanism

In the implementation, the fee is applied by only counting 99.7% of the input toward the swap calculation. Using integer arithmetic with a scaling factor of 1000:

$$\text{amountInWithFee} = \Delta x \cdot 997$$

$$\Delta y = \frac{\text{amountInWithFee} \cdot y}{x \cdot 1000 + \text{amountInWithFee}}$$

The remaining 0.3% of $\Delta x$ stays in the pool as token A **without** a corresponding reduction in token B. This means:

$$x' = x + \Delta x, \quad y' = y - \Delta y$$

Because $\Delta y$ was computed on only $0.997 \cdot \Delta x$, we have:

$$x' \cdot y' > x \cdot y \quad \Rightarrow \quad k' > k$$

### Growth of k Over Time

After each swap, $k$ strictly increases. Conceptually:

$$k_{n+1} = k_n \cdot \left(1 + \frac{0.003 \cdot \Delta x}{x + \Delta x}\right)^2 \approx k_n \cdot \left(1 + \epsilon\right)$$

This fee accretion is the source of **LP yield**: when a liquidity provider calls `removeLiquidity`, their proportional share of larger reserves means they receive more tokens than they deposited (the difference being fee income).

---

## 3. Impermanent Loss

### What It Is

Impermanent loss (IL) is the difference in value between **holding tokens in the AMM** versus **holding them in a wallet**. It arises because the AMM rebalances the portfolio automatically as prices move, always buying the depreciating asset and selling the appreciating one.

### Derivation

Let the initial price ratio be $P_0 = y/x$ (price of token A in token B). After a price change the new ratio is $P_1 = r \cdot P_0$ where $r$ is the price ratio change.

Because $x \cdot y = k$ and $P = y/x$:

$$x = \sqrt{k / P}, \quad y = \sqrt{k \cdot P}$$

**Value inside the AMM** at price $P_1$:

$$V_{\text{AMM}} = x_1 \cdot P_1 + y_1 = \sqrt{k/P_1} \cdot P_1 + \sqrt{k \cdot P_1} = 2\sqrt{k \cdot P_1}$$

**Value of holding** the original $x_0, y_0$ at price $P_1$:

$$V_{\text{hold}} = x_0 \cdot P_1 + y_0 = \sqrt{k/P_0} \cdot P_1 + \sqrt{k \cdot P_0}$$

The IL ratio is:

$$\text{IL} = \frac{V_{\text{AMM}}}{V_{\text{hold}}} - 1 = \frac{2\sqrt{r}}{1 + r} - 1$$

where $r = P_1 / P_0$.

### Calculation for a 2× Price Change

Let $r = 2$:

$$\text{IL} = \frac{2\sqrt{2}}{1 + 2} - 1 = \frac{2 \cdot 1.4142}{3} - 1 = \frac{2.8284}{3} - 1 \approx 0.9428 - 1 = -0.0572$$

**A 2× price increase causes approximately 5.72% impermanent loss.**

This loss is "impermanent" because if the price returns to $P_0$ (i.e., $r = 1$), IL = 0. It becomes permanent only when the LP withdraws at a different price.

| Price Change ($r$) | IL      |
|-------------------|---------|
| 1.25×             | −0.6%   |
| 1.50×             | −2.0%   |
| 2.00×             | −5.7%   |
| 4.00×             | −20.0%  |
| 10.00×            | −42.5%  |

---

## 4. Price Impact as a Function of Trade Size

### Formula

For a swap of $\Delta x$ into a pool with reserves $(x, y)$, the effective execution price paid by the trader is:

$$P_{\text{eff}} = \frac{\Delta x}{\Delta y} = \frac{x + \Delta x}{y} \cdot \frac{y}{y - \Delta y}$$

Which simplifies (ignoring fees) to:

$$P_{\text{eff}} = \frac{x + \Delta x}{y - \Delta y} = \frac{(x + \Delta x)^2}{k}$$

The **price impact** percentage is:

$$\text{Impact} = \frac{P_{\text{eff}} - P_0}{P_0} = \frac{\Delta x}{x} + \left(\frac{\Delta x}{x}\right)^2 + \cdots \approx \frac{\Delta x}{x + \Delta x}$$

For a practical approximation:

$$\text{Impact} \approx \frac{\Delta x}{x}$$

| Trade size as % of $x$ | Approximate price impact |
|------------------------|--------------------------|
| 1%                     | ~1%                      |
| 5%                     | ~5%                      |
| 10%                    | ~10%                     |
| 50%                    | ~33%                     |
| 90%                    | ~47%                     |

Large trades suffer disproportionate slippage because each unit of $\Delta x$ purchased moves the price further up the hyperbola, buying the next unit at a worse rate.

---

## 5. Comparison with Uniswap V2

### What Is Implemented

| Feature | This AMM | Uniswap V2 |
|---------|----------|------------|
| Constant product formula | ✅ | ✅ |
| 0.3% swap fee | ✅ | ✅ |
| LP tokens proportional to liquidity | ✅ | ✅ |
| Slippage protection (`amountOutMin`) | ✅ | ✅ |
| `addLiquidity` / `removeLiquidity` | ✅ | ✅ |
| Events for all operations | ✅ | ✅ |

### Missing Features

**1. Protocol fee (1/6 of trading fee)**  
Uniswap V2 has a switchable protocol fee that redirects 1/6 of the 0.3% (i.e., 0.05%) to the protocol treasury. Our AMM accumulates 100% of fees to LPs.

**2. TWAP oracle**  
Uniswap V2 maintains `price0CumulativeLast` and `price1CumulativeLast` — running sums of the price at the end of each block, weighted by time elapsed. This enables on-chain Time-Weighted Average Price (TWAP) computation, heavily used by DeFi protocols as a manipulation-resistant price feed. Our AMM has no oracle.

**3. Flash swaps**  
Uniswap V2's `swap()` supports flash loans: you can receive tokens before paying for them, as long as the invariant is satisfied by the end of the transaction. Our `swap()` requires payment upfront.

**4. `sync()` and `skim()`**  
Uniswap V2 handles reserve drift (tokens sent directly to the contract without going through `swap`) via `sync()` (align reserves to actual balances) and `skim()` (extract excess tokens). Our AMM trusts `reserveA`/`reserveB` state variables exclusively and ignores actual ERC-20 balances, making it vulnerable to donation attacks that inflate $k$ without minting LP tokens.

**5. Minimum liquidity lock**  
Uniswap V2 permanently burns 1000 LP tokens to `address(0)` on the first `addLiquidity` call. This prevents the first LP from owning 100% of the supply and manipulating the LP token price. Our AMM skips this, leaving it open to a price manipulation attack on the initial deposit.

**6. Deadline parameter on swaps**  
Uniswap V2's router accepts a `deadline` timestamp; if a transaction is stuck in the mempool and executes after the deadline, it reverts. Our `swap()` has no deadline, so stale transactions could execute at unexpected prices.

**7. Router / periphery architecture**  
Uniswap V2 separates core (pair contracts) from periphery (router). The router handles multi-hop routing, optimal amount calculations, and `addLiquidity` ratio adjustment. Our AMM is a single monolithic contract with no routing or optimal deposit enforcement.

---

### Summary

Our AMM correctly implements the mathematical core of the constant product model and serves well as a learning vehicle. The missing features (TWAP oracle, flash swaps, minimum liquidity, donation-attack resistance, and the router periphery) are what separate a production-grade AMM from an educational one.
